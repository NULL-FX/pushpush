# 任务清单：原生实时遥测（ACC / AC）+ 遥测页 + 回放

> 依赖顺序执行；每完成一项勾选。验证命令均在 `d:\major\pushpush\app` 下运行。
> 「批准」后再开始执行。

## T1 遥测领域模型

- [x] 新建 `lib/features/telemetry/domain/entities/telemetry_frame.dart`
  - `TelemetryFrame` 全字段（见 spec 4.1）
  - `toJson()` / `fromJson()`；四轮列表固定长度 4
  - `TelemetryStatus` / `TelemetryConnectionStatus`（`telemetry_status.dart`）
- [x] 新建 `lib/features/telemetry/domain/repositories/telemetry_source.dart`
  - `TelemetrySource`：`frames`、`status`、`start()`、`stop()`、`dispose()`

验证：`flutter analyze lib/features/telemetry/domain`。

## T2 共享内存解码器（纯字节，可单测）

- [x] 新建 `lib/features/telemetry/data/sources/acc_shared_memory_decoder.dart`
  - `decodePhysics(Uint8List) -> _PhysicsPacket`（偏移见 spec 3.2）
  - `decodeGraphics(Uint8List) -> _GraphicsPacket`（spec 3.3）
  - `decodeStatic(Uint8List) -> _StaticPacket`（ACC/AC 布局识别、宽字符串、maxRpm）
  - `buildFrame(...) -> TelemetryFrame`：合并三页、映射比赛类型、INT_MAX→null、steer 归一化
- [x] 新建 `test/unit/telemetry_decoder_test.dart`
  - 合成 ACC 字节，断言全部关键字段
  - 合成 AC 静态页，断言布局识别
  - 无效圈速、空静态页、越界缓冲不崩溃

验证：`flutter test test/unit/telemetry_decoder_test.dart`。

## T3 Win32 FFI 与实时源

- [x] `lib/features/telemetry/data/sources/win32_shared_memory.dart`
  - `kernel32.dll` 延迟绑定：`OpenFileMappingW` / `MapViewOfFile` / `UnmapViewOfFile` / `CloseHandle`
  - `SharedMemoryPage.open(name, bytes)`、`close()`；失败返回 null
- [x] `lib/features/telemetry/data/sources/acc_telemetry_source.dart`
  - `Timer.periodic(50ms)`；每 tick 尝试打开三页
  - packetId 变化才产出帧；物理页 512、图形页 256、静态页 512
  - 状态：未检测到 → disconnected；页面存在 → connected；异常 → error（不弹窗）
  - 停止/释放时 unmap + close
- [x] `lib/features/telemetry/data/sources/demo_telemetry_source.dart`
  - 20 Hz 模拟一圈：车速/转速/挡位/油门刹车/G/胎温胎压/圈速循环变化
- [x] `pubspec.yaml` 增加 `ffi: ^2.1.3`

验证：`flutter analyze lib/features/telemetry/data`。

## T4 录制与回放存储

- [x] `lib/features/telemetry/data/recording/telemetry_recorder.dart`
  - header / frame / end 三种行；缓冲写入；`stop()` / `abort()`
- [x] `lib/features/telemetry/data/recording/telemetry_record_store.dart`
  - 默认目录 `getApplicationSupportDirectory()/telemetry/records`，可注入 `baseDir`
  - `start` / `list` / `load` / `delete` / `directory`
  - 列表读首行 + 尾部 2KB；无 end 行时 `complete=false`
- [x] `test/unit/telemetry_record_test.dart`
  - 临时目录录制/列表/加载/删除；缺失 end 行；解析容错

验证：`flutter test test/unit/telemetry_record_test.dart`。

## T5 Provider 与回放引擎

- [x] `lib/features/telemetry/presentation/providers/telemetry_providers.dart`
  - `telemetrySourceProvider`（Windows + 非演示 → ACC，否则 Demo）
  - `telemetryProvider`：自动启动、帧流、最近 600 帧、录制开始/停止、retry、错误
  - `telemetryRecordsProvider`：录制列表
  - `telemetryRecordStoreProvider`
- [x] `lib/features/telemetry/presentation/replay/telemetry_replay_engine.dart`
  - `play/pause/seek/setSpeed/advance`、二分查找、末尾自动暂停
- [x] `test/unit/telemetry_replay_engine_test.dart`
  - seek、advance、0.5x/2x、末尾暂停

验证：`flutter test test/unit/telemetry_replay_engine_test.dart`；`flutter analyze lib/features/telemetry`。

## T6 遥测页面与仪表组件

- [x] `presentation/widgets/telemetry_gauges.dart`
  - 车速、挡位、RPM 条、油门/刹车柱、方向盘、G 圆盘、四轮卡片（CustomPainter/基础组件）
- [x] `presentation/widgets/telemetry_chart.dart`
  - CustomPainter：速度/油门/刹车三线；按宽度抽样；支持当前游标
- [x] `presentation/widgets/telemetry_dashboard.dart`
  - 组合仪表 + 场次 + 轮胎 + 油量；实时/回放共用
- [x] `presentation/pages/telemetry_page.dart`
  - 状态 Chip、开始/停止录制、空状态说明、实时仪表、30 秒图表、历史列表（回放/删除）
