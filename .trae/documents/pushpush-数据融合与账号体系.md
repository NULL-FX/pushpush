# pushpush 数据融合、账号与资料库改造计划

> 版本：v1 ｜ 日期：2026-11-18
> 目标：把「文件读取数据」与「SimHub 数据」统一到数据页并交叉验证；详情页补齐分段/速度/对手参考；新增本地邮箱账号；资料库改为 4 条赛道攻略；去掉 Windows 原生标题栏。

## Context

当前应用已能解析 AC/ACC/LMU 成绩文件，也能通过 PushpushBridge 接收 SimHub 实时数据，但两条数据链彼此独立：首页里程表只读取文件汇总，`/garage` 数据页只显示已入库记录；窗口仍是 Windows 原生标题栏；资料库仍是通用赛道列表；没有账号体系。用户要求把两路数据合并去重、强化详情、增加登录与赛道攻略，并消除原生窗口框。

已确认决策：
- 窗口：自定义标题栏（保留拖动、最大化、最小化、关闭），使用 `window_manager`。
- 账号：本地邮箱账号 + 预留同步接口（本轮不做真实多端后端）。
- 资料库：内置静态资料（蒙扎、勒芒、银石、Spa），不联网抓取。
- 数据合并：交叉验证但不删除原始记录；优先展示文件数据，SimHub 补充速度等实时信息。

## 分阶段实现

### P1 无边框窗口 + 自定义标题栏
1. `app/pubspec.yaml` 增加 `window_manager: ^0.4.3`，执行 `flutter pub get`。
2. `app/lib/main.dart`：改为 async；`windowManager.ensureInitialized()`；`WindowOptions(size: 1280x720, minimumSize: 1024x680, center: true, titleBarStyle: TitleBarStyle.hidden, backgroundColor: Colors.transparent)`；在 `waitUntilReadyToShow` 中 `setAsFrameless()`、`show()`、`focus()`。
3. 新增 `app/lib/core/widgets/app_title_bar.dart`：高度 40；左侧品牌 logo/标题；中间 `DragToMoveArea` 拖动区（双击 `toggleMaximize`）；右侧最小化/最大化/关闭按钮（`windowManager.minimize / toggleMaximize / close`）。按 `windowManager.isMaximized()` 切换图标。
4. `app/lib/app.dart`：`MaterialApp.router` 增加 `builder`，统一包裹 `Column(children: [AppTitleBar(), Expanded(child: child)])`；仅 Windows 显示标题栏，其余平台直接返回 `child`。不改 `windows/runner/*.cpp`，避免与插件互相冲突。
5. 验收：Release 下无原生标题栏；拖动、双击最大化、最小化、关闭、四边缩放正常；最大化不遮挡任务栏。

### P2 启动自动连接 SimHub + 失败提示
1. 现状：`_autoConnect()` 已存在，但 provider 只在首页/数据页被 watch 时构建，且失败提示只体现在卡片状态。
2. 新增 `app/lib/core/widgets/simhub_connection_gate.dart`：全局挂载（`SizedBox.shrink()`），`ref.watch(simHubProvider)` 触发构建与自动连接；`ref.listen` 监听 `status == error`。
3. 失败时弹出 `AlertDialog`（只弹一次，进程级 `simHubPromptProvider` 标记），按钮：重试 / 去设置（`/settings?section=simhub`）/ 稍后。
4. `simhub_providers.dart` 增加 `retryConnect()` 与轻量退避重试（5s/15s/30s，最多 3 次；`Timer` 在 `ref.onDispose` 清理）；重试静默，不反复弹窗。
5. `/garage` 顶部与 `LiveSimHubCard` 保留离线横幅，避免弹窗关闭后无提示。
6. 验收：启动即尝试连接；SimHub 未启动只弹一次；启动 SimHub 后点重试可恢复。

### P3 数据页统一与交叉验证
1. `local_game_scanner.dart`：抽出 `Future<List<GameSessionDraft>> scanDrafts(String root, {String? gameHint})`，`inspectRoot` 内部复用（现有 `_parseFiles` 已产出草案，只需暴露并复用）。
2. 新增 `app/lib/features/garage/data/import/local_import_service.dart`：`syncAll(roots)` 逐个 `scanDrafts` → `garageRepository.importSessions(policy: skip)`；靠 `sourceHash` 去重。启动时（gate 中）执行一次；设置页“重新读取全部”与 `/garage` 下拉刷新也调用。
3. 新增 `app/lib/features/garage/domain/session_matcher.dart`：归一化赛道名（小写、去空格/符号、别名）；匹配键 = `game + 归一化赛道 + sessionType + |startedAt 差| <= 10 分钟`；同组内文件记录优先。
4. `garage_providers.dart` 新增 `unifiedSessionsProvider`：读取全部场次（最多 500），按匹配键分组；每组只返回一条“主记录”，并附带 `crossVerified`（同组是否同时存在 file 与 simhub）与 `duplicateIds`。列表不展示重复行。
5. `garage_list_page.dart`：行内增加来源徽标（`游戏文件` / `SimHub` / `已交叉验证`）与“仅看已验证”筛选；详情页显示来源说明与另一份记录的入口。
6. 验收：绑定根目录后无需重启，文件场次出现在数据页；同一场比赛只显示一条；详情可看到双来源。

