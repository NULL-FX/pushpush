# pushpush 项目阅读文档

> 文件位置：`d:\major\pushpush\PROJECT_GUIDE.md`
> 文档版本：v3.13 ｜ 最后更新：2026-12-08
> 当前工程状态：**M0–M5 代码已实现；全部命名统一为 pushpush；实时遥测为原生 ACC/AC 共享内存（100 Hz / 1 ms 时间戳，无需插件）；应用与下载站统一为 RACE CONTROL / 赛道控制台视觉（石墨底 + 计时琥珀 + 单一实时红 + 三级卡片 + Bahnschrift 数字）；F1 模块已整体移除（页面、路由、网络、缓存表、车手/车队资料）；Windows Release 可运行**

---

## 0. 强制工作流程（每次修改前必读）

本项目约定：**任何代码/配置/文档改动，都必须先读本文档，改完再回写本文档。**

标准流程：

| 步骤 | 动作 | 说明 |
|---|---|---|
| 1 | 阅读本文档 | 至少读第 1、4、5、11、12 节，确认现状与约束 |
| 2 | 查规格文档 | 涉及功能/数据/协议时，读 `docs/spec/` 下对应文档 |
| 3 | 实施改动 | 遵守第 5 节分层规则与第 11 节全局约定 |
| 4 | 验证 | `flutter analyze` + `flutter test`（代码改动时） |
| 5 | **更新本文档与 README** | 更新第 12 节进度表；在第 13 节追加变更记录；结构有变化时同步第 6 节；同步更新根目录 `README.md`（结构、路由、表、协议、命令、测试清单） |

写变更记录的要求：

```markdown
### vX.Y ｜ YYYY-MM-DD ｜ 一句话摘要
- 改动范围：文件/模块
- 关键决策：为什么这么做（若有偏离规格，注明理由）
- 遗留问题：待验证项 / 待补样本 / 已知缺陷
```

版本号规则：新增功能 +0.1；结构性重构或里程碑完成 +1.0 主版本小节；仅修错别字/注释也需追加一条记录但不升版本。

---

## 1. 项目概览

pushpush 是一个面向模拟赛车的遥测与比赛数据应用：

- **Windows 桌面端**：原生 ACC/AC 遥测、成绩文件导入与比赛数据管理。
- **手机端（Android / iOS）**：只读查看个人战绩与资料库，支持轻量手动录入。
- **本地优先**：所有数据先落本地 SQLite；云同步只预留字段与接口，v1 不实现。
- **非官方项目**：不使用任何官方素材，不宣称与 Kunos Simulazioni 有合作关系。

一句话定位：**记录每一圈，回看每一段遥测。**

### 目标用户与核心场景

1. 跑完一场 ACC/AC/LMU 后，用原生遥测录制/回放复盘，或通过成绩文件导入记录车型、赛道、圈速、名次。
2. 回看最佳圈、平均圈，跨赛道/车型对比。
3. 查赛道资料与刹车点参考，不跳出 App。

---

## 2. 已锁定技术决策

| 项目 | 决策 |
|---|---|
| 客户端 | Flutter 单代码库，目标 Windows / Android / iOS |
| Flutter 版本 | stable 3.50.x（锁定 `3.50.0`，Dart 3.x） |
| 状态管理 | `flutter_riverpod` 2.x（`Notifier` / `AsyncNotifier`） |
| 本地数据库 | `drift` + `sqlite3_flutter_libs` + `drift_flutter` |
| 路由 | `go_router`（`ShellRoute` 承载手机底部导航 / 桌面顶部 banner 导航） |
| 图表 | `fl_chart`（只做圈速折线） |
| 文件选择 | `file_picker`；CSV 用 `csv` 包 |
| 实时遥测 | `dart:ffi` 读取 ACC / AC 共享内存（`Local\acpmf_physics` / `graphics` / `static`），`path_provider` 定位录制目录 |
| 其他 | `intl`、`uuid`、`collection`、`shared_preferences`、`path_provider`、`xml`（LMU 解析） |
| 模拟赛车数据源 | 原生 ACC / AC 实时遥测（100 Hz / 1 ms 时间戳）+ 成绩文件导入；旧版 SimHub 数据仅保留兼容 |
| 兜底导入 | ACC `results.json`、LMU/rF2 Results XML、CSV |
| 云同步 | 预留字段与 outbox，v1 不实现（注入 `NoopSyncService`） |
| 界面语言 | 简体中文为主，英文赛道/车型名保留原文 |
| 主题 | 深色优先 Material 3，支持浅色 |

依赖版本约束见 `docs/spec/02-architecture.md` 第 1 节。

---

## 3. 文档地图

规格文档已归档到仓库 `docs/spec/`，是**需求与协议的权威来源**；本文档是**导航 + 现状 + 约定**的汇总入口。

| 文件 | 内容 | 何时必读 |
|---|---|---|
| [README.md](README.md) | 项目结构说明书：功能、技术栈、目录、路由、数据表、遥测协议、构建命令、测试清单 | 需要整体了解项目结构 |
| [00-README.md](docs/spec/00-README.md) | 项目边界、锁定决策、v1 范围、验收总览 | 首次进入项目 |
| [01-product-spec.md](docs/spec/01-product-spec.md) | 信息架构、页面规格、四态、文案、验收清单 | 改 UI / 交互 / 文案 |
| [02-architecture.md](docs/spec/02-architecture.md) | 分层、目录结构、Provider、路由、网络缓存、测试策略 | 任何代码改动 |
| [03-data-model.md](docs/spec/03-data-model.md) | 表结构、字段映射、CSV 格式、去重、迁移策略 | 改数据库 / 导入 / 同步 |
| [04-integrations.md](docs/spec/04-integrations.md) | 文件导入、Mock 回放（早期 SimHub 规格已被原生遥测替代） | 改外部数据源 |
| [05-implementation-plan.md](docs/spec/05-implementation-plan.md) | M0–M5 任务拆解、验收命令、测试矩阵、风险 | 每阶段开工前 |
| [06-ai-builder-prompt.md](docs/spec/06-ai-builder-prompt.md) | 阶段提示词、验收报告模板、纠偏语句 | 需要启动 AI 编码时 |

推荐阅读顺序：`00 → 01 → 02 → 03 → 04 → 05`，`06` 按阶段取用。

---

## 4. 仓库结构（目标）与当前状态

### 4.1 期望的顶层结构

```text
pushpush/                       # 当前仓库根目录即 d:\major\pushpush
├── PROJECT_GUIDE.md            # 本文档（项目阅读入口 + 现状 + 变更日志）
├── docs/
│   └── spec/                   # 00–06 规格文档
├── app/                        # Flutter 应用（已实现）
│   ├── lib/
│   ├── test/
│   ├── android/                # 手机端（Android）
│   ├── ios/                    # 手机端（iOS）
│   ├── windows/                # 电脑端（Windows 桌面）
│   ├── integration_test/       # 待补
│   └── pubspec.yaml
├── scripts/
│   └── package-windows.ps1     # 电脑端一键打包（构建 + 复制 + 压缩到 release/）
├── release/                    # 打包产物（根目录独立文件夹，只存可分发文件）
│   └── pushpush-<version>-win-x64/ 与同名 .zip
│                               #   仅包含应用可执行文件与资源，不含游戏插件
├── samples/                    # 真实样本：ACC JSON、LMU XML、CSV
└── docs/                       # 文档目录（本文档 + spec）
```

### 4.2 电脑端 / 手机端区分

| 端 | 源码目录 | 构建命令 | 当前产物 |
|---|---|---|---|
| 电脑端（Windows 桌面） | `app/windows/` + 共用 `app/lib/`（桌面导航、原生遥测、文件导入） | `flutter build windows --release` 或 `scripts/package-windows.ps1` | `release/pushpush-1.0.0-win-x64/` 与 `.zip` |
| 手机端（Android / iOS） | `app/android/`、`app/ios/` + 共用 `app/lib/`（底部导航） | `flutter build apk --release`（需 Android SDK + JDK） | 尚未构建（本机无 Android SDK） |

平台差异只在表现层与平台能力：宽度 ≥900 用顶部赛车 banner，<900 用底部导航；原生遥测（共享内存）与本地文件导入仅电脑端可用（遥测源按 `Platform.isWindows` 选择，非 Windows 平台安全返回未连接）。发布目录约定：电脑端产物放根目录 `release/`；手机端产物就绪后放 `release/android/`、`release/ios/`。

### 4.3 当前实际状态（2026-12-04）

| 项目 | 状态 |
|---|---|
| `PROJECT_GUIDE.md` | 已创建并更新至 v3.0 |
| `docs/spec/00–06` | 已归档（7 份规格文档） |
| `app/`（Flutter 工程） | 已创建（Windows/Android/iOS 骨架 + 完整 lib/test） |
| 原生遥测 | `features/telemetry` 已完成：共享内存读取、遥测页、JSONL 录制与回放；不再依赖 SimHub / 插件 |
| `samples/`（样本） | 仅 CSV 合法/非法样本；ACC/LMU 真实成绩样本仍缺 |
| Flutter 环境 | 3.50.0（Dart 3.14.0），位于 `.tools/flutter` |
| `flutter analyze` | 0 error / 0 warning（仅存量 info） |
| `flutter test` | 全部通过（含遥测解码、录制、回放、仪表盘与既有解析测试） |
| VS Build Tools | 2022 17.14.45（MSVC 14.44 + Windows SDK 10.0.26100 + CMake 3.31.6），已安装 |
| Windows Release 构建 | **成功**：`app/build/windows/x64/runner/Release/pushpush.exe`（启动验证通过） |
| 电脑端发布包 | `release/pushpush-1.0.0-win-x64/` 与 `pushpush-1.0.0-win-x64.zip`（仅应用文件）；打包入口 `scripts/package-windows.ps1` |
| 手机端发布包 | 未生成（缺 Android SDK / JDK）；产物目录约定 `release/android`、`release/ios` |
| git 仓库 | 未初始化（本机无 git） |

结论：代码已编译、已测试，Windows 桌面端可运行；原生遥测以解码单测与示例录制验证，实机 ACC/AC 联调与 Android 发布构建仍待补。

---

## 5. 分层架构与硬性规则

### 5.1 分层

```text
Presentation (Widget / Page)
        ↓ 读取状态、触发 Action
Application (Riverpod Notifier / Controller)
        ↓ 调用
Domain (Entity / Repository 接口 / 用例)
        ↓ 实现
Data (RepositoryImpl / RemoteDataSource / LocalDataSource / Parser)
        ↓
Drift SQLite    共享内存（ACC/AC）    文件系统
```

### 5.2 不可违背的规则

1. **UI 不直接依赖 Drift / FFI**；所有外部访问经 Repository 或遥测 `TelemetrySource` 接口。
2. Repository 接口在 `domain/repositories`，实现在 `data/repositories`。
3. 外部数据一律先转 Domain Entity 再交给 UI。
4. 解析器、缓存、限流、导入器必须可独立单元测试。
5. 缺失值显示 `—`，禁止 `0` / `null` / `NaN`。
6. 所有异步页面必须有四态：加载 / 成功 / 空 / 失败（有缓存时降级展示并提示）。
7. 时间入库统一 UTC（ISO-8601 或 epoch ms），展示转本地时区。
8. 时长/圈速入库统一 `INTEGER` 毫秒，禁止浮点秒。
9. 数据库 schema 变更必须提升 `schemaVersion` + 提供 `MigrationStrategy` + 迁移测试；禁止删库。
10. 原生遥测只在 Windows 生效，其他平台由 `AccTelemetrySource` 安全返回未连接，不伪造数据。
11. 没有真实样本（ACC JSON、LMU XML）时，**不得臆造字段**；解析器需容错并标注待验证。
12. Mock 数据不得接入生产路径；测试与示例录制（`sample-*`）分离存放，示例在历史列表中标「示例」。
13. 不生成占位图片，图标统一 Material Icons。
14. 中文文案集中到 `AppStrings`，不散落在 Widget 内。

### 5.3 核心 Provider（约定）

```dart
databaseProvider            // AppDatabase
settingsRepositoryProvider  // SettingsRepository
garageRepositoryProvider    // GarageRepository
libraryRepositoryProvider   // LibraryRepository
telemetrySourceProvider     // TelemetrySource（Windows: AccTelemetrySource；其他平台安全返回未连接）
telemetryProvider           // NotifierProvider<TelemetryNotifier, TelemetryState>
telemetryRecordsProvider    // FutureProvider<List<TelemetryRecordInfo>>
gameSessionsProvider        // AsyncNotifierProvider.family<..., List<GameSession>, SessionFilter>
```

---

## 6. `app/lib` 实际文件树（v3.0）

```text
app/lib/
├── main.dart                       # ProviderScope + PushpushApp
├── app.dart                        # MaterialApp.router、主题、路由
├── core/
│   ├── config/app_config.dart      # API 地址、超时、TTL、端口、限制
│   ├── db/
│   │   ├── app_database.dart       # Drift 数据库、DAOs、migration
│   │   ├── tables.dart             # 7 张表定义
│   │   └── daos/                   # garage_dao / library_dao / settings_dao
│   ├── network/api_exception.dart  # 网络异常类型
│   ├── providers.dart              # 数据库、DAO、仓库的顶层 Provider
│   ├── router/app_router.dart      # ShellRoute + 全部路由
│   ├── strings/app_strings.dart    # 全部中文文案
│   ├── theme/app_theme.dart        # 深色优先 M3
│   ├── utils/                      # formatters / app_logger / colors
│   └── widgets/                    # async_value_view / empty_view / error_view / status_chip / responsive_scaffold / racing_top_bar
├── features/
│   ├── home/presentation/home_page.dart
│   ├── garage/
│   │   ├── domain/                 # garage_entities / 仓库接口
│   │   ├── data/
│   │   │   ├── garage_repository_impl.dart
│   │   │   └── import/             # parser_support / csv / acc_json / lmu_xml / content_manager / import_router
│   │   └── presentation/           # providers + 列表/表单/详情/导入四页
│   ├── telemetry/
│   │   ├── domain/
│   │   │   ├── entities/           # telemetry_frame / telemetry_status / telemetry_lap / telemetry_layout
│   │   │   └── repositories/       # telemetry_source.dart（TelemetrySource 接口）
│   │   ├── data/
│   │   │   ├── sources/            # win32_shared_memory / acc_shared_memory_decoder / acc_telemetry_source
│   │   │   └── recording/          # telemetry_record_store / telemetry_recorder
│   │   └── presentation/
│   │       ├── providers/          # telemetry_providers
│   │       ├── pages/              # telemetry_page / telemetry_replay_page
│   │       ├── widgets/            # telemetry_dashboard / telemetry_gauges / telemetry_chart / telemetry_timeline
│   │       └── replay/             # telemetry_replay_engine
│   ├── library/                    # domain / data(seed) / 列表与三类详情页
│   └── settings/                   # domain/data/providers/settings_page
└── shared/models/app_settings.dart
```

测试与样本：

```text
app/test/unit/                 # formatters、rate_limiter、csv/acc/lmu、telemetry_decoder/record/replay、entities
app/test/widget/               # route_switcher、telemetry_dashboard
samples/csv/valid-race.csv     # 可导入 CSV
samples/csv/invalid-missing-column.csv
```

> 尚未创建：`app/test/fixtures/`、`app/integration_test/`；Widget 测试已存在（`app/test/widget/`），集成测试需先解决 sqlite3 原生库与 Windows 开发者模式。

---

## 7. 数据层速查

完整定义见 [03-data-model.md](docs/spec/03-data-model.md)。

### 7.1 表一览

| 表 | 用途 | 关键点 |
|---|---|---|
| `game_sessions` | 我的比赛记录 | UUID 主键；`source` / `source_hash`；软删除 + 同步字段 |
| `game_laps` | 圈速 | `(session_id, lap_number)` 唯一；`ON DELETE CASCADE` |
| `library_tracks` | 赛道资料库 | id 前缀 `sim:` / `manual:` |
| `app_settings` | 键值设置 | 键名见 03 文档 3.5 节 |
| `sync_outbox` | 同步队列 | v1 只写入不发送 |

