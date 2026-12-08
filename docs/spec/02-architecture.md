# 02 技术架构与工程结构

## 1. 技术栈

| 层 | 选型 | 说明 |
|---|---|---|
| UI | Flutter stable 3.50.x / Material 3 | 单代码库，Windows + Android + iOS |
| 状态 | `flutter_riverpod` 2.x | 使用 `Notifier` / `AsyncNotifier`，禁止在 Widget 内直接发请求 |
| 数据库 | `drift` + `sqlite3_flutter_libs` | 关系型、可迁移、可测试 |
| 网络 | `dio` | 拦截器做缓存、限流、日志 |
| 路由 | `go_router` | ShellRoute 承载手机底部导航 / 桌面顶部 banner 导航 |
| 图表 | `fl_chart` | 只做圈速折线，不引入重型图表库 |
| 文件 | `file_picker` | 导入 ACC/LMU/CSV |
| WebSocket | `web_socket_channel` | 连接 SimHub 桥接插件 |
| 其他 | `intl`、`uuid`、`collection`、`shared_preferences`、`path_provider`、`csv` | 格式化、ID、集合工具、轻量设置、路径 |

`pubspec.yaml` 版本约束以 pub.dev 当前稳定版为准，建议：

```yaml
dependencies:
  flutter_riverpod: ^2.5.0
  drift: ^2.20.0
  sqlite3_flutter_libs: ^0.5.24
  drift_flutter: ^0.2.0
  dio: ^5.7.0
  go_router: ^14.2.0
  fl_chart: ^0.69.0
  intl: ^0.19.0
  file_picker: ^8.1.0
  csv: ^6.0.0
  web_socket_channel: ^3.0.0
  uuid: ^4.5.0
  path_provider: ^2.1.4
  shared_preferences: ^2.3.0
  collection: ^1.18.0

dev_dependencies:
  drift_dev: ^2.20.0
  build_runner: ^2.4.0
  flutter_test:
    sdk: flutter
  mocktail: ^1.0.4
  integration_test:
    sdk: flutter
```

---

## 2. 分层架构

```text
Presentation (Widget / Page)
        ↓ 读取状态、触发 Action
Application (Riverpod Notifier / Controller)
        ↓ 调用
Domain (Entity / Repository 接口 / 用例)
        ↓ 实现
Data (RepositoryImpl / RemoteDataSource / LocalDataSource / Parser)
        ↓
Drift SQLite        OpenF1 HTTP        SimHub WebSocket        文件系统
```

硬性规则：

- UI 不直接依赖 Drift、dio、WebSocket。
- Repository 接口定义在 `domain/repositories`，实现在 `data/repositories`。
- 所有外部数据先转成 Domain Entity，再交给 UI。
- 解析器、缓存、限流、导入器都可以独立单元测试。

---

## 3. 目录结构

```text
app/lib/
├── main.dart
├── app.dart
├── core/
│   ├── config/app_config.dart          # 常量、API 地址、TTL、默认端口
│   ├── db/
│   │   ├── app_database.dart           # Drift 数据库与 migration
│   │   └── tables.dart                 # 所有表定义
│   ├── network/
│   │   ├── dio_client.dart
│   │   ├── rate_limiter.dart
│   │   └── api_exception.dart
│   ├── router/app_router.dart
│   ├── theme/app_theme.dart
│   ├── utils/
│   │   ├── formatters.dart             # 时间、圈速、积分
│   │   ├── result.dart                 # Result<T> / Failure
│   │   └── app_logger.dart
│   └── widgets/
│       ├── responsive_scaffold.dart
│       ├── async_value_view.dart
│       ├── empty_view.dart
│       ├── error_view.dart
│       └── status_chip.dart
├── features/
│   ├── home/
│   │   └── presentation/home_page.dart
│   ├── f1/
│   │   ├── domain/
│   │   │   ├── entities/               # Meeting, F1Session, SessionResult, Standing
│   │   │   └── repositories/f1_repository.dart
│   │   ├── data/
│   │   │   ├── openf1_api.dart
│   │   │   ├── openf1_repository_impl.dart
│   │   │   └── f1_local_dao.dart
│   │   └── presentation/
│   │       ├── pages/                  # schedule_page, meeting_detail_page, standings_page
│   │       ├── widgets/
│   │       └── providers/f1_providers.dart
│   ├── garage/
│   │   ├── domain/
│   │   │   ├── entities/               # GameSession, GameLap
│   │   │   └── repositories/garage_repository.dart
│   │   ├── data/
│   │   │   ├── garage_repository_impl.dart
│   │   │   ├── simhub_client.dart
│   │   │   ├── simhub_recorder.dart
│   │   │   ├── import/
│   │   │   │   ├── import_router.dart
│   │   │   │   ├── acc_json_parser.dart
│   │   │   │   ├── lmu_xml_parser.dart
│   │   │   │   └── csv_parser.dart
│   │   └── presentation/
│   │       ├── pages/                  # garage_list, session_form, session_detail, import_flow
│   │       ├── widgets/
│   │       └── providers/garage_providers.dart
│   ├── library/
│   │   ├── domain/entities/
│   │   ├── data/library_repository_impl.dart
│   │   └── presentation/
│   └── settings/
│       ├── presentation/settings_page.dart
│       └── providers/settings_providers.dart
└── shared/
    └── models/app_settings.dart
```

