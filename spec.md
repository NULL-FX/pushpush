# 规格：原生实时遥测（ACC / AC）+ 遥测页 + 回放

> 目标版本：v3.0。本文档为实现与验收依据；批准后按 `tasks.md` 执行。

## 1. 目标与范围

1. **彻底移除 SimHub 依赖**：删除 WebSocket 桥接客户端、连接守卫、设置项、SimHub 历史数据读取器、打包插件与相关测试；不要求用户安装 SimHub 或任何插件。
2. **软件自主读取实时遥测**：在 Windows 上通过 `dart:ffi` 直接读取 ACC / AC 的共享内存（`Local\acpmf_physics`、`Local\acpmf_graphics`、`Local\acpmf_static`），以 100 Hz（10 ms）刷新。
3. **新增「遥测」页面**：显示车速、转速、挡位、油门/刹车、方向盘、G 值、四轮胎温/胎压/刹车温度、油量、圈数/名次/圈速、比赛类型、赛道与车型。
4. **本地录制与回放**：遥测页可开始/停止录制；自动保存先写临时文件，**本局结束时才生成一个 JSONL 文件**；历史录制列表支持回放、删除；回放页支持播放/暂停、拖动时间轴、0.5x/1x/2x 倍速。
5. **无游戏时可查看示例**：首次进入历史列表会生成一段约 2 分钟、2 圈的历史示例录制（仅用于回放查看，不伪造实时数据）；非 Windows 不提供模拟实时源，页面显示「未检测到游戏」。

不做：iRacing / LMU / rF2 共享内存（后续版本）；不自动把遥测写成 garage 场次；不做多端同步。

## 2. 关键决策

- 共享内存读取用 **`dart:ffi` + Win32 API**（`OpenFileMappingW` / `MapViewOfFile` / `UnmapViewOfFile` / `CloseHandle`），不引入 C# 桥接、不依赖 SimHub。
- 映射页先转成 `Uint8List`，再用 `ByteData` 按偏移解码；解码器与 FFI 分离，解码器可单元测试（喂合成字节）。
- 轮询周期 **10 ms（100 Hz）**；帧时间戳精度 **1 ms**；只在 `packetId` 变化时产出新帧。
- 共享内存不存在时状态为「未检测到游戏」，**不弹错误对话框**，定时自动重试打开。
- 录制目录：`getApplicationSupportDirectory()/telemetry/records`；文件 `telemetry-yyyyMMdd-HHmmss.jsonl`。
- 录制采用 **JSONL**：录制期间写 `.jsonl.pending` 临时文件（首行 header、随后每帧一行），本局结束时追加 end 尾行并重命名为正式 `.jsonl`；列表页只扫描正式文件，读首行 + 尾部小块即可展示，无需全量加载。
- 回放使用页面内 `TelemetryReplayEngine`（可测试的纯逻辑 + Timer 驱动），不写数据库。
- 旧数据库中的 `source='simhub'` / `'simhub_datastore'` 数据**保留兼容**，不迁移、不删除；UI 文案改为「历史录制」。
- 保留 `autoSaveTelemetry` 设置（默认开启）：检测到实时数据后开始缓存，本局结束（游戏 / 赛道 / 车型 / 场次类型变化或断开）时保存为一个 JSONL 文件；录制期间不进入历史列表；关闭后改用手动开始/停止录制。

## 3. 共享内存协议（实现依据）

### 3.1 Win32

- 只读打开：`OpenFileMappingW(FILE_MAP_READ=0x0004, FALSE, name)`。
- 映射：`MapViewOfFile(handle, FILE_MAP_READ, 0, 0, 0)`；`nullptr` 视为页面不存在。
- 关闭：`UnmapViewOfFile(ptr)` + `CloseHandle(handle)`。
- `kernel32.dll` 延迟加载；所有 FFI 调用前判断 `Platform.isWindows`。

### 3.2 `Local\acpmf_physics`（小端）

公共字段（AC / ACC 偏移一致）：