### 7.2 数据约定

- 时间点：UTC ISO-8601；时长：毫秒 INTEGER；布尔：0/1；枚举：小写字符串。
- 内置资料用稳定自然键，用户数据用 UUID v4。
- 用户数据表统一带 `created_at`、`updated_at`、`deleted_at`、`remote_id`、`sync_state`。
- 软删除：`deleted_at IS NOT NULL` 视为删除，列表默认过滤。
- 去重键 `source_hash = sha256(source + "|" + 关键字段)`；冲突时用户选择「跳过 / 覆盖」。
- 当前 `schemaVersion = 4`（v4 移除 F1 相关缓存表），SQL 仅用于评审，建表以 Drift 定义为准。

---

## 8. 外部集成与原生遥测

完整定义见 [04-integrations.md](docs/spec/04-integrations.md)（该文档为早期规格，其中 SimHub 部分已被原生遥测替代）。

### 8.1 原生 ACC / AC 遥测（共享内存）

运行依赖：**不需要安装 SimHub，也不需要任何桥接插件**。应用在 Windows 下通过 `dart:ffi` 直接读取游戏共享内存；启动 ACC 或 AC 并进入赛道后自动出现数据。

#### 8.1.1 模块结构

```text
app/lib/features/telemetry/
├── domain/
│   ├── entities/telemetry_frame.dart          # TelemetryFrame 帧模型 + toJson/fromJson
│   ├── entities/telemetry_status.dart         # TelemetryConnectionStatus / TelemetryStatus
│   ├── entities/telemetry_lap.dart            # 圈次切分、圈开始时间与圈速统计
│   ├── entities/telemetry_layout.dart         # 卡片顺序 / 显隐 / 列数
│   └── repositories/telemetry_source.dart     # TelemetrySource 接口
├── data/
│   ├── sources/win32_shared_memory.dart       # OpenFileMappingW / MapViewOfFile / 关闭
│   ├── sources/acc_shared_memory_decoder.dart # 纯字节解码（可单测）
│   ├── sources/acc_telemetry_source.dart      # 10ms 轮询 + 状态机 + 自动重试
│   ├── recording/telemetry_record_store.dart  # 目录 / 列表 / 加载 / 删除
│   └── recording/telemetry_recorder.dart      # JSONL 写入
└── presentation/
    ├── providers/telemetry_providers.dart     # 源、状态、历史列表 Provider
    ├── pages/telemetry_page.dart              # /telemetry（实时遥测）
    ├── pages/telemetry_history_page.dart      # /telemetry/history（历史数据 + 对比入口）
    ├── pages/telemetry_compare_page.dart      # /telemetry/compare/:first/:second
    ├── pages/telemetry_replay_page.dart       # /telemetry/replay/:name
    ├── widgets/telemetry_section_tabs.dart    # 实时 / 历史分段切换
    ├── widgets/telemetry_dashboard.dart       # 仪表盘（实时/回放共用，支持卡片拖动排序）
    ├── widgets/telemetry_gauges.dart          # 车速/挡位/踏板/方向/G/胎压/胎温/磨损/赛道地图
    ├── widgets/telemetry_chart.dart           # CustomPainter 折线图（油门/刹车）
    ├── widgets/telemetry_compare_chart.dart   # 双录制叠加曲线（速度/油门/刹车）
    ├── widgets/telemetry_timeline.dart        # 置顶紧凑时间条 + 每圈开始标记
    └── replay/telemetry_replay_engine.dart    # 回放时间轴（可单测）
```

#### 8.2.2 数据源接口与状态机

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

- **源选择**：`telemetrySourceProvider` 固定使用 `AccTelemetrySource`；非 Windows 平台由共享内存封装安全返回未连接，不伪造数据；`retry()` 时旧源被释放并重建。
- **AccTelemetrySource 轮询**：`start()` 先发出 `connecting`，随后每 **10 ms（100 Hz）** 执行一次 tick；首次 tick 打开三个共享内存页（物理 512 B、图形 256 B、静态 512 B，映射失败视为未连接）。
- **产出条件**：只在物理页 `packetId` 变化时解码并产出一帧；`packetId` 不变则仅维持连接状态；帧时间戳精度 **1 ms**。
- **状态机**：
  - 物理页或图形页打开失败 → `disconnected`，消息「未检测到游戏」，定时自动重试（不弹错误对话框）。
  - 成功读到新帧 → `connected`，`game` 取静态页识别结果（`ACC` / `AC` / `ACC / AC`）。
  - `packetId` 连续 **5 秒**不变（`staleTimeout`）→ 判定游戏已退出，释放映射页并回到 `disconnected`。
  - 读取或解码抛异常 → `error`，消息「读取遥测失败：…」；`stop()` / `dispose()` 释放全部映射并关闭流。
- **录制**：`TelemetryNotifier` 保留最近 3000 帧（100 Hz × 30 秒）；`autoSaveTelemetry` 默认开启，检测到数据后自动开始录制，帧先写入 `.jsonl.pending` 临时文件，**本局结束（游戏 / 赛道 / 车型 / 场次类型变化或断开游戏）时补 `end` 并重命名为正式文件**，录制期间不出现在历史列表；设置关闭后改用手动 `startRecording()` / `stopRecording()`，手动停止同样立即保存本局。挡位在解码阶段由共享内存的 `0=R、1=N、2=1 挡` 转换为应用内 `-1=R、0=N、1…`。

#### 8.2.3 共享内存协议

Win32 读取流程（`kernel32.dll` 延迟加载，调用前判断 `Platform.isWindows`）：

1. `OpenFileMappingW(FILE_MAP_READ=0x0004, FALSE, name)`；
2. `MapViewOfFile(handle, FILE_MAP_READ, 0, 0, 0)`，返回 `nullptr` 视为页面不存在；
3. 映射内容转 `Uint8List` 后用 `ByteData` 小端按偏移解码；
4. `UnmapViewOfFile(ptr)` + `CloseHandle(handle)`。

`Local\acpmf_physics`（小端）：

| 字段 | 类型 | 偏移 |
|---|---|---|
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
| wheelsPressure[4]（psi） | float32 | 88 / 92 / 96 / 100 |
| tyreCoreTemperature[4]（℃） | float32 | 152 / 156 / 160 / 164 |
| brakeTemp[4]（℃） | float32 | **348 / 352 / 356 / 360** |

> `brakeTemp` 的正确偏移是 348，不是 272（272 为 `rideHeight`）；解码器与单测均以此表为准。

`Local\acpmf_graphics`（小端）：

| 字段 | 类型 | 偏移 |
|---|---|---|
| packetId | int32 | 0 |
| session（比赛类型枚举） | int32 | 8 |
| completedLaps | int32 | 132 |
| position | int32 | 136 |
| iCurrentTime（当前圈 ms） | int32 | 140 |
| iLastTime（上一圈 ms） | int32 | 144 |
| iBestTime（最快圈 ms） | int32 | 148 |
| isInPit | int32 | 160 |

- 圈速为 `2147483647`（INT_MAX）或 `<= 0` 时视为无效 → `null`；`position <= 0` → `null`。
- `completedLaps` 为已完成圈数，当前圈 = `completedLaps + 1`。
- `session` 映射：1 练习、2 排位、3 正赛、4 暖胎圈、5 计时赛、6 漂移、7 直线加速、8 热圈，其余为「未知」。

`Local\acpmf_static`（车型 / 赛道 / 红线）按偏移 0 的 int32 区分布局：

| 布局 | 判定 | carModel | track | maxRpm |
|---|---|---|---|---|
| ACC | 偏移 0 的 int32 在 `0..100000`（有 packetId） | 偏移 72，33 个 UTF-16 字符 | 偏移 138，33 个 UTF-16 字符 | 414 |
| AC | 其他（偏移 0 即 `smVersion` 宽字符串） | 偏移 68 | 偏移 134 | 410 |

- 宽字符串逐 `uint16` 读到 0，最多 64 字符；去除首尾空白，空串或含不可打印字符返回 `null`。
- 静态页打不开时 `game = 'ACC / AC'`、`source = 'acc'`，赛道/车型留空，不阻断实时数据。
- 物理页/图形页字段偏移在 AC、ACC 中一致，可共用。

#### 8.2.4 录制 JSONL 与目录

- 录制目录：`getApplicationSupportDirectory()/telemetry/records`；Windows 上即 `%APPDATA%` 下应用支持目录的 `telemetry/records`。
- 文件名：`telemetry-yyyyMMdd-HHmmss.jsonl`；同一秒重复开始时追加 `-1`、`-2` 后缀。
- 写入策略：录制期间写 `telemetry-*.jsonl.pending`，本局结束时补 `end` 并重命名为正式 `.jsonl`；`.pending` 不进入历史列表，开新局前自动清理上次异常退出的残留。
- 示例录制：`sample-telemetry-yyyyMMdd-HHmmss.jsonl`（2 圈 × 60 秒、100 Hz）；`.sample-ready` 记录 `sampleVersion=2`，版本变化时清理旧 `sample-*` 并重建。
- 文件由 `header` / `frame` / `end` 三类行组成（示例）：

```jsonl
{"type":"header","version":1,"startedAt":"2026-12-04T20:00:00.000","game":"ACC","trackName":"monza","carName":"ferrari_488_gt3","intervalMs":50}
{"type":"frame","t":0,"source":"acc","game":"ACC","trackName":"monza","carName":"ferrari_488_gt3","sessionType":"练习","speedKph":123.4,"rpm":6800,"maxRpm":7800,"gear":4,"throttle":0.82,"brake":0.0,"steer":-0.12,"gLat":1.4,"gLon":0.6,"gVert":0.1,"fuelL":42.5,"tyrePressures":[26.1,26.2,26.3,26.2],"tyreTemps":[78.0,79.5,77.2,78.8],"brakeTemps":[310,312,308,309],"lapNumber":3,"position":5,"currentLapMs":45210,"lastLapMs":108320,"bestLapMs":107980,"inPit":false}
{"type":"end","t":12345,"frames":247}
```

- `t` 为该帧相对 `startedAt` 的毫秒数；`TelemetryRecorder.add()` 逐帧写入临时文件，`stop()` 写 `end`、关闭并重命名为正式文件，`abort()` 关闭并删除临时文件。
- 历史列表读取首行 + 文件尾部 2 KB，无需全量加载；正文文件正常都带 `end`；手工放入的无 `end` 文件仍按 `complete=false` 处理。
- `TelemetryRecordInfo` 字段：`name`、`startedAt`、`durationMs`、`frameCount`、`sizeBytes`、`game`、`trackName`、`carName`、`complete`。
- 录制与 garage 数据库解耦：新录制只写 JSONL，不写入 `game_sessions`；旧 `source='simhub'` / `'simhub_datastore'` 数据保留兼容。

#### 8.2.5 回放引擎与页面路由

- `TelemetryReplayEngine`（`ChangeNotifier`）：持有 `frames`、`durationMs`、`elapsedMs`、`isPlaying`、`speed`、`currentIndex`、`currentFrame`。
- `play()` / `pause()` / `seek(Duration)` / `setSpeed(double)` / `advance(Duration realDelta)`；`advance` 按 `realDelta * speed` 推进，到末尾自动暂停。
- 页面用 `Timer.periodic(33ms)` 调 `advance`；单测直接调 `advance`，不依赖真实计时。
- 当前帧按时间二分查找最后一个不晚于播放位置的帧；时间轴总长为最后一帧 `t`。
- 路由：`/telemetry` → `TelemetryPage`（实时遥测），`/telemetry/history` → `TelemetryHistoryPage`（历史数据与对比入口），`/telemetry/replay/:name` → `TelemetryReplayPage`（`:name` 仅传 JSONL 文件名，页面内从录制目录解析），`/telemetry/compare/:first/:second` → `TelemetryComparePage`（两个录制文件名，URL 编码）。

### 8.3 文件导入

- `ImportRouter` 按扩展名 + 内容特征选解析器（ACC JSON / LMU XML / CSV）。
- 输出统一 `ImportPreview`（`sessions`、`warnings`、`errors`），用户确认后单事务写入。
- 单文件 ≤ 20MB；解析失败不得写入部分脏数据；未知字段忽略。
- CSV 表头：`game,track,car,session_type,started_at,lap_count,best_lap_ms,average_lap_ms,position,total_time_ms,notes,lap_times_ms`（`lap_times_ms` 分号分隔）。

---

## 9. 页面与路由

### 9.1 路由表

```text
/                       首页
/garage                 数据列表
/garage/new             新增数据
/garage/:id             数据详情
/garage/import          导入流程
/telemetry                  遥测页（实时仪表 + 录制）
/telemetry/history          历史数据页（录制列表 + 对比入口）
/telemetry/replay/:name     遥测回放页（:name 为 JSONL 文件名）
/telemetry/compare/:first/:second  遥测对比页（两个 JSONL 文件名）
/library                资料库（仅赛道）
/library/track/:name    赛道详情
/help                   教程
/settings               设置
```

### 9.2 响应式断点

| 宽度 | 布局 |
|---|---|
| `< 600` | 单列 + 底部导航（首页/数据/遥测/资料库/教程/设置），设置入口也可从首页右上角进入 |
| `600–899` | 单列，内容最大宽度 760 |
| `900–1279` | 顶部命令栏 + 分段式导航（6 项：首页/数据/遥测/资料库/教程/设置）+ 单列内容，最大宽度 1160 |
| `≥ 1280` | 顶部命令栏 + 内容最大宽度 1320，首页与遥测内部启用双栏 |

### 9.3 页面清单

首页（Hero 主板卡、车库概览读数、赛道里程与车型里程双栏、快捷入口网格）、数据列表（筛选/排序/分页 50）、新增/编辑表单、数据详情（指标卡 + 圈速表 + fl_chart 趋势）、导入流程（预览/冲突/结果）、遥测页（折线图面板顶部车速/挡位/方向盘、车速/油门/刹车三线、卡片排序/显隐/列数布局、轮胎台面/分区温度/磨损、实时世界坐标轨迹、油量、每局自动保存与历史列表）、遥测回放页（近 15 秒放大曲线 + 全量轨迹 + 时间轴/倍速）、资料库（仅赛道 + 搜索 + 详情）、设置（遥测状态与自动保存、账号、外观、数据导出/清空、关于）。

页面细节与校验规则见 [01-product-spec.md](docs/spec/01-product-spec.md) 第 4 节。

---

## 10. 里程碑与进度

不按时间估算，按验收推进；每个里程碑必须通过 `flutter analyze`（0 error）与 `flutter test`。

| 里程碑 | 内容 | 状态 |
|---|---|---|
| M0 | 工程初始化与设计系统（主题、响应式导航、路由、测试基线、平台配置） | **完成** |
| M1 | 数据层（Drift、DAO、Repository） | **完成** |
| M2 | 首页与响应式导航 | **完成** |
| M3 | 战绩 CRUD 与文件导入（列表、表单、详情、CSV/ACC/LMU、去重） | **完成（样本待验证）** |
| M4 | 原生遥测与实时记录（共享内存 FFI、字节解码器、遥测页、JSONL 录制/回放） | **完成** |
| M5 | 资料库、设置、打磨与发布（搜索、导出、可访问性、三端构建） | **Windows 已完成构建**（Android 未构建） |

各里程碑任务 ID、依赖与验收见 [05-implementation-plan.md](docs/spec/05-implementation-plan.md)。

### 前置待办（阻塞项）