测试目录：

```text
app/test/
├── unit/            # formatters, parsers, rate_limiter, repository cache
├── widget/          # 页面四态、表单校验
└── fixtures/        # JSON/XML/CSV 样本
app/integration_test/
└── app_flow_test.dart
```

---

## 4. 状态管理规范

- 全局单例依赖：`databaseProvider`、`dioProvider`、`repositoryProvider`。
- 页面状态：`AsyncNotifierProvider.family`，参数用稳定的值对象（年份、筛选条件）。
- 不允许在 `build()` 中创建 Provider 容器或数据库。
- 所有异步操作返回 `Result<T>` 或抛出统一 `ApiException`，由 Notifier 转成 `AsyncError`。
- 刷新策略：`ref.invalidate(provider)` 或显式 `refresh()`；下拉刷新必须保留旧值（`AsyncValue` 的 `isRefreshing`）。

核心 Provider：

```dart
final databaseProvider = Provider<AppDatabase>((ref) => throw UnimplementedError());
final f1RepositoryProvider = Provider<F1Repository>((ref) => throw UnimplementedError());
final garageRepositoryProvider = Provider<GarageRepository>((ref) => throw UnimplementedError());
final simHubConnectionProvider = NotifierProvider<SimHubConnectionNotifier, SimHubState>(...);
final seasonProvider = AsyncNotifierProvider.family<SeasonNotifier, SeasonData, int>(...);
final gameSessionsProvider = AsyncNotifierProvider.family<GameSessionsNotifier, List<GameSession>, SessionFilter>(...);
```

---

## 5. 路由

```text
/                         首页
/f1                       F1 赛历
/f1/standings             积分榜
/f1/:year/:meetingKey     分站详情
/garage                   战绩列表
/garage/new               新增记录
/garage/:id               战绩详情
/garage/import            导入流程
/library                  资料库
/library/driver/:id
/library/team/:id
/library/track/:id
/settings                 设置
```

- 手机端使用 `ShellRoute` + `BottomNavigationBar`。
- 桌面端使用 `ShellRoute` + 顶部 `RacingTopBar` banner 导航。
- 详情页在宽屏用 `MasterDetail` 布局，在手机端 push 新页面。
- 路由参数使用 `int`/`String` 显式解析，非法参数回到列表页。

---

## 6. 网络与缓存

### OpenF1 客户端

- Base URL：`https://api.openf1.org/v1`
- 当前实测无需 API Key；保留 `OPENF1_API_KEY` 配置项，若有则加 `Authorization: Bearer`。
- 请求头：`Accept: application/json`，自定义 `User-Agent: pushpush/1.0 (personal project)`。
- 连接超时 10 秒，接收超时 20 秒。
- **串行请求 + 最小 300ms 间隔**，失败指数退避（1s、2s、4s、8s，最多 3 次）。
- 429/5xx 不重试超过 3 次；4xx 直接返回错误。
- 响应缓存写入 `api_cache` 表（key = 完整 URL + 查询参数），同时写入业务表。

### TTL 建议

| 数据 | TTL |
|---|---|
| 赛历 meetings/sessions | 6 小时 |
| 已结束 session 结果 | 24 小时 |
| 进行中 session 结果 | 60 秒 |
| 积分榜 | 6 小时 |
| 车手/车队资料 | 7 天 |

### 降级

- 网络失败时优先返回数据库缓存，并标记 `isStale=true`。
- 无缓存时返回失败，由页面展示错误态与重试。
- 首页数据源状态条根据最近请求结果更新。

---

## 7. SimHub 接入架构

```text
AC/ACC/LMU
   ↓ 共享内存
SimHub（Windows）
   ↓ C# 插件 PushpushBridge
WebSocket ws://127.0.0.1:8777 + HTTP 快照
   ↓
Flutter 桌面端 SimHubClient
   ↓
SimHubRecorder（会话聚合、去重、落库）
   ↓
Drift game_sessions / game_laps
   ↓
手机端通过本地备份或后续云同步查看
```

实现要求：