| 字段 | 类型 | 偏移 |
| --- | --- | --- |
| packetId | int32 | 0 |
| gas（油门 0..1） | float32 | 4 |
| brake（刹车 0..1） | float32 | 8 |
| fuel（升） | float32 | 12 |
| gear（0=N，-1=R） | int32 | 16 |
| rpms | int32 | 20 |
| steerAngle（弧度） | float32 | 24 |
| speedKmh | float32 | 28 |
| accG[0]（横向 G） | float32 | 44 |
| accG[1]（垂直 G） | float32 | 48 |
| accG[2]（纵向 G） | float32 | 52 |
| wheelsPressure[4]（psi） | float32 | 88/92/96/100 |
| tyreWear[4]（0=新胎，1=完全磨损） | float32 | 120/124/128/132 |
| tyreCoreTemperature[4]（℃） | float32 | 152/156/160/164 |

布局相关字段（按静态页识别出的游戏选择）：

| 字段 | ACC 偏移 | AC 偏移 |
| --- | --- | --- |
| clutch（0..1） | 212 | 364 |
| tyreTempI[4]（内侧 ℃） | 216/220/224/228 | 368/372/376/380 |
| tyreTempM[4]（中部 ℃） | 232/236/240/244 | 384/388/392/396 |
| tyreTempO[4]（外侧 ℃） | 248/252/256/260 | 400/404/408/412 |
| brakeTemp[4]（℃） | 412/416/420/424 | 348/352/356/360 |

> 注意：AC 与 ACC 在 `clutch` 之后的布局不同，必须按 3.4 的静态页布局分别解码；`brakeTemp` 在 AC 为 348、ACC 为 412。ACC 不提供胎面磨损数据（`tyreWear` 恒为 0），UI 显示「ACC 不提供」。
>
> v2.25 起轮询周期为 **10 ms（100 Hz）**，帧时间戳精度 **1 ms**；时间戳由墙钟起点 + `Stopwatch` 单调时间合成，避免 `DateTime.now()` 在 Windows 上的低分辨率抖动。

### 3.3 `Local\acpmf_graphics`（小端）

| 字段 | 类型 | 偏移 |
| --- | --- | --- |
| packetId | int32 | 0 |
| session（比赛类型枚举） | int32 | 8 |
| completedLaps | int32 | 132 |
| position | int32 | 136 |
| iCurrentTime（当前圈 ms） | int32 | 140 |
| iLastTime（上一圈 ms） | int32 | 144 |
| iBestTime（最快圈 ms） | int32 | 148 |
| isInPit | int32 | 160 |
| normalizedCarPosition（圈进度 0..1） | float32 | 248 |
| carCoordinates[0]（世界 x） | float32 | 252 |
| carCoordinates[2]（世界 z） | float32 | 260 |

- 圈速 `2147483647`（INT_MAX）或 `<=0` 视为无效 → `null`。
- `position <= 0` → `null`；`completedLaps` 为已完成圈数，当前圈 = `completedLaps + 1`。
- `normalizedCarPosition` 仅在图形页长度 ≥ 252 且数值在 `0..1` 时有效，否则 `null`（用于圈进度）。
- `carCoordinates[0]` / `[2]` 仅在图形页长度 ≥ 264 且数值有限时有效，用于按实时世界坐标绘制行驶轨迹与当前位置。
- `session` 映射按游戏区分：
  - ACC：1 练习、2 排位、3 正赛、4 暖胎圈、5 计时赛、6 漂移、7 直线加速、8 热圈，其余为「未知」。
  - AC：0 练习、1 排位、2 正赛、3 热圈、4 计时赛、5 漂移、6 直线加速，其余为「未知」。

### 3.4 `Local\acpmf_static`（车型/赛道/红线）

- 读取偏移 0 的 int32：
  - `0..100000` → ACC 布局（有 packetId）：`carModel` 从 72、`track` 从 138，均为 33 个 UTF-16 字符；`maxRpm` 于 414。
  - 否则 → AC 布局（0 开始即 `smVersion` 宽字符串）：`carModel` 从 68、`track` 从 134；`maxRpm` 于 410。