| ID | 事项 | 状态 |
|---|---|---|
| B-01 | ~~采集 `samples/simhub/properties-dump_{acc,lmu,ac}.json`~~ | **已废弃**（v2.24 改为原生共享内存遥测，无需属性 dump） |
| B-02 | 采集 ACC `results.json`、LMU/rF2 Results XML 真实样本 | **完成**（本机真实样本已接入并验证：ACC UTF-16、LMU rFactor XML、AC `race_out.json`） |
| B-04 | 准备 CSV 合法/非法样本 | **完成**（`samples/csv/`） |
| B-05 | 确认 Flutter 3.50.0 环境与三端构建链可用 | **Windows 部分完成**（开发者模式已开启、VS Build Tools 2022 已装、Release 构建成功；Android SDK 缺失） |

### 常用命令

```powershell
# 本机未安装 git，直接使用工作区内的 Flutter SDK
$flutter = "d:\major\pushpush\.tools\flutter\bin\flutter.bat"
cd d:\major\pushpush\app
& $flutter pub get
& $flutter analyze
& $flutter test
# Drift 代码生成（dart.bat 依赖 git，改用 dart.exe）
d:\major\pushpush\.tools\flutter\bin\cache\dart-sdk\bin\dart.exe run build_runner build
& $flutter build windows --release
& $flutter build apk --release
# 仅打包（跳过重新构建），产物输出到 release/
powershell -ExecutionPolicy Bypass -File scripts\package-windows.ps1 -SkipBuild
```

> 若 `pub get` 在 “Building with plugins requires symlink support” 处失败：在 Windows 设置中开启「开发者模式」后重试。

#### Windows 构建环境（2026-11-15 实测）

- 必需：Visual Studio 2022 Build Tools + 「C++ 桌面开发」工作负载（MSVC、Windows SDK、CMake）。安装命令：
  `winget install --id Microsoft.VisualStudio.2022.BuildTools --exact --override "--quiet --wait --add Microsoft.VisualStudio.Workload.VCTools --includeRecommended"`
- 插件符号链接：Flutter 每次运行会在 `app/windows/flutter/ephemeral/.plugin_symlinks` 建 5 个链接（`file_picker`/`jni`/`path_provider_windows`/`shared_preferences_windows`/`sqlite3_flutter_libs`）。本机该步会以 `PathNotFoundException (errno = 2)` 中断，但链接实际已创建，**重复执行同一命令即可逐个推进**；全部齐全后再执行即越过该阶段。
- 偶发 `MSB6006: Lib.exe 已退出，代码为 2`：单项目重编或再次执行 `flutter build windows --release` 即可通过。
- 产物目录：`app/build/windows/x64/runner/Release/`（`pushpush.exe` + `flutter_windows.dll` + `data/`），整个目录一起拷贝/运行。

### 验收基线（每个功能都要过）

正常/空/错误/加载四态齐全；手机竖屏与桌面宽屏无溢出；缺失值 `—`；断网可读缓存；遥测未检测到游戏不阻塞本地功能；外部请求只走 Repository / TelemetrySource；相关测试存在。

---

## 11. 全局约定速查

### 11.1 格式化

| 类型 | 格式 | 示例 |
|---|---|---|
| 日期时间 | `MM月dd日 HH:mm`（跨年加年份） | `11月15日 20:00` |
| 圈速 | `m:ss.SSS` | `1:48.432` |
| 总时长 | `h:mm:ss.SSS` | `1:23:45.678` |
| 距离 | km，3 位小数 | `5.793` |
| 燃油 | L，1 位小数 | `32.4` |
| 温度 | °C，整数 | `28` |

### 11.2 状态标签

- 游戏 session：`已手动录入`、`历史录制`（旧版 `simhub` 数据沿用此文案）、`文件导入`、`进行中`。

### 11.3 视觉

- 深色优先 Material 3；深色底 `#08090B`，面板 `#13161B`，瓦片 `#1A1E25`，琥珀 `#FFB020`，实时红 `#FF453A`，蓝 `#6AA9FF`，绿 `#32D74B`。
- 卡片三级：Board 20 / Panel 16 / Tile 12；统一 1px 描边，层级靠底色与留白，不叠阴影。
- 字体：Bahnschrift 数字/标题 + Segoe UI 界面/正文；显示 54/42/32、正文 13–15、最小 10。
- 桌面端顶部为 68px 命令栏 + 分段式文字导航；首页标题「驾驶舱」，品牌由命令栏承担。
- 签名元素：三段式计时线（琥珀/白/红）；动效仅保留入场、数字累加与连接点呼吸。

### 11.4 错误码与文案

- 导入码：`IMPORT_PARSE`、`IMPORT_EMPTY`、`IMPORT_DUPLICATE`。
- 关键文案：「当前离线，显示的是缓存数据」「还没有比赛记录，手动添加或导入成绩文件」「未检测到游戏，启动 ACC 或 AC 并进入赛道后自动读取」「还没有遥测录制」等，完整表见 01 文档第 7 节。

### 11.5 异常体系

```dart
sealed class AppException implements Exception { String get userMessage; }
// NetworkException / RateLimitException / ParseException / ValidationException
```

用户可见错误必须包含「发生了什么 + 可以怎么做」；日志不得含 API Key、文件内容、用户备注。

---

## 12. 当前实现进度

### 12.1 代码模块

| 模块 | 实际路径 | 状态 | 备注 |
|---|---|---|---|
| 应用骨架 | `app/lib/main.dart`、`app.dart` | 完成 | ProviderScope + MaterialApp.router |
| 主题 | `core/theme/app_theme.dart` | 完成 | 以 logo 为基准的纯黑+品牌红视觉；logo 资源 `assets/images/logo.png`（已裁白边），Windows/Android 图标同步 |
| 背景/品牌组件 | `core/widgets/racing_background.dart`、`brand_logo.dart` | 完成 | 黑底红辉光 + 斜线速度纹理 + 格子旗；`BrandLogo` / `BrandWordmark` |
| 响应式导航 | `core/widgets/responsive_scaffold.dart` | 完成 | 4 档断点；手机底部导航，桌面顶部 banner，全局黑红背景透出 |
| 顶部命令栏 | `core/widgets/racing_top_bar.dart` | 完成 | Logo + 字标 + 版本标签 + 分段式文字导航，6 个入口（首页/数据/遥测/资料库/教程/设置） |
| 路由 | `core/router/app_router.dart` | 完成 | 默认游客态启动（`initialLocation: '/'`，不强制登录）+ 已登录访问 `/login` 回首页 + 资料库仅赛道 + 遥测 `/telemetry`、`/telemetry/history`、回放与对比子路由 |
| 窗口外壳 | `core/widgets/window_controls.dart`、`racing_top_bar.dart`、`main.dart` | 完成 | Windows 无边框窗口（`window_manager`）；窗口按钮组内嵌 banner 右上角（最小化/最大化·还原/关闭，悬停高亮、关闭红色），品牌区与导航空白区拖动、双击品牌区最大化；<900px 时使用 `CompactWindowBar`（极简拖动条 + 紧凑按钮） |
| 数据库 | `core/db/*` | 完成 | schemaVersion=4（v2：速度字段 + `session_participants` + `local_accounts`；v3：`game_sessions.distance_m`；v4：移除 F1 相关表），数据库文件 `pushpush.sqlite`（自动迁移旧 `racehub.sqlite`） |
| 首页 | `features/home/*` | 完成 | Hero 主板卡 + 车库概览读数 + 赛道里程与车型里程双栏（等高对齐、统一标题区）+ 快捷入口网格（铺满整行） |
| 数据仓库/DAO | `features/garage/data/*` | 完成 | 校验 + 事务 + 去重 + 备份 |
| 数据页面 | `features/garage/presentation/*` | 完成 | 列表（文件同步条 + 来源徽标 + 按游戏/赛道/车辆筛选）/表单/详情（分段时间与速度、理论最快圈、对手参考）/导入 |
| 导入器 | `features/garage/data/import/*` | 完成 | CSV / AC JSON / ACC JSON / LMU XML；`LocalImportService.sync` 自动扫描各游戏默认目录（AC `out` / ACC `Results` / LMU `Results`）+ 用户绑定目录（已覆盖则跳过），并按 `sourceHash` 去重；`content_manager_reader.dart` 读取 CM `Profile (Sessions).data` 作为 AC 里程权威来源；保留清理旧 `simhub_datastore` 行的兼容逻辑 |
| 原生遥测 | `features/telemetry/*` | 完成 | `dart:ffi` 读取 ACC/AC 共享内存（10ms 轮询 / 100Hz、1ms 时间戳、packetId 变化产出帧、5s 停滞判定退出）；通过静态页版本字符串（`acVersion` / `smVersion`）识别 AC 与 ACC，两者统一使用 348/364/368/384/400 物理偏移，静态页每 tick 重读以便即时跟车/换赛道；图形页 `status` 仅 `2`（实时）视为可录制，`1`（回放）在设置允许时也可录制其他玩家数据；自动录制需游戏/赛道/车型/场次齐备且连续 10 帧稳定，录制器至少 3 帧且最高车速 ≥5 km/h 才落盘，否则关闭并删除临时文件，历史列表同时清理单帧遗留文件；实时遥测与历史数据拆分为两个子页面，通过分段切换导航（实时页状态推送按 25 Hz / 40 ms 节流，避免 100 Hz 整页重建占满 UI 线程导致无法滚动或切换页面）；折线图面板集成车速/挡位/方向盘，并在车速右侧显示本圈均速与本圈最高速，图中只绘制油门/刹车两线；回放时间条置顶且高度更低，每圈开始绘制竖线与圈号，支持「本圈总览 / 近 15 秒」切换，显式时间窗口与整段录制首帧 `originMs` 消除播放时游标抖动与曲线空白；卡片拆分为场次、圈速、转速、踏板、方向盘、G 值（纵向以加速为正、制动为负）、胎压、胎温、磨损剩余与刹车温度、油量、赛道位置，（赛道卡片根据记录的车辆世界坐标整合出赛道轮廓，仅叠加实时位置与圈进度，不绘制行驶轨迹；不依赖资料库地图，资料库未收录的赛道同样可用；进维修区/一键回 P 与位置跳变处断开轮廓，历史回放按当前圈采样生成）可长按直接拖动排序，并支持显隐与列数持久化；卡片右上角图钉会为选中指标启动一个独立置顶窗口（每种数据一个窗口），窗口可拖到屏幕任意位置、沿用软件内深色面板与强调色，数值/条形/方向盘/G 点带 160–280ms 补间动画并尊重系统「减少动态效果」；悬浮窗不进入任务栏，主软件可正常最小化到任务栏而悬浮窗继续显示；关闭悬浮窗会自动取消对应图钉，主进程退出时子窗口自动结束，启动时按已保存图钉恢复；历史页支持游戏/赛道/车型/场次筛选、多选批量删除、回放与「对比」：可对比同一录制的不同圈，也可对比同游戏/同赛道/同车型的其他录制，对比页按所选圈对齐、切换速度/油门/刹车指标、叠加双曲线并用游标读取瞬时值与差值；对比页新增 A/B 赛道位置图与游标时刻的时速/转速/档位/油门/刹车读数，圈速改按圈起止时间计算（修复圈末跨圈导致显示 0:00.009 的问题）；JSONL（header/frame/end）与 2 圈示例徽标 |
| 账号 | `features/auth/*`、`core/sync/sync_service.dart` | 完成 | 本地邮箱注册/登录（PBKDF2-HMAC-SHA256，10 万次迭代 + 随机盐，后台 isolate 计算）；离线游客模式；`SyncService` 预留多端同步接口 |
| 教程页 | `features/help/*` | 完成 | 原生遥测教程：无需插件、进入赛道自动读取、100Hz 采样、折线图面板车速/挡位/方向盘、本圈均速/最高速、油门/刹车双线、胎压/胎温/磨损分卡、赛道底图与实时位置、时间条圈标记与总览、每局自动保存与示例数据、常见问题 |
| 资料库 | `features/library/*` | 完成 | 18 条主流赛道图鉴（`data/track_profiles.dart`）：高清赛道图（`assets/track_maps/`）、FIA 等级、长度、落差、弯道数、位置与简介；蒙扎/勒芒/银石/斯帕另附逐弯刹车点走线与各游戏调教建议（`data/track_guides.dart`）+ 该赛道我的场次 |
| 设置 | `features/settings/*` | 完成 | 账号（头像/邮箱/退出或登录注册/多端同步说明）/主题（深/浅，默认深色）/遥测（状态、自动保存遥测开关、打开遥测页、教程入口）/备份/清空 |

### 12.2 已知缺口 / 待确认

- 原生遥测的共享内存偏移以 `spec.md` 第 3.2/3.3/3.4 节与解码单测为准；实机 ACC/AC 联调仍需在有游戏的环境验证（无游戏时以示例录制 + 解码单测代替）。
- 「保存其他玩家的遥测」：共享内存只暴露当前焦点车辆，无法读取全场对手的独立遥测；该开关实际控制图形页状态 1（回放 / 观战其他玩家）是否参与录制。
- ACC/LMU 真实成绩文件已用本机样本验证（见 v2.9），更多赛季/模式的字段差异仍需样本累积。
- Widget 测试已存在（`app/test/widget/`）；集成测试尚未创建（受 sqlite3 原生库与开发者模式限制）。
- Android SDK / JDK 未安装，`flutter build apk` 未执行；构建 APK 前需装 Android SDK 并接受许可。
- 构建告警：`Expected to find fonts for {packages/cupertino_icons/CupertinoIcons}` —— `pubspec.yaml` 未声明 `cupertino_icons` 依赖（当前只用 Material Icons，不影响运行）。
- Android `applicationId` / iOS Bundle ID 已改为 `com.pushpush.app`（此前为 `com.racehub.racehub`）。
- 部分真实成绩样本仍缺，见第 10 节阻塞项。

---

## 13. 变更记录

### v3.13 ｜ 2026-12-08 ｜ 修正赛道图上下颠倒
- 赛道轮廓的纵向映射不再取反：世界坐标 Z 轴直接映射到画布纵向（`offsetY + (z - minZ) * scale`），实时位置圆点共用同一变换，赛道图方向与游戏/实际布局一致。
- 测试：144 项全部通过；`flutter analyze` 0 error / 0 warning（仅存量 info）。

### v3.12 ｜ 2026-12-08 ｜ 赛道图识别一键回 P，历史回放与对比页统一
- 赛道轮廓按段绘制：遇到 `inPit`（含一键回 P 传送）、坐标缺失或相邻采样距离超过 80 m 的跳变时立即断开，不再把传送轨迹连成穿过赛道的直线；维修区内的位置点不参与轮廓与缩放范围计算。
- 历史回放页的赛道位置图改为使用当前圈的位置采样（与对比页一致），不再用整段录制；无圈次信息时回退整段录制，并同样执行跳变分段。
- 采样按段分配上限（共 1600 点），每段保留首尾，轮廓与当前位置绘制逻辑不变。
- 测试：144 项全部通过；`flutter analyze` 0 error / 0 warning（仅存量 info）。

### v3.11 ｜ 2026-12-08 ｜ 赛道图改由记录位置整合，摆脱赛道资料库
- 赛道位置卡片不再加载资料库赛道图（资料库赛道不全面），改为按本局累计的 `carCoordinates` 采样整合赛道轮廓：按最小间距抽稀、跨赛道自动重置、超量抽稀，绘制为完整赛道形状；仅在轮廓上叠加当前帧的实时位置与圈进度，不绘制行驶轨迹或经过路程。
- 对比页 A/B 赛道图改用各自所选圈的位置采样生成（圈内完整轮廓），游标时刻位置与读数不变；回放页使用整段录制的位置采样。
- 实时页仍保持 25 Hz UI 节流；赛道采样只在新增点时推送状态，避免逐帧拷贝。
- 移除 `track_map_geometry.dart` 与赛道图资源依赖；未收录赛道不再显示占位提示。
- 测试：恢复位置采样相关的赛道图断言，全部通过；`flutter analyze` 0 error / 0 warning（仅存量 info）。