### P4 详情页增强与数据采集
1. 数据库（`core/db/tables.dart`）：
   - `GameSessions` 增：`trackLengthM`、`maxSpeedKph`、`avgSpeedKph`（real，可空）。
   - `GameLaps` 增：`maxSpeedKph`、`avgSpeedKph`、`sector1MaxSpeedKph`、`sector2MaxSpeedKph`、`sector3MaxSpeedKph`（real，可空）。
   - 新表 `SessionParticipants`：`id`、`sessionId`(FK)、`driverName`、`carName`、`position`、`lapCount`、`bestLapMs`、`averageLapMs`、`bestSector1Ms/2Ms/3Ms`、`isPlayer`；唯一键 `(sessionId, driverName)`。
2. SimHub 插件（`simhub-bridge/PushpushBridge`）：
   - `PropertyMapping.cs` 增 `SpeedKmh`、`TrackLength`、`Sector1Time`、`Sector2Time`、`Sector3Time`、`Sector` 映射，缺失时返回 null。
   - `BridgeSession.cs` 每 Tick 采样速度：本圈最大速度、分段最高速度（按 `Sector` 切换重置）；`lapCompleted` 补发 `sector1Ms/2Ms/3Ms`、`maxSpeedKph`、`sectorXMaxSpeedKph`；`sessionStart` 补发 `trackLengthM`；hello 的 `schemaVersion` 升为 2。
   - 重新编译并部署（沿用 `simhub-bridge/install.ps1 -EnablePlugin`，需先停 SimHub）。
3. App 协议/录制：`simhub_protocol.dart`、`simhub_recorder.dart`、`GarageRepositoryImpl.importSessions` 接收并落库新字段；v1 插件缺字段时静默为空。
4. 文件解析：`acc_json_parser.dart` 读取 `leaderBoardLines` 全部车辆最快圈/分段；`ac_json_parser.dart` 读取 `players[]` 名次/最快圈；`lmu_xml_parser.dart` 读取各车手结果，统一生成 `SessionParticipants`。
5. 详情页（`garage_detail_page.dart`）新增：
   - `lap_sector_table.dart`：逐圈 S1/S2/S3 时间、分段最高速度、最快段高亮；平均速度 = `trackLengthM / lapTime`。
   - `driver_comparison_card.dart`：你的最快圈 vs 同场最快/平均/其他车手；显示分段差值与速度参考；无多人数据时隐藏。
   - 顶部摘要补总里程、平均速度、赛道长度。
6. 验收：ACC 多人比赛详情能看到其他车手圈速/分段；SimHub 场次显示速度；缺数据时对应区块隐藏而不是显示 0。

### P5 本地邮箱账号（预留同步）
1. 新表 `LocalAccounts`：`id`、`email`(unique)、`passwordHash`、`salt`、`iterations`、`displayName`、`createdAt`、`updatedAt`、`lastLoginAt`；新增 `core/db/daos/auth_dao.dart`。
2. 新增 `features/auth/`：`AuthRepository`（drift 读写）、`AuthNotifier`（`AsyncNotifier<AuthState>`：`unauthenticated / guest / authenticated(email)`；登录态存 `shared_preferences`）。
3. 密码：PBKDF2-HMAC-SHA256（`crypto` 已依赖），16 字节 `Random.secure` 盐，迭代 10 万次，在 `Isolate.run` 中计算；只存哈希。
4. 路由：`/login` 注册在 ShellRoute 之外（全屏，无导航）；`app_router.dart` 增加 `redirect`：未登录且非访客 → `/login`；`refreshListenable` 用轻量 `ChangeNotifier` 桥接 `AuthNotifier`。
5. 新增 `features/auth/presentation/pages/login_page.dart`：登录/注册切换、邮箱格式与密码长度校验、错误提示、加载态；提供“暂不登录，离线使用”（写入 guest 标记）。
6. 设置页新增“账号”区块：显示邮箱、退出登录；登录后 `SyncService.onSignedIn`。
7. 新增 `core/sync/sync_service.dart`（抽象）与 `NoopSyncService`（空实现），在 `core/providers.dart` 注入，为后续多端同步留接口。
8. 验收：注册→退出→用同邮箱密码登录成功；错误密码被拒绝；访客可离线使用；“多端查看”本轮仅保留接口，需后端才能真正生效（在 UI 中注明）。