- 宽字符串解码：逐 `uint16` 读到 0，最多 64 字符；去除首尾空白；空串或含不可打印字符则返回 `null`。
- 静态页打不开时 game 显示「ACC / AC」，赛道/车型留空，不阻断实时数据。

### 3.5 游戏识别

- 静态页可用时按 3.4 的布局判断 → ACC 或 AC。
- 静态页不可用 → `game = 'ACC / AC'`，`source = 'acc'`，物理页按 ACC 布局解码。
- 物理页在 `clutch` 之后（离合、胎内/中/外温、刹车温）的偏移因游戏而异，必须按 3.2 的布局表解码；图形页公共字段偏移一致。

## 4. 数据模型

### 4.1 `TelemetryFrame`（`features/telemetry/domain/entities/telemetry_frame.dart`）

```dart
class TelemetryFrame {
  final DateTime timestamp;      // 采样时间
  final String source;           // 'acc' | 'ac'
  final String? game;            // 'ACC' | 'AC' | 'ACC / AC'
  final String? trackName;
  final String? carName;
  final String? sessionType;     // 中文标签
  final double speedKph;
  final int rpm;
  final int maxRpm;              // 0 表示未知
  final int gear;                // 0=N，-1=R
  final double throttle;         // 0..1
  final double brake;            // 0..1
  final double clutch;           // 0..1
  final double steer;            // 归一化 -1..1
  final double gLat;
  final double gLon;
  final double gVert;
  final double fuelL;
  final List<double> tyrePressures;   // 4，psi
  final List<double> tyreTemps;       // 4，胎芯 ℃
  final List<double> tyreInnerTemps;  // 4，内侧 ℃
  final List<double> tyreMiddleTemps; // 4，中部 ℃
  final List<double> tyreOuterTemps;  // 4，外侧 ℃
  final List<double> tyreWear;        // 4，0=新胎，1=完全磨损
  final List<double> brakeTemps;      // 4，℃
  final double? trackPosition;   // 圈进度 0..1
  final double? carX;            // 世界坐标 x
  final double? carZ;            // 世界坐标 z
  final int? lapNumber;          // 当前圈（从 1 开始）
  final int? position;
  final int? currentLapMs;
  final int? lastLapMs;
  final int? bestLapMs;
  final bool inPit;
}
```

- 提供 `toJson()` / `TelemetryFrame.fromJson()`；列表固定 4 项，缺失补 0。
- `steer = (steerAngleRad / 0.6).clamp(-1, 1)`。
- 圈速、G 值、温度保留原始精度；UI 负责格式化。

### 4.2 录制与回放模型

- `TelemetryRecordInfo`：`name`、`startedAt`、`durationMs`、`frameCount`、`sizeBytes`、`game`、`trackName`、`carName`、`complete`，以及 `isSample`（文件名以 `sample-` 开头）。
- `TelemetryRecording`：`info` + `List<TelemetryFrame> frames`（每帧 `timestamp = startedAt + t`）。
- `TelemetryRecordStore`：
  - `start({required TelemetryFrame firstFrame})` → `TelemetryRecorder`
  - `list()`、`load(name)`、`delete(name)`、`directory()`
  - 构造函数可注入 `Directory? baseDir` 便于测试。
- `TelemetryRecorder`：`add(frame)` 缓冲写；`stop()` 写 end 行并关闭；`abort()` 关闭不写 end。
- JSONL 首行：
  `{"type":"header","version":1,"startedAt":"...","game":"ACC","trackName":"...","carName":"...","intervalMs":10}`
- 帧行：`{"type":"frame","t":<ms>,"speed":...,"rpm":...,"gear":...,...}`
- 尾行：`{"type":"end","t":<ms>,"frames":<count>}`
- 列表读取：首行 + 文件尾部 2 KB；无 end 行时 `complete=false`，时长按最后可解析帧 `t` 估算。
- 回放按 `t` 二分查找当前帧；时间轴总长为最后帧 `t`。
- 自动保存：实时数据到达后开始写入临时文件（`autoSaveTelemetry` 默认开启）；本局结束（断开游戏、Provider 释放或场次 / 赛道 / 车型变化）时写 end 并重命名为正式文件，不产生分段文件。
- 历史示例：首次加载历史列表时生成 `sample-telemetry-yyyyMMdd-HHmmss.jsonl`（2 圈 × 60 秒、10 ms/帧、header 带 `sample:true` 与 `sampleVersion`），并用 `.sample-ready` 标记版本；版本过期会清理旧示例并重建，此类记录 `isSample=true`。