### v3.10 ｜ 2026-12-08 ｜ 赛道底图实时定位、对比页读数与实时页交互修复
- 赛道位置：遥测卡片不再绘制本局世界坐标轨迹与采样点，改为加载资料库内置赛道图，从图中自动提取一圈有序轮廓（白色内场边界 + 红色 START 箭头定位起点与行进方向），仅按圈进度叠加车辆实时位置与起点标记；18 条内置赛道均可提取，未收录赛道显示占位提示。
- 对比页：修复「圈次摘要」圈速错误——圈速改按圈起止时间（`endMs - startMs`）计算，避免圈末帧已跨入下一圈时 `currentLapMs` 只有几毫秒；新增「赛道位置与读数」板卡，A/B 各显示赛道底图实时位置，并同步显示游标时刻的时速、转速、档位、油门、刹车。
- 交互修复：实时页 UI 状态推送由每帧（100 Hz）改为 25 Hz（40 ms）节流，并移除赛道位置采样的逐帧累计与列表拷贝；解决游戏运行中整页重建与重型绘制占满 UI 线程导致的页面无法滚动、无法切换。
- 数据：删除 `TelemetryState.trackMap` 与 `maxTrackMapPoints`；新增 `track_map_geometry.dart`（赛道图解码、内场轮廓提取、多内场拼接、箭头方向识别与缓存）。
- 测试：更新仪表盘赛道图断言（底图 + 圈进度），144 项全部通过；`flutter analyze` 0 error / 0 warning（仅存量 info）。

### v3.9 ｜ 2026-12-08 ｜ 修正纵向 G 方向与轮胎剩余寿命文案
- 纵向 G：ACC/AC 共享内存的 `accG[2]` 以制动为正，解码时统一取反，使「纵向 G」与 G 值圆盘、悬浮窗 G 点都以 **加速为正、制动为负**；悬浮窗 G 点方向同步修正，避免文字与圆点相反。
- 轮胎磨损：卡片数值原本已按 `1 - wear` 显示剩余比例，但标签写作「磨损」，容易误读为已磨损量；现改为「剩余」，与悬浮窗、进度条语义一致。
- 测试：解码单测更新纵向 G 期望值，仪表盘新增「剩余」标签断言，144 项全部通过；`flutter analyze` 0 error / 0 warning（仅存量 info）。

### v3.8 ｜ 2026-12-08 ｜ 全屏可移动的独立悬浮窗（每种数据一个窗口）
- 架构：悬浮信息不再绘制在主窗口内，而是由主程序为每张选中卡片启动一个独立进程窗口（`--telemetry-overlay=<cardId> --parent-pid=<pid> --slot=<n>`）；每个窗口独立读取共享内存并做 30Hz 节流刷新，因此可以脱离主窗口拖到屏幕任意位置，不再受窗口边界限制。
- 交互：主软件正常最小化到任务栏，悬浮窗保持置顶继续显示；悬浮窗 `skipTaskbar` 不额外占用任务栏；关闭悬浮窗会自动取消对应图钉，主进程退出时子进程通过 `OpenProcess` + `WaitForSingleObject` 自动结束，启动时按持久化图钉恢复。
- 视觉：单卡窗口沿用软件深色面板、强调色、等宽数字与信息层级；标题区可拖动整个窗口；数值、进度条、方向盘位置与 G 点使用 160–280ms 补间动画，入场有轻微位移/缩放，系统开启「减少动态效果」时动画立即完成。
- 数据：新增 `telemetry_overlay_args.dart`（参数解析/窗口尺寸/右下角多窗口排布）、`parent_process_watch.dart`、`telemetry_overlay_manager.dart`、`telemetry_overlay_app.dart`、`telemetry_overlay_card.dart`；`AppSettings.telemetryFloatCards` 继续作为图钉来源。
- 清理：移除 v3.7 的迷你窗口模式与页面内悬浮面板，`ResponsiveScaffold` 恢复为普通导航外壳，最小化行为回归系统任务栏。
- 测试：新增悬浮窗参数、窗口尺寸/排布、全部卡片在设定尺寸内不溢出、动画后数值读取用例，144 项全部通过；`flutter analyze` 0 error / 0 warning（仅存量 info）。

### v3.7 ｜ 2026-12-08 ｜ 最小化后悬浮遥测仍保持置顶
- 迷你悬浮窗口：当悬浮面板可见且已开启「窗口置顶」时，点击最小化不再隐藏整个软件，而是恢复窗口并缩为 **280×430** 的迷你窗口，定位到屏幕右下角并保持置顶，遥测继续显示在桌面/游戏之上。
- 迷你模式通过全局 `miniWindowModeProvider` 让 `ResponsiveScaffold` 隐藏顶部命令栏、底部导航与页面留白，只渲染悬浮面板；面板标题栏新增「还原窗口」，关闭面板同样会先恢复主窗口。
- 窗口状态：进入迷你前记录原尺寸、位置与最大化状态；还原时恢复最小尺寸 1040×700、原 `Rect` 或重新最大化，并取消置顶；页面销毁或离开遥测页时自动恢复，避免窗口停留在小尺寸。
- 迷你窗口内按住面板标题可拖动整个窗口（`windowManager.startDragging`）；再次最小化迷你窗口会立即恢复，保持遥测可见。
- 测试：新增迷你模式隐藏导航外壳用例，126 项全部通过；`flutter analyze` 0 error / 0 warning（仅存量 info）。

### v3.6 ｜ 2026-12-08 ｜ 悬浮遥测、同文件圈次对比、历史筛选多选与其他玩家开关
- 悬浮遥测：卡片标题右侧新增图钉，点击把卡片加入/移出悬浮面板；实时页右下角按钮可显示/隐藏；面板固定宽度 250、可拖动、常显车速与挡位，按所选卡片显示场次/圈速/转速/踏板/方向/G 值/胎压/胎温/磨损/油量等紧凑读数；Windows 下支持「窗口置顶」便于游戏时查看。悬浮卡片选择持久化在 `app_settings`（`telemetry_float_cards`）。
- 对比增强：历史页数据 B 现在可再次选择数据 A（同一录制），对比页默认自动选另一圈，并在两侧选中同一圈时提示曲线重合；单条录制也可直接进入对比。数据 B 仍会列出同游戏/同赛道/同车型的其他录制。
- 历史筛选与多选：新增游戏、赛道、车型、场次四个筛选条件（忽略大小写与首尾空格）与「清除筛选」；工具栏新增多选模式，支持全选非示例录制、批量删除与确认弹窗，示例数据在多选时锁定，避免误删后反复重建。
- 其他玩家遥测：设置页新增「保存其他玩家的遥测」开关（默认关闭）。图形页状态 1（回放/观战）仅在开启时参与自动录制；关闭时只保存图形页状态 2（实时）的本机驾驶数据。`TelemetryFrame` 新增 `replay` 并写入 JSONL。
- 新增 `telemetry_float_overlay.dart`、`telemetry_record_filter.dart`；`AppSettings` 新增 `saveOtherPlayersTelemetry` 与 `telemetryFloatCards`。
- 测试：新增录像筛选、设置模型、回放状态、卡片图钉与悬浮面板用例，125 项全部通过；`flutter analyze` 0 error / 0 warning（仅存量 info）。

### v3.5 ｜ 2026-12-08 ｜ 折线图修复、AC/ACC 识别与空录制拦截
- 折线图空白修复：回放页按时间窗口渲染时，painter 之前以窗口首帧为时间基准，而 `rangeStartMs` / `rangeEndMs` 是相对整段录制首帧，导致窗口内所有点被 clamp 到左边缘；`TelemetryChart` 新增 `originMs` 参数并在回放页传整段录制首帧 epoch，曲线与游标恢复对齐。
- AC / ACC 识别：静态页不再用偏移 0 的 int32 猜测布局，改为读取 `acVersion` / `smVersion` 宽字符串（ACC `1.8.x` / `1.9.x`，AC `1.7.x` / `1.16.x`）判定；车型 / 赛道 / maxRpm 统一使用 68 / 134 / 410，`maxRpm` 仅接受 500..30000。
- 物理偏移修正：AC 与 ACC 头部结构一致，刹车温度、离合、胎内/中/外温统一按 348 / 364 / 368 / 384 / 400 读取，移除此前 ACC 分支误用的 212/216/232/248/412（会读到车身姿态与速度向量，产生 0.002、1040 等垃圾值）。
- 图形页状态：新增 `GraphicsPacket.status`（偏移 4），`TelemetryFrame.live` 仅在 `status == 2`（实时）时为真，回放 / 暂停 / 关闭不再被视为比赛中。
- 场次枚举：ACC 修正为 1 练习、2 排位、3 正赛、4 热圈、5 计时赛、6 漂移、7 直线加速，其余未知；移除旧映射把 4 当「暖胎圈」、8 当「热圈」的错误。
- 储存逻辑收紧：自动录制需游戏已识别、`live`、赛道/车型已知、场次类型有效，且连续 10 帧满足才启动（期间帧先缓冲，启动后按序补写且不重复首帧）；录制器新增 `isMeaningful`（≥3 帧且最高车速 ≥5 km/h），不满足时 `stop()` 直接关闭并删除临时文件、不生成正式录制，历史列表同时自动删除 `frameCount <= 1` 的遗留空文件。
- 静态页实时重读：数据源每次轮询重新解码静态页，进赛道、切换车型或重置后即时更新，未知布局时保留旧值避免误清空。
- 测试：新增空录制删除、ACC 物理偏移、静态页版本识别、`live` 状态与 ACC 场次映射用例，116 项全部通过；`flutter analyze` 0 error / 0 warning（仅存量 info）。

### v3.4 ｜ 2026-12-08 ｜ 遥测拆分为实时/历史，新增同条件数据对比
- 页面拆分：`/telemetry` 只保留实时遥测（折线图、仪表盘、录制）；新增 `/telemetry/history` 历史数据页，承载录制列表、回放、删除与对比入口；两页顶部提供「实时遥测 / 历史数据」分段切换。
- 对比入口：历史页「对比」弹窗先选数据 A，再仅列出与 A **同游戏、同赛道、同车型** 的录制作为数据 B（条件按去空格、忽略大小写比较）；条件缺失或无匹配时给出明确提示。
- 对比页：新增 `/telemetry/compare/:first/:second`，两侧可分别选择圈次（默认取最长圈），按各自圈起点对齐；摘要显示圈速、均速、最高速与 B-A 圈速差；支持速度 / 油门 / 刹车指标切换、双曲线叠加、拖动游标读取同一时刻双方读数与差值；支持一键交换 A/B。
- 新增 `telemetry_section_tabs.dart`（分段切换）、`telemetry_history_page.dart`、`telemetry_compare_page.dart`、`telemetry_compare_chart.dart`。
- 验证：`flutter analyze` 0 error / 0 warning（仅存量 info）；115 项测试全部通过；Windows Release 构建成功。

### v3.3 ｜ 2026-12-08 ｜ 遥测页总览、赛道地图与卡片自由布局
- 折线图：移除车速曲线，仅保留油门（琥珀）与刹车（红色）；车速仍在顶部大号读数，并在其右侧新增「本圈均速」「本圈最高」（截至当前时间点）。
- 回放交互：时间条移到页面最上方并降低高度，播放/暂停、倍速与拖动合并为一条面板；按 `lapNumber` 变化在时间条上绘制每圈开始竖线与圈号。
- 抖动修复：折线图新增显式 `rangeStartMs` / `rangeEndMs`，横轴按固定时间窗口映射，15 秒窗口跟随播放位置时中央游标不再左右抖动；刻度改为显示录制内绝对时间。
- 总览模式：折线图新增「总览」按钮，可切换为当前圈完整曲线，再切回近 15 秒；回放仪表盘改用当前播放帧而非录制末帧。
- 赛道地图：先绘制整局（回放为整段录制）车辆世界坐标形成的赛道轮廓，再在其上叠加当前位置；实时页新增整局累计位置采样（按 2.5 m 间距、超限抽稀），跨赛道自动清空。
- 卡片自由组合：仪表盘卡片支持长按直接拖动排序，实时页与回放页共用并即时持久化；原「轮胎」拆为胎压、胎温、磨损与刹车温度三张卡片，另新增圈速、转速、踏板、方向盘、G 值卡片。
- 新增 `telemetry_lap.dart`（圈次索引与速度统计）与 `telemetry_timeline.dart`（紧凑时间条）。
- 验证：`flutter analyze` 0 error / 0 warning（仅存量 info）；115 项测试全部通过。

### v3.2 ｜ 2026-12-05 ｜ 每局录制、挡位修正、回放 15 秒窗口与卡片自定义布局
- 自动保存改为**每局一个文件，且本局结束才保存**：移除 5 分钟分段轮转；录制期间只写 `.jsonl.pending` 临时文件，游戏 / 赛道 / 车型 / 场次类型变化或断开游戏时写 `end` 并重命名为正式文件；`header` 增加 `sessionType`，场次信息列表同步展示；自动保存文案改为「本局录制中 · 结束后保存」。
- 挡位修正：共享内存原始 `physics.gear`（0=R、1=N、2 起为前进挡）在解码阶段转换为应用内 `-1=R、0=N、1…`，修复倒挡显示 N、空挡显示 1 的错位。
- 折线图：移除离合曲线与图例，只保留车速 / 油门 / 刹车；回放页改为跟随播放位置的近 **15 秒**放大窗口，下方时间轴仍控制整段录制，并显示窗口起止时间。
- 遥测卡片布局：新增 `TelemetryLayout` 与共用布局编辑器；实时页和回放页都提供「布局」入口，支持拖动排序、逐卡显示/隐藏、自动/单列/双列切换与恢复默认，配置持久化在 `app_settings`（新增 3 个键，无需数据库迁移）。
- 演示回放重制：内置示例升级为 2 圈 × 60 秒（`sampleVersion=2`），含连续圈速、最佳圈、弯道刹车/开油与复合赛道轨迹；版本升级时自动清理旧示例并重建，旧安装也能看到新演示。
- 测试：新增挡位转换、回放窗口与布局显隐/排序用例；全量测试通过；analyze 0 error / 0 warning；Windows Release 与下载站同步更新。

### v3.1 ｜ 2026-12-05 ｜ 移除 F1 模块、首页对齐与轮胎温度映射
- F1 整体移除：删除 `features/f1/*`、`core/db/daos/f1_dao.dart`、`core/i18n/f1_zh.dart`、OpenF1 客户端/限流/API 缓存/dio 依赖；移除 `/f1` 全部路由、顶部导航项、F1 Provider、F1 缓存表与资料库车手/车队表及页面；`schemaVersion` 升至 4，升级时 `DROP` 旧表。文案、配置、README/指南同步清理，F1 仅保留在历史变更记录中。
- 首页对齐：赛道里程与车型里程改为 `IntrinsicHeight + stretch` 等高卡片；两张卡使用相同的 eyebrow/标题/副标题/刷新按钮结构；快捷入口按可用宽度计算列宽（5/3/2/1），左右边缘与内容区对齐。
- 轮胎温度：胎面改为整行三等分色带，温度值按“内 / 中 / 外”与对应色带逐列对齐；左侧车轮按内→外显示，右侧车轮按外→内显示，与车身方位一致。
- 测试：移除 F1/RateLimiter 单测，剩余 105 项通过；analyze 0 error / 0 warning。