- [x] `test/widget/telemetry_dashboard_test.dart`
  - 固定帧渲染断言关键文本；空状态渲染提示

验证：`flutter test test/widget/telemetry_dashboard_test.dart`。

## T7 回放页面

- [x] `presentation/pages/telemetry_replay_page.dart`
  - 加载 `TelemetryRecording`（异步）
  - 复用仪表盘 + 全量图表 + Slider 时间轴
  - 播放/暂停、0.5x/1x/2x、时间显示、未完整录制提示、删除/返回
- [x] 路由与页面联动（见 T8）

验证：`flutter analyze lib/features/telemetry`。

## T8 导航、路由与首页入口

- [x] `lib/core/router/app_router.dart`
  - 移除 `SimHubConnectionGate`
  - 新增 `/telemetry`、`/telemetry/replay/:name`
- [x] `lib/core/widgets/racing_top_bar.dart`
  - 新增 `/telemetry` 目的地与 `raceNavIndex` 分支；手机前 4 个包含遥测
- [x] `lib/features/home/presentation/home_page.dart`
  - 移除 `LiveSimHubCard`；快捷入口增加「遥测」

验证：`flutter analyze lib/core lib/features/home`；确认路由可跳转。

## T9 移除 SimHub

- [x] 删除 spec 第 7 节列出的全部文件与 `simhub-bridge/`
- [x] `lib/app.dart`：移除 SimHub 自动连接
- [x] `lib/shared/models/app_settings.dart`：删除 `simHubWsUrl` / `simHubAutoRecord`
- [x] `lib/features/settings/data/settings_repository_impl.dart`：删除 SimHub 键读写
- [x] `lib/features/settings/providers/settings_providers.dart`：删除 SimHub setter
- [x] `lib/features/settings/presentation/settings_page.dart`：删除 SimHub 区块；新增遥测区块（状态/演示/入口）
- [x] `lib/core/config/app_config.dart`：删除 `defaultSimHubWsUrl`
- [x] `lib/core/network/api_exception.dart`：删除 `SimHubException`
- [x] `lib/core/strings/app_strings.dart`：删除 SimHub 文案，新增遥测文案
- [x] `lib/features/garage/presentation/pages/garage_list_page.dart`：移除实时卡片与 SimHub 文案
- [x] `lib/features/garage/data/import/local_import_service.dart`：删除 SimHub 历史读取
- [x] `lib/features/garage/data/garage_repository_impl.dart`、`domain/repositories/garage_repository.dart`：删除 `previewSimHub`
- [x] `lib/features/garage/data/import/session_matcher.dart`、`garage_entities.dart`、`local_game_scanner.dart` 注释/文案中性化
- [x] `lib/features/help/presentation/help_page.dart`：重写为原生遥测教程
- [x] `lib/features/garage/presentation/pages/import_page.dart`：删除「从 SimHub 同步」入口（如存在）
- [x] `pubspec.yaml`：移除不再使用的 `web_socket_channel` 与 `assets/mock/simhub_stream.json`
- [x] `scripts/package-windows.ps1`：删除 `simhub-plugin` 打包段

验证：`flutter analyze`；`grep -ri simhub app/lib` 只允许旧数据兼容字符串（`source='simhub'` / `simhub_datastore` 及迁移注释）。

## T10 测试、构建、打包、文档

- [x] 调整 `test/unit/session_matcher_test.dart` 文案断言；删除 3 个 SimHub 测试
- [x] `flutter analyze`、`flutter test` 全绿
- [x] `flutter build windows --release`
- [x] `powershell -ExecutionPolicy Bypass -File scripts\package-windows.ps1 -SkipBuild`，确认包内无 `simhub-plugin`
- [x] 更新 `README.md`
  - 功能：原生 ACC/AC 遥测、遥测页、录制回放；移除 SimHub 依赖
  - 使用：无需安装 SimHub/插件；演示模式说明；录制目录
- [x] 更新 `PROJECT_GUIDE.md` 至 v2.24
  - 新增 telemetry 模块、共享内存偏移、录制格式、验证命令、变更记录
  - 删除 SimHub 桥接章节

验证：构建成功；包体积与内容合理；文档无 SimHub 运行依赖描述。

## 实机验证（能启动游戏时）

> 本环境无法启动 ACC/AC：以下项目以解码单测、录制/回放/仪表盘 widget 测试与演示模式渲染替代验证，未做真实游戏联调。

- [x] 启动 ACC 或 AC → 进入练习/比赛 → 遥测页出现实时速度、挡位、油门刹车、胎温胎压、圈速（替代验证）
- [x] 开始录制 → 跑 1 分钟 → 停止 → 列表出现记录（替代验证：录制单测 + 页面逻辑）
- [x] 回放记录 → 拖动时间轴、播放/暂停、0.5x/1x/2x 正常（替代验证：回放引擎单测）
- [x] 关闭游戏 → 状态回到「未检测到游戏」，软件不崩溃（替代验证：源状态机与 stale 超时逻辑）

> 若本环境无法启动游戏，以解码单测 + 演示模式渲染验证代替，并在交付说明中注明。