## 5. 模块与文件清单

新增 `app/lib/features/telemetry/`：

```
domain/entities/telemetry_frame.dart          # 帧模型 + JSON
domain/entities/telemetry_status.dart         # 连接状态/元信息
domain/repositories/telemetry_source.dart     # 源接口
data/sources/acc_shared_memory_decoder.dart   # 纯字节解码（可单测）
data/sources/win32_shared_memory.dart         # FFI 打开/映射/关闭
data/sources/acc_telemetry_source.dart        # 轮询 + 状态 + 自动重试
data/recording/telemetry_sample.dart      # 历史示例录制生成
data/recording/telemetry_record_store.dart    # 目录/列表/加载/删除
data/recording/telemetry_recorder.dart        # JSONL 写入
presentation/providers/telemetry_providers.dart
presentation/pages/telemetry_page.dart
presentation/pages/telemetry_replay_page.dart
presentation/widgets/telemetry_dashboard.dart # 仪表盘（实时/回放共用）
presentation/widgets/telemetry_gauges.dart    # 速度/挡位/踏板/方向/G/轮胎
presentation/widgets/telemetry_chart.dart     # CustomPainter 折线图
presentation/replay/telemetry_replay_engine.dart
```

### 5.1 源接口

```dart
enum TelemetryConnectionStatus { disconnected, connecting, connected, error }

class TelemetryStatus {
  final TelemetryConnectionStatus status;
  final String? game;
  final String? message;
}

abstract class TelemetrySource {
  Stream<TelemetryFrame> get frames;
  Stream<TelemetryStatus> get status;
  Future<void> start();
  Future<void> stop();
  Future<void> dispose();
}
```

### 5.2 Provider

- `telemetrySourceProvider`：固定返回 `AccTelemetrySource`（非 Windows 由其 FFI 封装返回未连接状态）。
- `telemetryProvider`（`NotifierProvider<TelemetryNotifier, TelemetryState>`）：
  - 启动时自动 `start()`；订阅帧与状态。
  - `TelemetryState`：`status`、`latest`、`recent`（最近 3000 帧 ≈ 30 秒）、`recording`、`recordName`、`recordingStartedAt`、`error`。
  - 自动保存：每帧检查 `autoSaveTelemetry`；开启时自动开始录制，启动/切换场次期间缓冲帧；本局结束时才生成正式文件；关闭时使用 `startRecording()` / `stopRecording()` 手动控制。
  - 手动停止后本次连接内不再自动重启；断开或重连时重置。
  - `retry()`：重建源并重新开始。
  - 源断开或 notifier dispose 时结束录制：写 end 行并把临时文件重命名为正式文件。
- `telemetryRecordsProvider`：`FutureProvider<List<TelemetryRecordInfo>>`，先确保示例录制存在，再扫描录制目录；删除后 invalidate。

### 5.3 回放引擎

`TelemetryReplayEngine`（`ChangeNotifier`）：

- `frames`、`durationMs`、`elapsedMs`、`isPlaying`、`speed`、`currentIndex`、`currentFrame`。
- `play()` / `pause()` / `seek(Duration)` / `setSpeed(double)` / `advance(Duration realDelta)`。
- `advance` 按 `realDelta * speed` 推进，到末尾自动暂停。
- 页面用 `Timer.periodic(33ms)` 调 `advance`；测试直接调 `advance`，不依赖真实计时。

## 6. 页面与交互

### 6.1 导航

- `raceNavDestinations` 顺序：首页 `/`、数据 `/garage`、**遥测 `/telemetry`**、资料库 `/library`、教程 `/help`、设置 `/settings`。
- `raceNavIndex` 同步更新；窄窗口底部导航使用同一份列表。
- 路由：
  - `/telemetry` → `TelemetryPage`
  - `/telemetry/replay/:name` → `TelemetryReplayPage(name)`（文件仅传文件名，页面内解析录制目录）。