### v3.0 ｜ 2026-12-05 ｜ RACE CONTROL 前端从零重构（应用 + 网站）
- 概念：RACE CONTROL / 赛道控制台。去掉格子旗、斜向速度线、切角计时牌与满屏大写微标签，改为石墨夜底 + 单一暖光 + 极细网格；签名元素收敛为三段式计时线。
- Token：深色 `#08090B` 背景、`#13161B` 面板、`#1A1E25` 瓦片、`#262B34` 描边、`#F5F6F8` 文本、`#A9B0BB` 次要、`#7E8692` 三级、`#FFB020` 琥珀、`#FF453A` 实时红、`#6AA9FF` 蓝、`#32D74B` 绿；浅色 `#F2F2F6 / #FFFFFF / #17181C / #5C626C / #A86400`。
- 字体：Bahnschrift 数字/标题 + Segoe UI 界面/正文；显示 54/42/32，标题 18–28，正文 13–15，最小 10。
- 卡片三级：新增 `core/widgets/app_kit.dart`（`AppBoard` / `AppPanel` / `AppTile` / `SectionHeader` / `MetricReadout` / `LiveDot`），圆角 20/16/12；统一 1px 描边，去掉依赖阴影的层级。
- 布局：顶部改为 68px 命令栏 + 分段式文字导航；首页改为 Hero Board + 概览读数 + 双栏里程 + 快捷入口网格；遥测页改为实时 Board 主视觉 + 宽屏双栏仪表 + 录制/历史；回放页同步。
- 动效：入场 300ms 淡入上移、数字累加、连接点呼吸；`disableAnimations` / `prefers-reduced-motion` 下全部静态化。
- 范围：`app_theme.dart`、`racing_background.dart`、`racing_top_bar.dart`、`brand_logo.dart`、`status_chip.dart`、`reveal.dart`、`responsive_scaffold.dart`、`home_page.dart`、`telemetry_page.dart`、`telemetry_replay_page.dart`、`telemetry_dashboard.dart`、`telemetry_chart.dart`、`telemetry_gauges.dart`；`website/index.html` 全站重做。
- 验证：analyze 0 error / 0 warning；110 项测试通过；Windows Release 构建与下载站更新。

### v2.29 ｜ 2026-12-05 ｜ PIT WALL 视觉重做（应用 + 网站）
- 概念：PIT WALL / 维修区计时墙；哑光沥青、计时琥珀、赛用红、白色数字；签名元素为三段 sector strip 与切角计时牌，替换原先“近黑 + 荧光绿”的通用观感。
- Token：深色 `#0A0C0E / #11151A / #171C22 / #252B33`、文本 `#F3F5F7`、muted `#A7B0BA`、amber `#F5B335`、signal `#FF4B3E`、info `#8AB4F8`；浅色 `#F4F1EA / #FFFFFF / #121417 / #5C6670 / #A85F00 / #C7261B`。
- 字体：展示/数据 `Bahnschrift`（tabular figures），正文 `Segoe UI`；卡片圆角 6、chip 3、1px 边框；浅/深色主题同步。
- 语义修正：amber = 计时/主操作/焦点；signal = 实时/录制/告警；图表曲线改为车速白、油门琥珀、刹车红、离合蓝。
- 范围：`app_theme.dart`、顶部栏、品牌/背景/状态 chip/窗口控件、首页 hero 与快捷卡、遥测图表/仪表/轮胎卡、遥测页与回放页、F1 状态组件；`website/index.html` 全站重做。
- 可访问性：正文对比 17.93:1、muted 8.92:1、amber 10.62:1、signal 5.90:1；焦点环、减少动效、移动端 360px 适配。
- 验证：analyze 0 error / 0 warning；110 项测试通过；Windows Release 构建与下载站更新。

### v2.28 ｜ 2026-12-04 ｜ 车速/挡位/方向盘移入折线图面板
- `TelemetryChart` 新增可选 `activeFrame`，在图表上方显示紧凑的车速（km/h）、挡位与方向盘指示；实时页取 `state.latest`，回放页取 `engine.currentFrame`。
- 实时页与回放页无需额外的驾驶面板即可查看关键驾驶数据；新增图表头部 widget 测试。
- 全量测试通过；安装包与下载站同步更新。

### v2.27 ｜ 2026-12-04 ｜ 删除顶部驾驶输入面板
- 移除遥测页与回放页顶部的“油门 / 刹车 / 离合”驾驶输入卡片（`DrivingInputCard` / `DrivingInputPanel`），页面直接以四线折线图开始。
- 同步更新遥测面板测试（删除驾驶输入用例，窄屏用例只验证仪表盘不溢出）与文档描述。
- 全量测试通过；安装包与下载站同步更新。

### v2.26 ｜ 2026-12-04 ｜ 实时赛道轨迹、顶部驾驶面板、轮胎台面与下载站
- 实时位置：`TelemetryFrame` 新增 `carX` / `carZ`，从图形页 252 / 260（`carCoordinates[0]` / `[2]`）读取；图形页映射扩大到 512 字节。
- 赛道位置：新增 `TrackPositionMap`，按车辆实时世界坐标自动缩放绘制行驶轨迹、起点与当前位置，圈进度仍来自 `normalizedCarPosition`；无坐标时显示等待/采集提示，不再用固定椭圆冒充赛道。
- 顶部面板：新增 `DrivingInputPanel` / `DrivingInputCard`，把油门 / 刹车 / 离合置顶，并整合车速、挡位、方向盘、RPM 与 G 值；实时与回放页均按“驾驶面板 → 折线图 → 详情”排序。
- 轮胎可视化：新增 `TyreTread` 台面示意，内 / 中 / 外三条温度带 + 随磨损变浅的胎纹沟槽；卡片保留胎压、温度、磨损百分比与刹车温。
- 网站：新增 `website/` 静态下载落地页（含 `index.html`、logo 与 Windows 安装包），部署地址 <https://37no0dladir0fnx5uwk.traesite.cn>。
- 测试：`telemetry_dashboard_test.dart` 覆盖顶部面板、轮胎台面/磨损、实时轨迹与 360 宽度不溢出；全量 110 项测试通过。

### v2.25 ｜ 2026-12-04 ｜ 遥测 100Hz、踏板三线、完整轮胎数据、赛道位置与自动保存
- 帧模型：`TelemetryFrame` 新增 `clutch`、`tyreInnerTemps` / `tyreMiddleTemps` / `tyreOuterTemps`、`tyreWear`（0=新胎，1=完全磨损）与 `trackPosition`（0..1，可 null），保留 `tyreTemps`（胎芯）。
- 数据源：轮询间隔改为 **10 ms（100 Hz）**，帧时间戳精确到 **1 ms**；删除 `DemoTelemetrySource`、`demoMode` 设置与演示相关 UI。
- 折线图：新增离合曲线（黄）；图例为车速（红）/ 油门（绿）/ 刹车（蓝）/ 离合（黄）；底部时间轴左/中/右显示 3 位小数相对时间，回放游标旁显示 `12.340s` 时间标签。
- 仪表：踏板改为油门 / 刹车 / 离合三柱；轮胎卡片显示胎压、胎内 / 中 / 外温三列、磨损剩余百分比与刹车温度；ACC 不提供磨损时显示「—（ACC 不提供）」；新增 `TrackPositionGauge` 示意闭环与圈进度百分比。
- 遥测页：移除演示状态与入口；默认自动保存（卡片显示红点与本段已保存时长，每 5 分钟分段，断开游戏后停止），关闭后保留手动开始/停止录制；历史列表为示例录制显示「示例」徽标。
- 回放：时间显示改为 `mm:ss.SSS`（超过 1 小时 `h:mm:ss.SSS`），Slider seek 使用微秒精度。
- 设置 / 教程：设置页移除演示模式开关，新增「自动保存遥测」；教程重写为原生遥测教程（无需插件、100Hz、踏板三线、轮胎细节、赛道位置示意、自动保存与示例数据、常见问题）。
- 文档与测试：README / 本文档升至 v2.25；`telemetry_dashboard_test.dart` 覆盖踏板三柱、胎内中外温、磨损、赛道位置与 ACC 磨损说明。

### v2.24 ｜ 2026-12-04 ｜ 原生 ACC/AC 遥测 + 遥测页 + 录制回放，移除 SimHub
- 移除 SimHub 依赖：删除 WebSocket 客户端、协议 v1/v2、录制器、Mock、连接守卫、`SimHubDataStoreReader`、`simhub-bridge/` C# 插件与相关测试；`pubspec.yaml` 移除 `web_socket_channel`、新增 `ffi`；`package-windows.ps1` 不再复制插件。
- 新增 `features/telemetry`：`TelemetrySource` 接口、`AccTelemetrySource`（Win32 共享内存 + 50ms 轮询 + 状态机）、`DemoTelemetrySource`、纯字节解码器、`TelemetryRecordStore` / `TelemetryRecorder`。
- 共享内存：`Local\acpmf_physics` / `acpmf_graphics` / `acpmf_static`；`brakeTemp` 偏移 348/352/356/360；静态页按偏移 0 区分 ACC（carModel 72 / track 138 / maxRpm 414）与 AC（68 / 134 / 410）布局；仅在 packetId 变化时产出帧。
- 遥测页：车速、挡位、转速、油门/刹车、方向盘、G 值、四轮胎压/胎温/刹车温、油量、圈数/名次/圈速、30 秒实时曲线；支持开始/停止录制与历史列表。
- 录制与回放：JSONL（header / frame / end），目录 `getApplicationSupportDirectory()/telemetry/records`，文件名 `telemetry-yyyyMMdd-HHmmss.jsonl`；`TelemetryReplayEngine` 支持播放/暂停、拖动、0.5x/1x/2x。
- 页面与路由：导航新增「遥测」，新增 `/telemetry` 与 `/telemetry/replay/:name`；设置页改为遥测状态 + 演示模式；教程页重写为原生遥测教程。
- 兼容：旧数据库 `source='simhub'` / `'simhub_datastore'` 数据保留，UI 文案统一为「历史录制」；演示模式语义改为模拟遥测预览。
- 文档：README 与本文档同步更新（功能、目录、协议偏移、录制格式、路由、验证命令）；`spec.md` 为实现依据。
- 验证命令：`flutter analyze` / `flutter test` / `flutter build windows --release` / `powershell -ExecutionPolicy Bypass -File scripts\package-windows.ps1 -SkipBuild`。

### v2.23 ｜ 2026-12-01 ｜ 51GT3 主流赛道图鉴（高清赛道图 + 规格）
- 新增 `TrackProfile` 实体与 `data/track_profiles.dart`：从 51GT3 赛道数据库整理 18 条主流赛道（蒙扎、斯帕、银石、勒芒、伊莫拉、穆杰罗、巴塞罗那、保罗-里卡德、红牛环、赞德沃特、亨格罗宁、纽博格林 GP、铃鹿、富士、雪邦、上海、巴林、亚斯码头），含英文名、中文名、国家、FIA 等级、长度、落差、弯道数、位置、简介与来源页。
- 赛道图：从 51GT3 图床下载 18 张白底高清赛道图到 `app/assets/track_maps/`（WebP/PNG），`pubspec.yaml` 新增该 assets 目录，随程序离线分发；不再依赖网络。
- 水印去除：原图带 51GT3 半透明水印，统一将亮度 ≥238 的近白像素归一为纯白，保留黑色赛道线、弯道编号、PIT/START 标注与红色箭头；18 张图逐张复检残留为 0，资源体积约 1.5 MB。
- 资料库列表改为赛道图鉴：每条显示赛道图缩略图、英文名、国家 / 长度 / 弯道 / 落差，并标注是否已有逐弯攻略；搜索覆盖中英文名、国家、位置与别名。
- 赛道详情页新增图鉴头图：16:9 高清赛道图 + 规格 chips + 简介 + 位置 + 来源标注；有攻略时继续展示刹车点、走线与调教建议，无攻略时提示「赛道图与规格已收录」。
- 匹配：`findTrackProfile` 复用赛道名归一化规则，中文名允许 2 字以上包含匹配（「蒙扎」→「蒙扎赛道」），英文短名仍只做精确匹配；新增 `test/unit/track_profiles_test.dart`（18 条数据、地图文件存在、别名与攻略互通）。
- 验证：`flutter test` 82/82 通过；`flutter analyze` 无 error/warning（仅存量 info）；`flutter build windows --release` 成功；Release 截图与 widget 渲染确认列表与详情布局正常。

### v2.22 ｜ 2026-12-01 ｜ 内置品牌 logo 资源 + LMU 车型品牌库
- 品牌 logo 改为内置资源：从 Iconify（simple-icons）联网获取 14 个品牌的白色透明底 PNG（256×256），存放在 `app/assets/brand_logos/` 并加入 `pubspec.yaml` assets，随程序分发、离线直接调用。
- 新增 `car_brand_catalog.dart`：`CarBrand`（名称/缩写/品牌色/logo 资源）+ 全部 LMU 车型 → 品牌映射（LMGT3 / LMP2 / Hypercar），`brandOfCar` 先查 LMU 车型表再按关键词匹配，补充 `v-series / c8.r / z06 / m hybrid / ad25 / d09 / g61 / 720s / 499p / 296 / 9x8 / gr010 / a424 / sc63 / valkyrie` 等关键词。
- 白边修复：品牌徽标由「白色圆底 + contain」改为「品牌色渐变圆角徽章 + 白色 logo」，不再出现白色描边/白边；无内置 logo 的品牌回退缩写。
- 无图标品牌：Lexus / Ginetta / Oreca / Duqueine / ADESS / Lynk & Co / Geely / Li Auto / Yangwang / Lotus / Alpine / Isotta（图标库未收录），显示品牌色缩写。
- 验证：实机截图确认 Ford / Aston Martin / BMW / Lamborghini / Ferrari 等显示白色官方图形且无白边；`flutter analyze` 0 error；Release 重新构建。

### v2.21 ｜ 2026-12-01 ｜ 车辆图片尺寸修正、领奖台来源标签、LMU 占位缩览图
- 尺寸：领奖台缩略图改为等比完整显示（固定高度 92/78、`BoxFit.contain`、圆角描边卡片），不再用 `cover` 裁切；品牌 logo 白色圆底内边距由 16% 缩小到 9%，logo 显示更大更清晰。
- 游戏来源：领奖台前三名在车名下新增 AC / ACC / LMU 来源标签（与排行榜一致），跨游戏合并车型显示多个标签。
- LMU / ACC：实测两作车辆资源打包在 `.mas`（压缩/加密）与 `.pak` 内，安装目录无独立车辆图片（LMU 全目录仅 2 张非车辆图片），无法直接读取 logo/缩览图；改为同尺寸「品牌色卡片 + 品牌 logo」占位缩略图，LMU 车型按名称识别品牌（Porsche / Ferrari / BMW / Cadillac / Ginetta / Oreca / Duqueine / ADESS 等）。
- 验证：实机截图确认领奖台缩略图完整显示、名称下方显示 AC 来源标签、列表 logo 更清晰；`flutter analyze` 0 error；Release 重新构建。

### v2.20 ｜ 2026-12-01 ｜ 车辆品牌 logo / 前三名缩览图改为读取游戏文件
- 新增 `car_media_reader.dart`：AC 从 `content\cars\<carId>\ui\badge.png`（回退 `logo.png`）读取品牌 logo，从 `skins\<数字皮肤>\preview.jpg` 读取车辆缩览图；未配置 AC 根目录、车辆 ID 为空或文件缺失时返回 null。
- 数据链路：`CarUsage` / `CarMileage` 增加 `carId`（按游戏记录），`aggregateCarMileage` 合并车型时保留各游戏车型 ID；新增 `carMediaProvider`（family key `游戏|车型ID`），按设置中的游戏根目录解析本地图片路径。
- UI：`_BrandLogo` 支持 `imagePath`，优先显示文件 logo（白色圆底 + contain），失败回退品牌色缩写；领奖台 `_PodiumPlace` 优先显示车辆缩览图（1 号位更高），缺失回退品牌 logo。
- 限制：ACC（`.pak`）与 LMU（`.mas`）车辆资源为打包格式，暂不解析，使用绘制徽标兜底。
- 验证：实机截图确认领奖台显示 Cadillac F1 与 CT5-V 实车缩览图，列表行显示 F1 / Porsche / BMW 等文件 logo；`flutter test` 78/78 通过，`flutter analyze` 0 error。