### P6 资料库：4 条赛道攻略
1. 新增 `features/library/domain/entities/track_guide_entities.dart`：`TrackGuide`（赛道参数、弯数、长度、记录圈、`List<TrackSector>{名称,长度,刹车点米,入弯速度,挡位,走线}`、`Map<Game, SetupGuide>`）。
2. 新增 `features/library/data/static/track_guides.dart`：内置 Monza、Le Mans、Silverstone、Spa 四条静态资料；调教建议按 AC/ACC/LMU 分组；刹车点/走线以分段条目呈现；文案明确“参考建议”。
3. `library_detail_pages.dart`：`TrackDetailPage` 按赛道名/别名匹配 `TrackGuide`，新增区块：赛道数据、分段与刹车点、走线要点、调教建议（Tab：AC/ACC/LMU）、参考圈速；复用 `Card/Reveal/StatusChip`。
4. `library_page.dart`：顶部“精选赛道”4 张大卡（蒙扎/勒芒/银石/Spa），其余赛道保留在“全部赛道”；列表不再出现 F1 内容。
5. 验收：4 条赛道详情均有数据、刹车点、走线、三游戏调教；其他赛道详情显示“攻略整理中”。

## 数据库迁移与兼容
- `app_database.dart` 的 `schemaVersion` 由 1 升到 2（P1–P6 一次完成）：`onUpgrade` 仅 `addColumn`（全部可空/带默认值）与 `createTable`，不改名、不删列。
- 执行 `dart run build_runner build --delete-conflicting-outputs` 重新生成 `app_database.g.dart`。
- 旧数据：速度/分段速度为 null，UI 自动隐藏；账号表为空；备份 JSON 增加字段容错。
- 插件协议保持向后兼容：App 对缺少 `schemaVersion 2` 字段的 v1 事件不报错。

## 关键文件
- 窗口/外壳：`app/lib/main.dart`、`app/lib/app.dart`、新增 `core/widgets/app_title_bar.dart`、`core/widgets/simhub_connection_gate.dart`
- 数据：`features/garage/data/import/local_game_scanner.dart`、新增 `local_import_service.dart`、`domain/session_matcher.dart`、`presentation/providers/garage_providers.dart`、`presentation/pages/garage_list_page.dart`、`garage_detail_page.dart`、`data/garage_repository_impl.dart`
- 数据库：`core/db/tables.dart`、`core/db/app_database.dart`、新增 `core/db/daos/auth_dao.dart`
- SimHub：`features/garage/data/simhub/simhub_protocol.dart`、`simhub_recorder.dart`、`simhub-bridge/PushpushBridge/PropertyMapping.cs`、`BridgeSession.cs`
- 账号：新增 `features/auth/**`、`core/sync/sync_service.dart`
- 资料库：新增 `features/library/domain/entities/track_guide_entities.dart`、`features/library/data/static/track_guides.dart`、修改 `library_detail_pages.dart`、`library_page.dart`

## 验证
1. `flutter analyze` 无 error/warning；`flutter test` 全绿。
2. 新增单测：`session_matcher_test.dart`（±10 分钟与假阳性）、`auth_password_test.dart`（同盐同哈希/错误密码）、`simhub_protocol_test.dart`（v2 字段 + v1 兼容）、`track_guides_test.dart`（4 条赛道内容完整）。
3. 手动回归：
   - 启动应用 → 无原生标题栏、可拖动/缩放；SimHub 未启动弹一次提示；启动后重试成功。
   - 绑定 AC/ACC/LMU 根目录 → 数据页出现场次；与 SimHub 同场只显示一条并带“已交叉验证”。
   - 打开 ACC 多人场次详情 → 分段表、速度、其他车手参考正常；缺数据时隐藏。
   - 注册/登录/退出/离线访客；重启后登录态保持。
   - 资料库 4 条赛道攻略完整；F1 内容不在资料库出现。
4. 重新编译并部署 SimHub 插件（停 SimHub → `install.ps1 -EnablePlugin`），`/health` 正常。
5. 打包：`powershell -ExecutionPolicy Bypass -File scripts/package-windows.ps1`，在 Release 目录复验。
6. 更新 `PROJECT_GUIDE.md`（版本 +0.1，追加变更记录）。

## 风险与限制
- 速度依赖 SimHub 2Hz 采样与游戏是否暴露字段，极速可能偏低：界面标注“采样估算”；无数据整块隐藏。
- 交叉验证存在误匹配可能：只打标、不合并、不删除；提供来源说明。
- 本地账号无法真正多端同步：本轮只完成账号与 `SyncService` 接口，多端需要后续接入后端。
- `window_manager` 在不同 Windows 版本的贴边/DPI 行为有差异，需在 Release 下实测；如异常，回退为“原生标题栏 + 深色主题”（保底）。