### 6.2 遥测页

- AppBar：标题「遥测」、状态 Chip（未检测到游戏 / 检测中 / 已连接 / 读取异常）、自动保存状态（或自动保存关闭时的开始/停止按钮）。
- 无数据：说明「启动 ACC 或 AC 并进入赛道后自动读取；无需插件」，并提供「重试检测」；历史列表现身示例录制。
- 有数据：
  - 折线图区：顶部集成车速（km/h）、挡位与方向盘指示；图中绘制车速（白）/油门（琥珀）/刹车（红）三线，时间轴秒保留 3 位小数；挡位由共享内存原始编码（0=R、1=N、2 起为前进挡）转换为 `R / N / 1…`。
  - 卡片布局：顺序、显示/隐藏与列数（自动/单列/双列）可在「布局」对话框调整，持久化到设置；窄屏自动退回单列。
  - 场次区：游戏、赛道、车型、比赛类型、当前圈/名次、当前圈/上一圈/最快圈。
  - 赛道位置：按 `carX` / `carZ` 实时世界坐标绘制行驶轨迹、起点与当前位置（最多抽样 600 点），圈进度来自 `trackPosition`；坐标不足时显示采集提示。
  - 轮胎区：2×2 四轮卡片，含轮胎台面示意（内/中/外温度带 + 随磨损变浅的胎纹）、胎压 psi、胎内/中/外温 ℃、磨损剩余百分比、刹车温 ℃；温度越高越偏红；ACC 不提供磨损时显示说明。
  - 油量：升数 + 0–100 L 视觉条（标注「参考刻度」）。
- 保存区：
  - 自动保存开启：显示红点与「本局录制中 · 结束后保存 mm:ss」说明；录制期间不显示历史文件，结束后出现一条完整录制；不显示手动录制按钮。
  - 自动保存关闭：显示「开始录制」/「停止录制」。
  - 历史列表：时间、赛道/车型、时长、大小；示例记录带「示例」徽标；「回放」「删除」。
  - 空列表提示「还没有遥测录制」。

### 6.3 回放页

- AppBar：文件名。
- 复用仪表盘（只读，遵循同一卡片布局，并提供与实时页一致的「布局」入口）+ 以播放位置为中心的近 15 秒放大折线图 + 整段录制时间轴。
- 时间轴 Slider（0..总时长），拖动 seek（微秒精度）。
- 播放/暂停、0.5x/1x/2x、当前时间/总时长（`mm:ss.SSS`）、当前帧圈速信息。
- 数据不完整（无 end 行）时提示「录制未正常结束，时间轴可能不完整」。

## 6.1 视觉规范（v3.0）

- **概念**：RACE CONTROL / 赛道控制台。计时台、仪表盘与工程师席的秩序感；避免通用“近黑 + 荧光绿”模板，也避免堆叠赛车贴纸式装饰。
- **色彩**：深色 bg `#08090B`、surface `#13161B`、tile `#1A1E25`、line `#262B34`、text `#F5F6F8`、muted `#A9B0BB`、tertiary `#7E8692`、amber `#FFB020`、signal `#FF453A`、info `#6AA9FF`、success `#32D74B`；浅色 bg `#F2F2F6`、surface `#FFFFFF`、text `#17181C`、muted `#5C626C`、amber `#A86400`、signal `#D70015`。
- **语义**：amber = 计时/主操作/焦点；signal = 实时/录制/告警；success = 已连接；info = AC / 次要信息。正文与次要文字对比度 ≥ 4.5:1。
- **字体**：展示/数据 Bahnschrift（tabular figures），界面/正文 Segoe UI；显示 54/42/32、标题 18–28、正文 13–15、最小 10。
- **形状**：三级卡片 Board 20 / Panel 16 / Tile 12，控件圆角 10；统一 1px 描边，层级靠底色与留白；签名元素为三段式计时线。
- **布局**：桌面 68px 命令栏 + 内容最大 1320；首页 Hero Board、概览读数、双栏里程、快捷网格；遥测实时 Board + 宽屏双栏仪表；窗口 < 900 切换底部导航。
- **图表**：深色仪表底 + 细网格；车速白、油门琥珀、刹车 signal；游标与时间轴使用 amber。离合与圈速不进入折线图。
- **动效**：入场淡入上移 300ms、数字累加、连接点呼吸；`MediaQuery.disableAnimations` / `prefers-reduced-motion` 下静态化。
- **应用与网站共用同一套 token、字体与语义**。