### v2.19 ｜ 2026-12-01 ｜ 车型品牌徽标 + 前三名领奖台
- 车型里程卡片新增品牌识别：`_brandOfCar` 按车型名关键词匹配 Cadillac / McLaren / Ferrari / Porsche / BMW / Mercedes-AMG / Audi / Aston Martin / Corvette / Lamborghini / Lexus / Ginetta / Oreca / Adess / Duqueine / Lynk & Co / Xiaomi / Geely / Li Auto / Yangwang / Lotus / Ford / F1 等，未识别归为灰色 `CAR`。
- 品牌徽标 `_BrandLogo`：品牌色渐变圆形 + 三字母缩写，前三名加金/银/铜描边，`Tooltip` 显示品牌名（离线绘制，无外部图片依赖）。
- 前三名改为领奖台 `_CarPodium`：2 - 1 - 3 布局，1 号位更高、底座按名次渐变着色并显示名次；第 4 名起回到列表，仍支持展开/收起。
- 验证：`flutter test` 78/78 通过；`flutter analyze` 0 error；Windows Release 重新构建并实机截图确认领奖台与徽标显示。

### v2.18 ｜ 2026-12-01 ｜ 首页车型里程（跨游戏合并 + 少里程折叠）
- 首页不再展示最快圈：`_GarageSummaryCard` 第三项由「最快圈」改为「车型」数量；游戏里程卡副标题移除「最快 xx」。
- 新增首页「车型里程」卡片（`_CarMileageCard`）：按车型汇总里程并从高到低排列，默认展示前 5 个，其余通过「展开剩余 N 个车型 / 收起车型」折叠。
- 跨游戏合并：`CarUsage` 增加 `distanceKm`，`_buildMileageReport` 同步累计；新增 `CarMileage` 与 `aggregateCarMileage`（车型名归一化后相同，或短名被长名包含且长度 ≥ 8 视为同一车型），合并后行内标注 AC / ACC / LMU 来源标签。
- 新增 `garageCarMileageProvider`（基于 `garageMileageProvider` 的报告聚合），设置页已有的 `CarUsage` 构造不受影响（`distanceKm` 默认 0）。
- 实测：AC `Cadillac Ct5v Blackwing C` 与 `Cadillac Ct5v Blackwing C 50kph` 合并为 98 场，`Cadillac Formula1 Mac 26` 与 `cadillac_formula1_mac_26` 合并为 23 场。
- 验证：`flutter test` 78/78 通过；`flutter analyze` 0 error；Windows Release 重新构建。

### v2.17 ｜ 2026-12-01 ｜ AC 里程改用 Content Manager 统计（schema v3）
- 根因：AC 的本地里程此前依赖 `out/race_out.json`（只保留最后一场）与 SimHub `DataStore.db`（会清理），本机实测只统计到约 1.8 千公里；而 Content Manager 的 `%LOCALAPPDATA%\AcTools Content Manager\Progress\Profile (Sessions).data` 保留全部历史（JSON Lines，每条含 `TrackId/CarId/StartedAt/Time/Distance/MaxSpeed`，`Distance` 单位为米）。
- 新增 `content_manager_reader.dart`：逐行解析 CM 统计，过滤缺失字段/未来时间/非正里程，按 `sha256(ac_cm|car|track|startedAt|distance)` 去重；CM 不记圈数，按赛道长度反推近似圈数用于展示。
- 数据模型（DB v3）：`game_sessions.distance_m`（REAL，可空），`onUpgrade` 从 v2 `addColumn`；实体/草稿/备份与 `buildMileageReports` 全部接入，里程优先取真实 `distance_m`，缺失才按 `圈数 × 赛道长度` 估算。
- 去重策略：CM 可用时删除 AC 的 `simhub_datastore` 行并跳过 AC 的 SimHub 历史导入（同一批场次）；`ac_cm` 记录**不参与通用同场次匹配**（同一赛道 10 分钟内重开的练习各自独立计入），只在 15 分钟内命中同赛道且无真实里程的非 CM 行时补写 `distance_m`；`saveDraft` 不再用空值覆盖已有 `distance_m`。
- 修复：`importVerified` 曾把 61 条间隔 <10 分钟的 CM 练习误并为同一场次（258 场只入库 197 场），调整后完整入库。
- 实测结果：AC `ac_cm` 258 场 / **9,705.2 km**，与 CM 文件逐条合计完全一致（此前约 1,800 km）；ACC 仍受本地可得数据限制（约 3 场 / 11 圈）。
- 验证：`flutter test` 78/78 通过（新增 `content_manager_reader_test`）；`flutter analyze` 0 error（62 info）；Windows Release 重新构建并打包。

### v2.16 ｜ 2026-12-01 ｜ 修正 AC/ACC 数据准确性与同步触发
- ACC 玩家识别：优先 `currentDriver/drivers[].playerId`（AI 为 `"0"`，真人多为 Steam ID），其次按 `account.json` 玩家名；找不到玩家时不做圈数归属，避免把 AI 圈记到玩家头上。实测玩家车为 `GSM #29`（carId 9，P4）。
- ACC 最佳圈：不再回退 `snapShot.bestlap`（全场最快圈）；只使用玩家 `timing.bestLap` 或自身圈速。
- ACC 车名：`carName` → `车队 #车号` → `车型 #carModel`；赛道仍用 `menuSettings.json` 的 `globalSeasonTrackName` 兜底，并补 `trackLengthM`（该兜底此前只用于 `inspectRoot`，现在也用于入库扫描）。
- 增量刷新：`importVerified` 遇到相同 `sourceHash` 时不再直接跳过，关键字段（赛道/车名/场次类型/圈数/最快圈/名次/总时间）有变化就按原 id 覆盖；实测旧 ACC 行由「未知赛道 / GSM / 2:27.015」刷新为「spa / GSM #29 / 无有效最快圈」。
- 同步触发：`HomePage` 启动即 `watch(localImportSyncProvider)`，修复里程卡在首屏之外时 `ListView` 懒加载导致同步不执行的问题。
- AC/ACC 赛道长度表补充 miami / jeddah / lusail / yasmarina / abu dhabi / baku / marina bay / singapore / mexico / montreal / sao paulo / istanbul / sochi 等别名。
- 实测结果：AC 38 场 / 195 圈（SimHub 历史 36 场 + 文件 2 场，≈1.8 千公里）；ACC 3 场 / 11 圈（受本地可得数据限制）。
- 验证：`flutter test` 76/76 通过，`flutter analyze` 62 info / 0 error；Windows Release 重新构建并打包 `release/pushpush-1.0.0-win-x64.zip`。

### v2.15 ｜ 2026-11-18 ｜ 本地成绩自动扫描默认目录 + SimHub/本地数据统一上首页
- `LocalImportService.sync` 重写：不再只扫描用户绑定目录，改为 **默认游戏目录（AC `文档\Assetto Corsa\out`、ACC `文档\Assetto Corsa Competizione\Results`、LMU `<Steam>\...\Le Mans Ultimate\UserData\Log\Results`）+ 额外绑定目录**；绑定目录若已被默认目录覆盖则跳过，避免重复解析。实测本机：文件 82 条（AC 1 / ACC 2 / LMU 79）+ SimHub 历史 37 条（AC 36 / ACC 1）。
- 新增 `LocalGameScanner.defaultScanDirectories()`；同步前按 `sourceHash` 去重（同一文件被默认目录与绑定目录同时扫到时只保留一条）。
- 同步过程写入 `app.log`：本地扫描条数与各游戏文件数、SimHub 历史条数、入库汇总（新增/合并/已存在/失败），便于排查“数据没读到”。
- 首页里程赛道表：`GameRootReport` 增加 `simhubSessions` / `fileSessions`，每个游戏卡片显示 `SimHub x 场 · 成绩文件 y 场`，直观确认两路数据已整合。
- SimHub 实时卡片：演示模式开启时显示「演示模式」橙色徽标（演示模式下使用 Mock 数据、不自动连接 SimHub）。
- 验证：`flutter analyze` 0 error（61 info）、`flutter test` 76/76 通过。

### v2.14 ｜ 2026-11-18 ｜ 窗口条重新设计并内嵌到右上角
- 移除独立的自定义标题栏（删除 `core/widgets/app_title_bar.dart`），`app.dart` 不再用 `Column` 包裹路由内容。
- 新增 `core/widgets/window_controls.dart`：`WindowControls`（最小化 / 最大化·还原 / 关闭，32px 高圆角暗色胶囊，悬停白色高亮、关闭按钮红色、最大化状态跟随 `WindowListener` 切换图标）、`WindowDragArea`（按住拖动窗口，可选双击最大化）、`CompactWindowBar`（窄窗口极简条）。
- `racing_top_bar.dart`：窗口按钮组固定在 banner 右上角（`Positioned(right: 16)`），导航区域右侧预留 152px；品牌区与导航空白区分别用 `WindowDragArea` 包裹，品牌区支持双击最大化；移除右侧格子旗装饰（删除 `_FlagStrip` / `_FlagPainter`）。
- `responsive_scaffold.dart`：窗口宽度 < 900 时顶部显示 `CompactWindowBar`，保证窄窗口下仍可拖动、最小化与关闭。
- 验证：`flutter analyze` 0 error（61 info），`flutter test` 76/76 通过；README 同步窗口描述与目录说明。

### v2.13 ｜ 2026-11-18 ｜ 里程改读数据库 + SimHub 历史场次库、车辆维度、免登录开屏
- 里程统计：首页「里程赛道表」数据源由「逐目录扫描文件」改为 `garageMileageProvider`（先 `localImportSyncProvider` 同步入库，再按游戏聚合 `game_sessions`）；新增 `buildMileageReports`，圈数优先 `lapCount`、缺失时用 `game_laps` 条数兜底（`lapCountsBySession`）。
- 赛道长度兜底：`trackLengthM` → 内置长度表（补齐 zolder/spielberg/sugo/valencia/bahrain/interlagos/estoril/roadamerica/vir/sonoma/tsukuba 等别名）→ `均速 × 单圈时间` → `最高速 × 0.62` 估算；仍未知才计入 `unknownTracks`。
- SimHub 历史场次库：新增 `simhub_datastore_reader.dart`，从注册表定位 SimHub 安装目录，只读解析 `PluginsData\AssettoCorsa(Competizione)\DataStore.db`（LiteDB v4 数据页 + BSON 扫描），提取赛道/车型/开始时间/总圈数，跳过回放与 0 圈记录，按 `sourceHash` 去重后以 `simhub_datastore` 来源入库；本机实测补回 AC 36 场 / 161 圈 / ≈1622 km。
- 车辆数据：AC 车型 ID 美化（下划线转空格、首字母大写）；ACC 依次取 `carName` / `teamName` / `车型 #carModel` / `#raceNumber`；LMU 取 `<CarType>` / `<VehName>`。
- 车辆筛选：`SessionFilter` 增加 `carName`，DAO `listSessions` 支持按车辆过滤并新增 `distinctCars()`；数据页筛选条新增「全部车辆」下拉（`garageCarsProvider`）。
- 免登录开屏：`AuthStatus` 初始为 `signedOut`，路由 `initialLocation: '/'`，仅在「已登录访问 `/login`」时回首页；首页品牌横幅右上角新增账号区块（未登录「登录 / 注册」，已登录显示账号并可进入设置），移除原速度图标装饰。
- 编码兼容：`previewFile` 改用 `readAsBytes + decodeTextBytes`，支持 ACC 结果文件的 UTF-16LE（无 BOM）。
- 验证：`flutter test` 76/76 通过（新增 `simhub_datastore_test`）；`flutter analyze` 0 error。README 同步更新数据来源、车辆维度、里程规则、路由说明与测试清单。

### v2.12 ｜ 2026-11-18 ｜ 无边框窗口、数据交叉校验、详情页速度分段、邮箱账号与赛道攻略
- 窗口：`main.dart` 用 `window_manager` 隐藏原生标题栏（`TitleBarStyle.hidden` + `setAsFrameless`），新增 `core/widgets/app_title_bar.dart` 自定义标题栏（品牌区、`DragToMoveArea` 拖动、双击最大化、最小化/最大化/关闭），`app.dart` 用 `Column` 包裹路由内容。
- 自动连接：`simHubProvider` 启动即 `connect(attempts: 3, retryDelay: 2s)`，新增 `retryConnect()`；`SimHubConnectionGate` 监听状态，未连接时弹窗（错误原因、检查项、稍后/去设置/重试连接）。
- 交叉校验：新增 `SessionMatcher`（游戏 + 归一化赛道 + 场次类型 + ±10 分钟）；`GarageRepository.importVerified` 按 `sourceHash` 去重，同场次文件成绩覆盖 SimHub 录制并计为 merged；新增 `LocalImportService`/`localImportSyncProvider`，数据页新增同步结果条与来源徽标（SIMHUB/文件/手动）。
- 数据模型（DB v2）：`game_sessions` 增加 `track_length_m`/`max_speed_kph`/`avg_speed_kph`，`game_laps` 增加最高速/均速/分段最高速，新表 `session_participants`（车手名次、最快圈、均速、分段）与 `local_accounts`；`onUpgrade` 用 `addColumn` + `createTable` 迁移。
- 详情页：新增「分段时间与速度」`LapSectorTable`（圈/S1/S2/S3/单圈/最高速/平均速 + 理论最快圈与均值参考行）与「车手参考」`DriverComparisonCard`（选择对手车手对比最快圈/均速/最高速/分段 delta + 建议）；摘要新增理论最快圈、最高速度、平均速度、赛道长度。
- 对手数据：ACC `Results/*.json` 解析 `leaderBoardLines` 生成 `participants`（按 `carId` 从 `laps.splits` 求最佳分段）；SimHub 暂不提供对手数据，卡片内提示导入 ACC 成绩。
- 账号：新增 `features/auth/*`（本地邮箱注册/登录、PBKDF2-HMAC-SHA256 10 万次 + `Random.secure()` 盐 + `Isolate.run`）、`LoginPage`（登录/注册切换、离线游客入口）、`authProvider` 与路由守卫（未登录 → `/login`）；`core/sync/sync_service.dart` 预留 `SyncService`（当前 `NoopSyncService`）；设置页新增账号区块。
- 资料库：移除 F1 相关内容，改为四条赛道攻略（`features/library/data/track_guides.dart`）：蒙扎/勒芒/银石/斯帕的赛道数据、7 组弯道刹车点与走线、ACC/AC/LMU/iRacing 调教建议与别名匹配；详情页按 `findTrackGuide` 渲染并附该赛道我的场次。
- 插件（C#）：`SchemaVersion=2`、`BridgeVersion=0.2.0`；新增 `SpeedKmh`/`Sector`/`CurrentLapTime` 属性映射，`BridgeSession` 按分段边界采样逐圈/逐分段最高速与均速，`sessionEnd` 输出速度汇总，回放同样带速度字段。
- 验证：`flutter test` 73/73 通过（新增 `session_matcher_test`/`auth_password_test`/`track_guides_test` 与协议 v2 用例）；`flutter analyze` 0 error / 0 warning；插件已用 Roslyn 重新编译并部署到 `D:\APP\SimHub\PushpushBridge.dll`（加载后 `port.txt` 写入 8777）；`release/pushpush-1.0.0-win-x64.zip` 已重新打包（15.1 MB）。
- 安装脚本：`PluginsActivation.json` 的校验改为「JSON 可解析 + 文本包含插件类名」，避免 SimHub 9.11 上旧校验误判回滚（会写坏全新安装的启用条目）。
- 文档：新增根目录 `README.md`，说明功能、技术栈、仓库与 `app/lib` 分层、SimHub 桥接、数据库表、路由、构建打包命令、测试清单与维护约定；后续每次改动需同步更新 README。