- `SimHubClient` 只负责连接、重连、解析 JSON 帧。
- `SimHubRecorder` 负责把 `lapCompleted` 聚合为 `GameSession`，把 `sessionEnd` 落库。
- 手机端不自动连接；设置页显示「SimHub 采集仅支持 Windows 桌面端」。
- 提供 `MockSimHubClient`，从 `assets/mock/simhub_stream.json` 回放，保证无 Windows 环境也能开发 UI。
- 断线重连：1s、2s、4s、8s、16s、30s 封顶。
- 连接状态：`disconnected / connecting / connected / error`，UI 必须可见。

协议细节见 `04-integrations.md`。

---

## 8. 文件导入架构

- `ImportRouter` 根据扩展名 + 内容特征选择解析器。
- 每个解析器输出统一的 `ImportPreview`：
  - `sessions: List<GameSessionDraft>`
  - `warnings: List<String>`
  - `errors: List<ImportIssue>`
- 用户确认后，`GarageRepository.importSessions()` 在单个事务中写入。
- 去重键：`sourceHash = sha256(来源 + 文件内容 + session 标识)`。
- 已存在时按用户选择跳过或覆盖；覆盖更新同一 `id`。
- 解析器必须容忍未知字段、缺失字段、不同大小写。

---

## 9. 同步预留设计

v1 不实现云同步，但必须预留：

- 所有业务表带 `updated_at`、`deleted_at`、`remote_id`、`sync_state`。
- 新增 `sync_outbox` 表记录待同步变更。
- 定义 `SyncService` 接口：

```dart
abstract class SyncService {
  Future<void> push();
  Future<void> pull();
  Stream<SyncStatus> get status;
}
```

- v1 注入 `NoopSyncService`，设置页显示「云同步即将上线」。
- 不在 v1 引入账号、Token、后端地址。

---

## 10. 平台配置

### Android

- `minSdk 23`，`targetSdk` 使用 Flutter 默认稳定值。
- `AndroidManifest.xml` 添加 `INTERNET`。
- 本地 SimHub 使用 `ws://`，需要允许明文流量：
  - 开发/个人版可设置 `android:usesCleartextTraffic="true"`。
  - 在关于页注明该权限仅用于局域网连接。
- 文件选择使用 `file_picker`，需处理 Android 13+ 的媒体权限差异。

### iOS

- `Info.plist` 添加：
  - `NSLocalNetworkUsageDescription`：用于连接同一局域网内的 SimHub 桥接服务。
  - `NSAppTransportSecurity → NSAllowsLocalNetworking = true`。
- 不支持自动采集，只做查看、手动录入与文件导入。

### Windows

- 打包为 MSIX 或直接发布 exe 目录；SimHub 插件单独安装。
- 桌面端启动时检测平台：`Platform.isWindows` 才允许自动连接。
- 不在 macOS/Linux 上显示可用的自动采集入口。

---

## 11. 错误处理与日志

统一异常：

```dart
sealed class AppException implements Exception {
  String get userMessage;
}

class NetworkException extends AppException {}
class RateLimitException extends AppException {}
class ParseException extends AppException {}
class ValidationException extends AppException {}
class SimHubException extends AppException {}
```

- 日志使用 `AppLogger`，开发环境输出到控制台，Release 仅保留最近 200 条到本地文件。
- 日志不得包含 API Key、完整文件内容、用户备注。
- 所有用户可见错误必须包含「发生了什么 + 可以怎么做」。

---

## 12. 性能与可用性预算

- 首页首屏 ≤ 2 秒（本地数据）。
- 战绩列表分页 50 条，详情页再加载圈速。
- 圈速图最多渲染 300 个点，超出按区间聚合。
- 表格使用 `ListView.builder` / `SliverList`，禁止一次性构建全部行。
- 图片为零；不加载车队 Logo，避免额外网络与版权问题。

---

## 13. 测试策略

| 类型 | 覆盖 |
|---|---|
| 单元测试 | 圈速/时间格式化、OpenF1 JSON 映射、CSV 解析、ACC/LMU 解析、限流器、缓存降级 |
| Widget 测试 | 首页四态、赛历分组、表单校验、导入结果页 |
| 集成测试 | 假 OpenF1 服务 + MockSimHubClient：启动 → 看赛程 → 新增记录 → 查看详情 |
| 手工回归 | 真机断网、时区切换、字体缩放、桌面宽屏 |

测试数据放 `app/test/fixtures/`，禁止在测试中访问真实网络。

---

## 14. 构建与质量门禁

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter analyze
flutter test
flutter build windows --release
flutter build apk --release
```

- `flutter analyze` 必须 0 error。
- 不允许提交未使用的 import、未处理的 Future、被注释掉的大段代码。
- 每次数据库 schema 变更必须提升 `schemaVersion` 并提供 `MigrationStrategy`。