## 7. SimHub 移除清单

删除：

- `lib/features/garage/data/simhub/`（`websocket_simhub_client.dart`、`simhub_protocol.dart`、`simhub_recorder.dart`、`mock_simhub_client.dart`）
- `lib/features/garage/domain/entities/simhub_entities.dart`
- `lib/features/garage/domain/repositories/simhub_client.dart`
- `lib/features/garage/presentation/providers/simhub_providers.dart`
- `lib/features/garage/presentation/widgets/live_simhub_card.dart`
- `lib/core/widgets/simhub_connection_gate.dart`
- `lib/features/garage/data/import/simhub_datastore_reader.dart`
- `app/assets/mock/simhub_stream.json`
- 仓库根 `simhub-bridge/`（C# 插件源码、install.ps1、README、预编译 DLL）
- `test/unit/simhub_datastore_test.dart`、`simhub_protocol_test.dart`、`simhub_replay_test.dart`

修改：

- `lib/app.dart`：移除 SimHub import 与 `ref.watch(simHubProvider)`。
- `lib/core/router/app_router.dart`：ShellRoute 去掉 `SimHubConnectionGate`；新增遥测路由。
- `lib/shared/models/app_settings.dart`：删除 `simHubWsUrl`、`simHubAutoRecord`；以 `autoSaveTelemetry` 取代 `demoMode`。
- `lib/features/settings/data/settings_repository_impl.dart`：删除 `simhub_ws_url` / `simhub_auto_record` 键；保留旧库行不处理。
- `lib/features/settings/providers/settings_providers.dart`：删除 `setSimHubUrl` / `setSimHubAutoRecord`。
- `lib/features/settings/presentation/settings_page.dart`：删除地址输入、测试连接、自动录制、连接/断开、SimHub 区块；新增「遥测」区块（状态、自动保存开关、打开遥测页、教程入口）。
- `lib/core/config/app_config.dart`：删除 `defaultSimHubWsUrl`。
- `lib/core/network/api_exception.dart`：删除 `SimHubException`。
- `lib/core/strings/app_strings.dart`：删除 SimHub 相关文案；`navTelemetry` 与遥测文案；`aboutText` 去掉 SimHub。
- `lib/features/home/presentation/home_page.dart`：移除 `LiveSimHubCard`；快捷入口增加「遥测」；里程详情中 `SimHub N 场` → `历史录制 N 场`。
- `lib/features/garage/presentation/pages/garage_list_page.dart`：移除 `LiveSimHubCard`；同步提示去掉 SimHub；旧 `source='simhub'` 徽标文案改为「历史录制」。
- `lib/features/garage/data/import/local_import_service.dart`：删除 `SimHubDataStoreReader` 字段、构造参数与读取块；保留 CM 清理旧 `simhub_datastore` 行的逻辑（并改为中性注释）。
- `lib/features/garage/data/import/session_matcher.dart`、`garage_entities.dart`：用户可见文案 `SimHub 录制` → `历史录制`；逻辑与旧 source 兼容。
- `lib/features/garage/data/garage_repository_impl.dart`、`domain/repositories/garage_repository.dart`：删除 `previewSimHub`（仅 SimHub 使用）。
- `lib/features/garage/data/import/local_game_scanner.dart`：注释改为「历史录制」；字段名保留。
- `lib/features/help/presentation/help_page.dart`：重写为原生遥测教程（无需插件；如何进入赛道、100Hz/1ms、踏板三线、轮胎分区、赛道位置、自动保存与示例数据、常见问题）。
- `lib/features/garage/presentation/pages/import_page.dart`（如有「从 SimHub 同步」入口）：删除该入口。
- `content_manager_reader.dart` 等注释中的 SimHub 字眼：改为中性描述。
- `pubspec.yaml`：新增 `ffi: ^2.1.3`；若 `web_socket_channel` 仅被 SimHub 使用则删除；删除 `assets/mock/simhub_stream.json` 相关资源（若目录为空则移除 `assets/mock/`）。
- `scripts/package-windows.ps1`：删除复制 `simhub-plugin` 的整段逻辑。
- 保留 `garage_dao.deleteBySource` 与 `garage_repository.removeSessionsBySource`（用于清理旧 `simhub_datastore` 重复数据）。