### v2.11 ｜ 2026-11-18 ｜ SimHub 历史场次补发与自动补录
- 插件（C#）：`BridgeSession` 维护最近 20 场已结束场次（`HistorySession`：车型/赛道/场次类型/开始与结束时间/总圈数/名次/最快圈/平均圈/逐圈成绩），并持久化到 `%LOCALAPPDATA%\PushpushBridge\history.json`；`Plugin.End` 时终结进行中的场次。
- 补发协议：客户端连接后，`BridgeServer` 在 `hello` 之后通过 `ReplayProvider` 依次补发历史场次（`sessionStart → lapCompleted×N → sessionEnd`）与当前进行中场次（`sessionStart + 已有圈 + sessionUpdate`），所有回放事件带 `replay: true`。
- App：`SimHubSessionStart/Update/LapCompleted/SessionEnd` 增加 `replay` 字段；回放事件只用于补录，不刷新实时卡片；历史场次回放不受「自动录制」开关影响，靠 `sourceHash` 去重，重复连接不会产生重复记录。
- 安装脚本：`install.ps1` 在 `-EnablePlugin` 时先停止 SimHub 再复制 DLL；`PluginsActivation.json` 改为无 BOM 写入（SimHub 解析器不接受 UTF-8 BOM）。
- 验证：新增 `simhub_replay_test.dart`（回放事件解析 + 历史场次聚合为草稿），`flutter test` 54/54 通过，`flutter analyze` 无 error/warning；插件已重新编译并部署到 `D:\APP\SimHub\PushpushBridge.dll`，`/health` 正常；App 已重新打包 `release/pushpush-1.0.0-win-x64.zip`。
- 已知限制：插件更新前已经结束的场次无法从 SimHub 反查（SimHub 不提供逐圈历史）；更新后进行中的场次只能补录插件启动后观察到的圈速。

### v2.10 ｜ 2026-11-18 ｜ 首页里程赛道表 + 扫描数据实时展示
- 数据层：`LocalGameScanner.inspectRoot` 新增按赛道累计 `trackSessions/trackLaps/trackDistance/trackBest`，生成 `GameRootReport.trackStats`（`TrackUsage`：场次、圈数、里程、最快圈；按里程降序、圈数次序）。
- 实时数据：`garage_providers.dart` 新增 `gameRootReportsProvider`（watch `settingsProvider` → 依次 `inspectRoot`）；绑定/解绑根目录自动重算，设置页读取完成、删除绑定后 `invalidate`，首页无需重启即可看到最新数据。
- 首页 UI：`home_page.dart` 新增「里程赛道表」卡片（`_TrackMileageCard`）：总里程数字滚动 + 各游戏里程占比环形图（`CustomPainter` + `TweenAnimationBuilder`）+ 游戏/赛道动画条形 + 场次/圈数/最快圈；含加载、空状态（引导前往设置）、错误重试；首页刷新按钮与下拉刷新同时刷新该数据。
- 验证：`flutter test` 52/52（新增 trackStats 断言）、`flutter analyze` 无 error/warning；已重新打包 `release/pushpush-1.0.0-win-x64.zip`。

### v2.9 ｜ 2026-11-18 ｜ 多游戏根目录 + AC/ACC/LMU 真实成绩解析
- 绑定模型：`AppSettings.gameRootPath` → `List<GameRootBinding> gameRoots`；持久化键 `game_root_paths`（JSON 数组），自动迁移旧键 `game_root_path`；设置页可添加/删除多个根目录，状态 chip 显示「已绑定 N 个根目录」。
- 目录解析：文档目录改由注册表 `User Shell Folders\Personal` 获取（兼容本机 `D:\文档`），Steam 库读取 `HKCU\Software\Valve\Steam\SteamPath`；AC 读 `<文档>\Assetto Corsa\out`、ACC 读 `<文档>\...\Results`、LMU 读 `<根目录>\UserData\Log\Results`。
- 玩家名：AC `cfg\race.ini` 的 `DRIVER_NAME`、ACC `Config\account.json`、LMU `UserData\Player\Settings.JSON` 的 `DRIVER.Player Name`。
- 解析器按真实格式重写：AC `players[]/sessions[].laps[]`（毫秒、`cuts` 无效）；ACC UTF-16LE + `snapShot.leaderBoardLines`/`laps[].carId`/`flags`，`int.max` 哨兵过滤，赛道由 `menuSettings.json` 兜底；LMU rFactor XML 的 `<Lap>` 文本秒、`TrackLength`、`CarType`。
- 里程：LMU 用 XML `TrackLength`，AC 读 `content/tracks/<id>/ui/ui_track.json` 的 `length`/`name`，其余查内置赛道长度表；未知赛道不计入并提示。报告新增 `bestLapMs`、`recentSessions`、`dataDirectory`、`playerName`。
- 验证：`flutter test` 52/52、`flutter analyze` 无 error/warning；真机读取 AC（20 圈 / 最快 1:35.297 / 120km）、ACC（7 圈 / 1:27.015 / spa）、LMU（158 场 / 最快 1:29.539 / 3719.91km）；已重新打包。

### v2.8 ｜ 2026-11-18 ｜ 游戏根目录绑定状态提示
- 设置页「游戏数据」分区顶部新增 `_GameRootStatusChip`：未绑定（灰底 `link_off`）/ 已绑定（绿底 `link`）/ 读取中（主题色 `hourglass_top`）。
- 已读取到游戏数据时，额外显示识别游戏标签 `GameRootReport.gameLabel`。
- 验证：`flutter test` 47/47、`flutter analyze` 无 error/warning、实机截图确认「未绑定游戏根目录」标签、已重新打包。

### v2.7 ｜ 2026-11-18 ｜ 获取游戏根目录改为「先选游戏再选目录」
- 设置页按钮改为「获取游戏根目录」，点击先弹出 `_GameRootPickerDialog`：神力科莎（Assetto Corsa）/ 神力科莎 竞速版（ACC）/ 勒芒（Le Mans Ultimate）+ 取消，并提示“先选择要读取的游戏，再指定它的安装根目录”。
- 选择游戏后再打开系统目录选择框，标题为「选择 X 的根目录」；根目录仍持久化到 `game_root_path`。
- `inspectRoot(root, {gameHint})`：以玩家所选游戏作为兜底（目录名无法识别时也能正确取该游戏的成绩/调教目录）。
- `GameRootReport.gameLabel` 改为中文游戏名。
- 验证：`flutter test` 47/47（新增 gameHint 用例）、`flutter analyze` 0 error / 0 warning、实机截图确认弹窗三项、已重新打包。

### v2.6 ｜ 2026-11-18 ｜ 设置页选择游戏根目录并统计游戏数据
- 设置页新增「游戏数据」分区：显示当前根目录、`选择游戏根目录` 按钮、`重新读取`、读取进度条与统计结果。
- 根目录持久化：`AppSettings.gameRootPath` ↔ `app_settings` 表键 `game_root_path`；进入设置页自动读取一次。
- `LocalGameScanner.inspectRoot(root)`：识别游戏（AC/ACC/LMU）后合并「根目录内成绩目录 + 该游戏默认成绩目录」解析成绩，统计：
  - 比赛场次与正赛 / 排位 / 练习分布、总圈数
  - 里程估算：内置 39 条常见赛道单圈长度表，按 `圈数 × 长度` 累加；未收录赛道单独列出且不计入
  - 车辆使用：按车名汇总场次与圈数（前 5）
  - 调教文件：扫描 AC `Documents\Assetto Corsa\setups`、ACC `Documents\...\Setups`、LMU `UserData\Player\Settings`（及根目录 `setups`），取最近 5 个展示
- 验证：`flutter test` 46/46（新增 `inspectRoot` 统计用例）、`flutter analyze` 0 error / 0 warning、实机截图确认设置页分区与按钮、已重新打包。

### v2.5 ｜ 2026-11-18 ｜ 全局过渡动画 + 选择游戏根目录自动识别
- 新增 `core/widgets/reveal.dart`：`Reveal(child, index)` 卡片入场动画（淡入 + 上移 14px，一次播放；`index` 间隔 35ms、上限 8 级；遵循系统“减少动态效果”）。
- 页面级过渡：`_RouteSwitcher` 中空一帧后，新页面用 220ms 淡入 + 上移 10px（`TweenAnimationBuilder`，仍保持“旧页先消失”）。
- 卡片接入：导入页 4 张、设置页 `_Section`、首页车库摘要、SimHub 实时卡、F1 赛历/积分榜、资料库详情 5 张、车库列表/详情（0–3）、帮助页 2 张，共 18 处；`ListView.builder` 内的条目不加，避免滚动时重复播放。
- 游戏根目录：`LocalGameScanner.scan(extraDirectories:)` 先用目录名 / `AC2.exe` / `assettocorsa.exe` / `Le Mans Ultimate.exe` / `UserData\Log` 识别游戏，再定位其成绩子目录（LMU `UserData\Log\Results`、ACC `Results`、AC `out`），识别不了才递归整个目录；来源列表显示真实游戏名。
- 导入页按钮改为「选择游戏根目录」，扫描后提示「已识别 XXX，读取 N 条成绩」。
- 验证：`flutter test` 45/45（新增根目录识别测试）、`flutter analyze` 0 error / 0 warning、已重新打包并录屏冒烟。

### v2.4 ｜ 2026-11-18 ｜ 切页改为「先清空、再显示」
- 需求：切换页面时前页面必须先消失，再显示后页面，不允许新旧同屏。
- 实现：`ResponsiveScaffold` 内新增 `_RouteSwitcher`（StatefulWidget）。`location` 变化时先把 `_shownLocation` 置空，该帧只渲染背景（`SizedBox.expand`）；`addPostFrameCallback` 在下一帧挂载新页面（仍用 `KeyedSubtree(location)` 保证状态重置）。首帧初始化直接显示，不闪。
- 代价：每次切页固定多一帧（约 16ms）空背景，视觉上是“旧页消失 → 新页出现”，无过渡动画、无残影。
- 验证：新增 `test/widget/route_switcher_test.dart`（切页帧内旧页面 `findsNothing`、新页面也 `findsNothing`；下一帧新页面出现）；`flutter test` 44/44；`flutter analyze` 0 error / 0 warning；已重新打包 `release/pushpush-1.0.0-win-x64/`。

### v2.3 ｜ 2026-11-18 ｜ 录屏定位切页残影并修复、支持选择游戏安装目录扫描
- 残影定位：用 PowerShell + `CopyFromScreen` 对最大化窗口逐帧录屏（自动点击 首页→数据→资料库→首页→数据），在帧中确认旧页面内容（SimHub 卡、我的数据、快捷入口）残留在新页面空白区域，属真实渲染问题而非主观感受。
- 根因：页面 `Scaffold` 全透明，全局背景由 `RacingBackground` 单层提供；导航时只替换了页面子树，背景层未变，Windows 端复用旧图层导致旧页面像素残留。仅靠「无动画切换 + `KeyedSubtree`」不足。
- 修复：`ResponsiveScaffold` 给 `RacingBackground` 增加 `key: ValueKey('bg-$location')`（桌面与移动分支），每次切路由强制背景层连同页面整棵重建、全屏重绘，旧像素被覆盖。
- 缓存治理（性能）：上一条的整树重建代价偏高（`Scaffold`、banner、页面全部重挂）。改为 `RacingBackground(repaintToken: location)`：底层新增铺满整窗的 `_BackdropPainter`，仅当路由 token 变化时重绘一次纯色底，把整窗标记为脏区域以清除残留；页面区仍用 `KeyedSubtree(location)` 替换。背景纹理 painter 继续走 Flutter 光栅缓存不重绘，数据 provider 均为非 `autoDispose`，切页直接命中缓存。实测点击 tab → 页面像素变化 18–37 ms（含截屏采样开销），且残影未复现。
- 选择游戏目录：导入页「读取本地游戏数据」卡片新增「选择游戏目录」按钮（`FilePicker.getDirectoryPath`），用户指定游戏安装目录后递归扫描并合并内置 AC/ACC/LMU 默认目录结果；`LocalGameScanner.scan({extraDirectories})` 支持自定义目录，自定义源以「自定义」标签展示；`_collectFiles` 改为流式枚举并在候选上限处截断，避免扫描大型安装目录卡顿。
- 验证：`flutter analyze` 0 error / 0 warning（49 info 为既有 material 弃用提示等）；`flutter test` 43/43（新增 `test/unit/local_game_scanner_test.dart`：临时目录写入 AC JSON → 自定义源 fileCount=1、解析出 race 场次与圈速）；录屏复测 首页→F1→数据→首页→F1 各次切换后均无旧页面残留；实机点击「选择游戏目录」弹出标题为「选择游戏安装目录」的系统文件夹对话框；重新打包 `release/pushpush-1.0.0-win-x64/`。

### v2.2 ｜ 2026-11-18 ｜ 小窗 banner 可读性、页面切换残影、本地游戏数据读取
- 顶部 banner：红色辉光与速度线收敛到最右侧格子旗区域并降低透明度，窄窗口下不再压住「资料库 / 教程 / 设置」等导航文字。
- 页面切换：桌面端改用无动画页面切换（`PageTransitionsTheme`），`ResponsiveScaffold` 用 `location` 作为子树 key，切换路由时旧页面立即被完整替换，不再残留。
- 本地数据：新增 `AcJsonParser`（AC 初代 race_out 结构，大小写不敏感）并接入 `ImportRouter`；新增 `LocalGameScanner`，自动查找 `Documents/Assetto Corsa/out`、`Documents/Assetto Corsa Competizione/Results` 与 Steam 库（含 `libraryfolders.vdf`）下的 `Le Mans Ultimate/UserData/Log/Results`，导入页新增「扫描本地数据」卡片，可预览并直接导入。
- 验证：`flutter analyze` 0 error / 0 warning；`flutter test` 42/42；AC JSON 结构临时用例验证通过；Windows Release 重新打包。

### v2.1 ｜ 2026-11-18 ｜ 品牌 logo 与黑红视觉重塑、F1 内容收敛到 F1 版块
- Logo：用户提供图片裁掉四边白边后保存为 `app/assets/images/logo.png`（约 1148×1146），重生成 Windows `app_icon.ico`（16–256 多尺寸）与 Android `mipmap-*/ic_launcher.png`；`pubspec.yaml` 注册 `assets/images/`。
- 视觉：`app_theme.dart` 改为以 logo 为基准的纯黑 + 品牌红；新增 `RacingBackground`（黑底红辉光、斜线速度纹理、右下格子旗）与 `BrandLogo` / `BrandWordmark`；banner 重做（Logo + 字标 + 斜切选中块 + 格子旗条），卡片/按钮/输入框/分段按钮/标签栏统一斜切红黑风格；默认主题改为深色（跟随系统时也使用深色）。
- F1 收敛：新增 `F1HubPage`（`/f1`，四标签：赛历/积分榜/车手/车队）；`ScheduleView` / `StandingsView` 改为嵌入视图，缓存管理移到赛历「更多」菜单；车手/车队详情路由改为 `/f1/driver/:id`、`/f1/team/:id`；删除首页 F1 入口卡与 F1 缓存区块、设置页 F1 缓存区块；资料库只保留赛道（`/library/track/:name`）。
- F1 中文化补全：赛历/分站的城市与赛道名改为中文（已是中文的赛道名原样保留），积分榜车手副标题回退到资料库车队名，补充 HER/BEG 等 2026 车手中文名。
- 验证：`flutter analyze` 0 error / 0 warning（48 info，均为既有 material 弃用提示等）；`flutter test` 42/42；Windows Release 构建成功；重新打包 `release/pushpush-1.0.0-win-x64/` 与 zip。

### v2.0 ｜ 2026-11-15 ｜ F1 数据全面中文化
- 新增 `app/lib/core/i18n/f1_zh.dart`：F1 英文数据 → 中文显示映射（大奖赛、赛道、地点、国家/国家代码、车手、车队、场次、赛道类型），未收录值原样返回。
- `openf1_repository_impl.dart` 在读取映射层（`_toMeeting` / `_toSession` / `_toDriver` / `_toStanding`）接入翻译；数据库仍写入英文原值，避免影响缓存比对、按名称查询与路由。
- `SessionResult.statusLabel` 由 `DSQ/DNF/DNS` 改为「取消资格/退赛/未发车」。
- `standings_page.dart`、`library_page.dart`、`library_detail_pages.dart` 展示层中文化（车手/车队/赛道/国家/赛道类型）；资料库路由（`/library/track/<英文名>`、`/library/team/f1:<英文队名>`）与车库筛选仍使用英文原值。
- `library_repository_impl.dart` 新增中文关键字搜索：英文匹配为空时回退到全量列表按翻译后的名称筛选。
- 验证：`flutter analyze` 0 error / 0 warning（42 info）；`flutter test` 42/42 通过。