## 8. 测试与验证

新增测试：

- `test/unit/telemetry_decoder_test.dart`
  - 构造 ACC 物理/图形/静态字节缓冲，断言速度、油门、挡位、油量、G 值、四轮压力/温度、圈速、名次、进站、赛道/车型。
  - INT_MAX 圈速 → null；AC 静态布局识别。
- `test/unit/telemetry_record_test.dart`
  - 临时目录录制 3 帧：录制期间 `list()` 为空；`stop()` 后生成一个正式文件，元数据、帧数/时间轴正确；`abort()` 不生成文件并清理临时文件；删除生效。
- `test/unit/telemetry_replay_engine_test.dart`
  - seek、play/advance、倍速、末尾暂停、二分索引。
- `test/widget/telemetry_dashboard_test.dart`
  - 用固定 `TelemetryFrame` 渲染仪表盘，断言车速、挡位、四轮胎压/温度、圈速文本存在；空状态渲染提示。

回归：删除 SimHub 测试后，`test/unit/session_matcher_test.dart` 按新文案调整断言。

执行顺序（`d:\major\pushpush\app`）：

```powershell
& "d:\major\pushpush\.tools\flutter\bin\flutter.bat" analyze
& "d:\major\pushpush\.tools\flutter\bin\flutter.bat" test
& "d:\major\pushpush\.tools\flutter\bin\flutter.bat" build windows --release
powershell -ExecutionPolicy Bypass -File scripts\package-windows.ps1 -SkipBuild
```

验收：

- `flutter analyze` 0 错误；`flutter test` 全绿。
- release 包不再包含 `simhub-plugin`；源码无 SimHub 运行时引用（仅保留旧 source 兼容字符串）。
- 无游戏运行时遥测页显示「未检测到游戏」且不崩溃；历史列表示例录制可正常回放。
- 录制 → 列表 → 回放：可拖动、播放/暂停、倍速，曲线与仪表随进度更新。
- 实机验证：启动 ACC/AC 进入赛道，遥测页出现速度/挡位/油门刹车/胎温胎压等实时数据，倒挡显示 R、空挡显示 N（若本环境无法启动游戏，则以解码单测 + 示例录制回放验证代替，并在交付说明中注明）。

## 9. 文档

- `README.md`：功能列表改为「原生 ACC/AC 遥测、遥测页、录制回放、移除 SimHub」；安装/使用不再要求 SimHub；包内容与数据目录更新。
- `PROJECT_GUIDE.md`：版本 v2.24；新增 telemetry 模块架构、共享内存偏移表、录制格式、验证命令；删除 SimHub 桥接章节；变更记录追加 v2.24。

## 10. 风险与回退

- **偏移错误**：用单测覆盖关键偏移；若实机数据异常，优先核对 3.2/3.3 表；`brakeTemp` 使用 348。
- **映射大小**：物理页取 512 字节、图形页 256、静态页 512，均小于各结构体实际大小；映射失败按未连接处理。
- **大文件回放**：图表按宽度抽样绘制；加载在异步 IO 中逐行解析，避免 UI 卡死。
- **旧数据**：保留 `simhub` / `simhub_datastore` 历史记录；仅新录制使用独立 JSONL，不写 garage 表。
- **回退**：本次不删除数据库旧数据；如需回退到上一版本，旧版仍可读取其历史数据。