### v1.9 ｜ 2026-11-15 ｜ 打包目录独立到根目录 release/
- 删除旧打包目录 `dist/`，发布产物统一放到仓库根目录下的独立文件夹 `release/`：`release/pushpush-1.0.0-win-x64/` 与 `release/pushpush-1.0.0-win-x64.zip`（13.2 MB）。
- `scripts/package-windows.ps1` 输出路径改为 `release/`；并修复脚本从仓库根目录执行时 `flutter build` 找不到工程的问题（构建前 `Push-Location app`，结束后 `Pop-Location`）。
- 包内结构：`pushpush.exe` + `flutter_windows.dll` + `sqlite3*.dll` + `data/`，以及独立 `simhub-plugin/`（`PushpushBridge.dll`、`install.ps1`、`README.md`、`.sln`、源码）。
- 重新完整构建并打包，启动验证：从 `release` 目录直接运行 `pushpush.exe` 成功，自动连接 SimHub（`/health` status ok、port 8777）。

### v1.8 ｜ 2026-11-15 ｜ 命名统一 pushpush、插件独立存放、教程页、实时数据卡片、战绩改名数据
- 命名统一：Dart 包名 `racehub` → `pushpush`（含测试 import）、`RaceHubApp` → `PushpushApp`、数据库 `pushpush.sqlite`（启动时自动把旧 `racehub.sqlite` 改名迁移）、日志目录 `%LOCALAPPDATA%\pushpush`、备份文件 `pushpush-backup-*.json`、Android/iOS 包名 `com.pushpush.app`、Windows CompanyName/版权、C# 程序集与命名空间 `PushpushBridge`、插件类 `PushpushBridge.PushpushBridgePlugin`、插件配置目录 `%LOCALAPPDATA%\PushpushBridge`。
- 插件独立存放：发布包内 `simhub-plugin/`（`PushpushBridge.dll` + `install.ps1` + `README.md` + `.sln` + 源码），SimHub 根目录部署同名 DLL；`install.ps1` 会清理旧 `RaceHubBridge.dll` 与旧类名启用项，并已实机重新编译、部署、重启验证（`/health` ok，`port.txt` 写入新目录）。
- 教程页：新增 `/help`（`features/help/presentation/help_page.dart`），7 步图文教程 + 常见问题 + 地址/路径速查 + 「立即连接 / 打开设置 / 复制地址」；入口：桌面 banner「教程」、手机首页右上角图标、设置页 SimHub 区块「连接教程」、数据页未连接卡片「查看连接教程」。
- 实时数据：`数据` 页顶部新增 `_LiveSimHubCard`，显示连接状态/录制中、游戏、赛道、车型、类型、圈数、上一圈、最快圈、位置；未连接时给出一键连接与教程入口，已连接但未进赛道时提示「等待进入比赛」。
- 文案改名：「战绩」→「数据」（导航、首页概览卡片、页面标题、清空确认、备份说明、`appTagline`）。
- 验证结果：`flutter analyze` 0 error / 0 warning；`flutter test` 42/42；Windows Release 构建成功；发布包重新打包，启动后自动连接新插件（`clients=1`）。

### v1.7 ｜ 2026-11-15 ｜ 区分电脑端/手机端并打包电脑端发布包
- 目录整理：新增 `dist/`（按平台分目录的发布产物，仅存可分发文件）与 `scripts/`（打包脚本）；`app/` 内 `windows/`、`android/`、`ios/` 作为平台工程保留，共用 `lib/`。
- 新增 `scripts/package-windows.ps1`：读取 `app/pubspec.yaml` 版本 → `flutter build windows --release` → 复制到 `dist/windows/pushpush-<version>-win-x64/` → 附带 `simhub-bridge/`（`install.ps1`、`README.md`、`.sln`、插件源码，排除 `bin/obj`）→ 压缩同名 zip。支持 `-SkipBuild` 仅重打包。
- 本次产物：`dist/windows/pushpush-1.0.0-win-x64/`（`pushpush.exe` + `flutter_windows.dll` + `sqlite3*.dll` + `data/` + `simhub-bridge/`）与 `pushpush-1.0.0-win-x64.zip`（13.2 MB）。
- 插件直接使用：发布包 `simhub-bridge/` 根目录附带预编译 `RaceHubBridge.dll`，复制到 SimHub 根目录并在「设置 → 插件」启用即可，无需 C# 编译环境；`README.md` 新增「直接使用已编译的 DLL」章节。
- 电脑端/手机端边界写入第 4.2 节：导航形态、SimHub 与本地文件导入仅 Windows；手机端产物待 Android SDK 就绪后放 `dist/android`、`dist/ios`。
- 验证结果：发布目录内的 `pushpush.exe` 直接启动成功（窗口标题 `pushpush`），启动后自动连接 SimHub；`flutter analyze` 0 error / 0 warning，`flutter test` 42/42。

### v1.6 ｜ 2026-11-15 ｜ 启动自动连接 SimHub + 首页状态可跳转设置
- 改动范围：`app/lib/features/garage/presentation/providers/simhub_providers.dart`、`app/lib/features/home/presentation/home_page.dart`、`app/lib/features/settings/presentation/settings_page.dart`。
- 自动连接：`SimHubNotifier.build()` 末尾调度一次性 `_autoConnect()`；仅 Windows（`simHubSupportedProvider`）且非演示模式下，读取设置后若状态仍为 `disconnected` 则调用 `connect()`。用 `ref.onDispose` 置位的局部 `disposed` 标志避免旧实例重复连接；读取设置失败只记日志，不打断 UI。
- 首页跳转：`_DataSourceRow` 中的 SimHub `StatusChip` 外包 `Tooltip` + `InkWell`，点击 `context.go('/settings?section=simhub')`，悬停显示「前往设置页连接 SimHub」。
- 设置定位：设置页读取 `?section=simhub`，首帧后 `Scrollable.ensureVisible` 滚动到 SimHub 区块（`_Section` 新增可选 `key`，ListView 增加 `ScrollController`）。
- 验证结果：`flutter analyze` 0 error / 0 warning（40 info，均为既有 material 弃用提示）；`flutter test` 42/42 通过；Windows Release 构建成功（`pushpush.exe`）。

### v1.5 ｜ 2026-11-15 ｜ 设置页内嵌 SimHub 连接说明
- 改动范围：`app/lib/features/settings/presentation/settings_page.dart`。
- 在「SimHub 桥接」区块底部新增可展开的 **连接说明**（默认折叠），包含 5 个步骤：启动 SimHub → 复制 `RaceHubBridge.dll`/运行 `install.ps1` → 在 SimHub 设置→插件启用 **pushpush Bridge** → 本页点击连接（默认 `ws://127.0.0.1:8777/stream`，自动探测 8777–8779 与 `port.txt`）→ 用 `/health` 与 `SimHub.txt` 排障。
- 步骤文本使用 `SelectableText`，地址/路径可直接选中复制；样式沿用主题色（红色步骤序号）。
- 验证结果：`flutter analyze` 0 error / 0 warning（40 info）；`flutter test` 42/42 通过；Windows Release 构建成功（`pushpush.exe`，`data/app.so` 已更新）。

### v1.4 ｜ 2026-11-15 ｜ 改名 pushpush + SimHub 连接修复
- 改动范围：`app/lib/core/strings/app_strings.dart`、`core/config/app_config.dart`、`app.dart`、`core/widgets/racing_top_bar.dart`、`features/garage/data/simhub/websocket_simhub_client.dart`、`features/garage/presentation/providers/simhub_providers.dart`、`shared/models/app_settings.dart`、`windows/runner/main.cpp`、`windows/runner/Runner.rc`、`windows/CMakeLists.txt`、`android/app/src/main/AndroidManifest.xml`、`ios/Runner/Info.plist`、`simhub-bridge/RaceHubBridge/Plugin.cs`、新增 `simhub-bridge/install.ps1` 与 `simhub-bridge/README.md`。
- 改名：对外显示名统一为 **pushpush**（banner `PUSHPUSH`、App 标题、窗口标题、产品名、Android/iOS 标签、关于文案、OpenF1 User-Agent），Windows 产物改为 `pushpush.exe`；内部包名/数据库名/`RaceHubBridge` 程序集名保持不变，避免破坏既有数据与协议。
- SimHub 无法连接的原因与修复：
  - 插件 DLL 从未部署到 SimHub 安装目录 → 新增一键安装脚本并已完成本机部署。
  - 插件接口与 SimHub 9.11.22 SDK 不兼容（缺少 `IPlugin.PluginManager` 属性、`DataUpdated` 委托参数顺序不同）→ 已补齐并编译通过。
  - App 连接地址缺少 `/stream` 路径 → 客户端统一归一化为 `/stream`，默认地址改为 `ws://127.0.0.1:8777/stream`。
  - 插件端口回退后 App 连不上 → 客户端依次尝试配置端口、`port.txt`、8777–8779；`/health` 解析兼容 `bridgeVersion`/`port`。
  - 连接失败提示改为可操作文案（提示启动 SimHub / 启用插件）。
- 验证结果：`flutter analyze` 0 error / 0 warning（40 info）；`flutter test` 42/42 通过；插件已用 Roslyn `csc` 编译并部署到 `D:\APP\SimHub`，`install.ps1 -EnablePlugin` 启用成功；`GET http://127.0.0.1:8777/health` 返回 `status=ok`，`ws://127.0.0.1:8777/stream` 收到 `hello` 事件；Windows Release 构建成功（`pushpush.exe`，窗口标题验证为 `pushpush`）。
- 遗留问题：真实游戏会话下的 `/properties` 属性路径仍需核对；尚未用真实 ACC 数据校验设备常量集；Android 未构建；真实样本与 Widget/集成测试仍缺。

### v1.3 ｜ 2026-11-15 ｜ 桌面端改为顶部赛车风 banner 导航
- 改动范围：`app/lib/core/widgets/racing_top_bar.dart`（新增）、`core/widgets/responsive_scaffold.dart`、`core/theme/app_theme.dart`、`features/home/presentation/home_page.dart`；`docs/spec/01`、`02` 导航描述同步；本文件第 6/9.2/11.3/12 节。
- 关键决策：
  - 桌面端（≥900）移除左侧 `NavigationRail`，改为顶部 banner：左侧品牌区（RACEHUB + 斜切红色 Logo），中间 5 个导航入口（首页/F1/战绩/资料库/设置），选中项用 `ClipPath` 平行四边形红块；banner 内叠加斜线纹理与格子旗、底部红色速度线。
  - 手机/平板（<900）保持底部 4 项导航，设置仍从首页进入。
  - 导航目的地与高亮索引抽到 `racing_top_bar.dart`（`raceNavDestinations` / `raceNavIndex`），底部导航复用，避免两处维护。
  - 主题叠加赛车风：AppBar 标题字距 0.8、字重 700；输入框/按钮圆角收紧为 8；FAB 改为红色；新增滚动条样式；桌面端首页标题只显示「首页」避免与 banner 品牌重复。
  - 对齐规格偏离：`01-product-spec.md` 与 `02-architecture.md` 原写「桌面 NavigationRail」，按本次需求改为 banner，并已同步两处规格描述。
- 验证结果：`flutter analyze` 0 error / 0 warning（40 info，均为 SDK 迁移与既有风格提示）；`flutter test` 42/42 通过；Windows Release 重新构建成功（43.4s），`racehub.exe` 启动 8s 无异常退出。
- 遗留问题：未人工目视复核 900px 附近与高分屏缩放下的 banner 排版；Android 未构建；真实样本与 Widget/集成测试仍缺。

### v1.2 ｜ 2026-11-15 ｜ 打通 Windows Release 构建
- 改动范围：环境（VS Build Tools 2022）、本文件第 4.3 / 10 / 12 节；业务代码未改动。
- 关键步骤：
  - 开启 Windows 开发者模式后 `flutter pub get` 成功。
  - 逐次重跑 `flutter build windows --release` 补齐 `.plugin_symlinks` 的 5 个插件链接（每次运行推进一个）。
  - 用 `winget` 安装 Visual Studio 2022 Build Tools 17.14.45 + VCTools 工作负载（MSVC 14.44、Windows SDK 10.0.26100、CMake 3.31.6）。
  - 首次 MSBuild 出现 `MSB6006: Lib.exe 退出码 2`，单独重编 `flutter_wrapper_app.vcxproj` 后再次构建通过。
- 验证结果：产物 `app/build/windows/x64/runner/Release/racehub.exe` 生成，直接启动运行 12s 无异常退出；`flutter_windows.dll`、`sqlite3.dll`、`data/` 齐全。
- 遗留问题：Android SDK/JDK 缺失未构建 APK；`cupertino_icons` 字体告警；C# 插件与真实样本仍未验证。

### v1.1 ｜ 2026-11-15 ｜ 按规格实现 RaceHub 全量代码骨架
- 改动范围：`app/`（Flutter 三端 + core/features/shared + 42 个单测）、`simhub-bridge/`（C# net48 插件源码）、`samples/csv/`、`app/assets/mock/simhub_stream.json`。
- 关键实现：
  - Drift 13 张表、4 个 DAO、schemaVersion=1，`build_runner` 已生成 `.g.dart`。
  - OpenF1 客户端（串行 300ms + 指数退避 + api_cache 优先/stale 降级），F1 赛历/分站/积分榜/首页。
  - 战绩 CRUD、CSV/ACC JSON/LMU XML 解析、sha256 去重、导入预览与冲突策略、JSON 备份恢复。
  - SimHub 桥接：WS 客户端（重连/Ping/健康检查）、Mock 回放、Recorder、协议解析；C# 插件含 `/health` `/snapshot` `/properties` `/stream`、8777–8779 端口回退、`port.txt`、mapping.json 热重载、100 条广播队列上限。
  - 资料库搜索与详情、设置（主题/SimHub/缓存/备份/清空）。
- 关键决策：本机无 git，Flutter SDK 放在 `.tools/flutter`；Drift 代码生成改用 `dart.exe`；测试只覆盖纯逻辑，避免 sqlite3 原生库。
- 验证结果：`flutter analyze` 0 error / 0 warning（41 info 为 SDK material 迁移与风格提示）；`flutter test` 42/42 通过。
- 遗留问题：开发者模式未开启导致 `pub get` 退出码 1；C# 插件未实机编译；ACC/LMU/SimHub 真实样本与 Widget/集成测试待补。

### v1.0 ｜ 2026-11-15 ｜ 建立项目阅读文档与规格归档
- 创建 `PROJECT_GUIDE.md`：项目定位、决策、结构、分层规则、数据/集成速查、里程碑、全局约定、进度与变更流程。
- 将 00–06 规格文档归档至 `docs/spec/`，作为需求与协议权威来源。
- 关键决策：确立「改动前读本文件、改动后回写本文件」的强制流程，变更记录追加于本节。
- 遗留问题：`app/`、`simhub-bridge/`、`samples/` 均未创建；代码进度表全部为未开始。

---

## 14. 修改前自检清单

- [ ] 已读本文档第 1、4、5、11、12 节，并查阅对应规格文档。
- [ ] 改动符合分层规则（UI 不直接发请求 / 不直接用 Drift）。
- [ ] 新页面具备四态，缺失值显示 `—`。
- [ ] 数据库变更带 migration 与迁移测试。
- [ ] 新增/修改的代码有对应单元或 Widget 测试，且不访问真实网络。
- [ ] 已运行 `flutter analyze` 与 `flutter test`（代码改动时）。
- [ ] 已更新第 12 节进度表，并在第 13 节追加变更记录。
