# 05 实施计划与验收标准

> 本计划按里程碑推进，**不按时间估算**。每个里程碑必须通过验收后才能进入下一个。

---

## 0. 执行原则

1. 先骨架、后功能、再联调：M0–M2 不依赖 SimHub，可独立完成并验证。
2. 先真实样本、后解析器：ACC/LMU 文件与 SimHub 属性必须先采集样本。
3. 每完成一个里程碑运行：

```bash
cd app
flutter analyze
flutter test
```

4. 不允许把未完成功能静默隐藏；必须显示明确状态。
5. 数据库 schema 变更必须带 migration。
6. 每个里程碑结束提交一次 git（如仓库已初始化）。

---

## M0 工程初始化与设计系统

### 目标

可运行的 Flutter 双端骨架，具备响应式导航、主题、路由与测试基线。

### 任务

| ID | 任务 | 依赖 | 验收 |
|---|---|---|---|
| M0-01 | `flutter create --platforms=windows,android,ios --org com.pushpush app` | 无 | 三端目录生成 |
| M0-02 | 配置 `pubspec.yaml` 依赖与 assets | M0-01 | `flutter pub get` 成功 |
| M0-03 | 实现 `AppTheme`（深色默认 + 浅色） | M0-02 | 首页可切换主题 |
| M0-04 | 实现 `ResponsiveScaffold`（BottomNav / 桌面顶部 banner） | M0-03 | 手机与桌面导航正常 |
| M0-05 | 配置 `go_router` 与 4 个占位页面 | M0-04 | 路由可达、无死链 |
| M0-06 | 配置 `analysis_options.yaml`（flutter_lints） | M0-01 | `flutter analyze` 0 error |
| M0-07 | 建立 `test/` 与 `integration_test/` 基线 | M0-05 | `flutter test` 通过 |
| M0-08 | 平台配置：Android INTERNET、iOS 本地网络描述 | M0-01 | 真机可启动 |
| M0-09 | 建立 `assets/mock/` 占位结构 | M0-02 | 资源可加载 |

### 完成标准

- App 在 Windows 与 Android 启动成功。
- 底部导航 4 项与桌面顶部 banner 导航可切换。
- 主题切换生效且所有文字可读。
- `flutter analyze` 0 error，`flutter test` 通过。

---

## M1 数据层与 F1 缓存

### 目标

Drift 数据库、Repository 接口、OpenF1 客户端、缓存与限流全部就绪，F1 数据可离线读取。

### 任务

| ID | 任务 | 依赖 | 验收 |
|---|---|---|---|
| M1-01 | 定义 `tables.dart` 与 `AppDatabase`（schemaVersion=1） | M0 | 数据库可创建 |
| M1-02 | 编写 Drift DAO：meetings/sessions/results/standings | M1-01 | 单元测试通过 |
| M1-03 | 实现 `DioClient`、`RateLimiter`、统一异常 | M0 | 限流器单测通过 |
| M1-04 | 实现 `OpenF1Api`（8 个端点） | M1-03 | fixture 解析通过 |
| M1-05 | 实现 `F1RepositoryImpl`：聚合、缓存、降级 | M1-02/04 | 断网返回缓存 |
| M1-06 | 实现缓存 TTL 与 `api_cache` 清理 | M1-05 | 过期后可刷新 |
| M1-07 | 准备 OpenF1 fixture（sessions/meetings/results/standings） | 无 | 测试不访问网络 |
| M1-08 | 实现 `F1Repository` 单测（成功/空/429/超时/解析异常） | M1-05 | 覆盖 5 种场景 |

### 完成标准

- 使用 fixture 可完整写入并查询一个赛季。
- 断网时 Repository 返回 `isStale=true` 的缓存。
- 请求间隔 ≥300ms，429 触发退避。
- 空结果 `{"detail":"No results found."}` 被正确识别为空，不抛异常。

---

## M2 F1 页面与首页

### 目标

完成 F1 赛历、分站详情、积分榜、首页核心模块。

### 任务

| ID | 任务 | 依赖 | 验收 |
|---|---|---|---|
| M2-01 | 赛历页：年份切换、月份分组、状态标签、下一站高亮 | M1 | 视觉与交互符合 PRD |
| M2-02 | 分站详情：动态 Tab、成绩表、排序、缺失值 | M2-01 | 无数据时有空态 |
| M2-03 | 积分榜：车手/车队切换、变化标识 | M1 | 排名与积分正确 |
| M2-04 | 首页：下一站倒计时、最近结果、快捷入口 | M2-01/03 | 倒计时每秒更新，销毁时释放 Timer |
| M2-05 | 首页数据源状态条（OpenF1） | M1 | 显示已连接/缓存/不可用 |
| M2-06 | 离线提示与下拉刷新 | M2-01 | 保留旧数据 |
| M2-07 | Widget 测试：赛历分组、空态、错误态 | M2-01/02 | 测试通过 |

### 完成标准

- 手机竖屏与桌面宽屏均无溢出。
- 表格在手机端可横向滚动，名次列固定。
- 所有缺失字段显示 `—`。
- 无网络启动时展示缓存并提示。

---

## M3 战绩 CRUD 与文件导入

### 目标

用户可手动记录比赛、导入 CSV/ACC/LMU 文件，并查看详情与圈速图。

### 任务

| ID | 任务 | 依赖 | 验收 |
|---|---|---|---|
| M3-01 | `game_sessions` / `game_laps` DAO 与 Repository | M1 | CRUD 单测通过 |
| M3-02 | 战绩列表：筛选、排序、分页 | M3-01 | 1000 条数据滚动流畅 |
| M3-03 | 新增/编辑表单与全部校验 | M3-01 | 非法输入有字段级提示 |
| M3-04 | 战绩详情：指标卡、圈速表、`fl_chart` 趋势图 | M3-01 | 无圈速时不崩溃 |
| M3-05 | CSV 导入：解析、预览、行级错误 | M3-01 | 合法行全入库 |
| M3-06 | 导入事务与去重（sourceHash） | M3-05 | 失败全回滚 |
| M3-07 | 采集 ACC 样本并实现解析器 | 样本 | 样本导入成功 |
| M3-08 | 采集 LMU/rF2 样本并实现解析器 | 样本 | 样本导入成功 |
| M3-09 | 导入结果页：成功/跳过/失败统计 | M3-05/06 | 可展开失败原因 |
| M3-10 | 单元测试：CSV、ACC、LMU、去重 | M3-05/07/08 | 全部通过 |

### 完成标准

- 手动记录重启后仍存在。
- CSV 单行错误不影响其他行。
- 同文件重复导入被识别为重复。
- 无样本时 ACC/LMU 入口仍存在，但明确提示“需使用支持的文件格式”。

---

## M4 SimHub 桥接与实时记录

### 目标

Windows 桌面端连接 PushpushBridge，自动记录 session 与圈速；其他平台优雅降级。

### 任务

| ID | 任务 | 依赖 | 验收 |
|---|---|---|---|
| M4-00 | **在真实机器上运行 SimHub，采集 AC/ACC/LMU 属性 dump** | 无 | 得到三份 `properties-dump.json` |
| M4-01 | 创建 C# 插件工程（net48，引用 SimHub SDK） | M4-00 | SimHub 可加载插件 |
| M4-02 | 实现属性诊断与 `/properties` | M4-01 | dump 文件生成 |
| M4-03 | 实现 `BridgeServer`：`/health`、`/snapshot`、`/stream` | M4-01 | `curl /health` 返回 JSON |
| M4-04 | 实现 session 聚合与事件（start/update/lap/end） | M4-03 | 跑一圈产生 `lapCompleted` |
| M4-05 | 节流、队列、端口回退、日志 | M4-03 | 60Hz 输入下 CPU 正常 |
| M4-06 | Flutter `SimHubClient`（连接、重连、解析） | M4-03 | 断线 30s 内恢复 |
| M4-07 | `SimHubRecorder`：聚合落库、去重 | M4-06 | 一场比赛只生成一条记录 |
| M4-08 | 设置页：地址、测试连接、自动记录开关 | M4-06 | 显示成功/失败原因 |
| M4-09 | `MockSimHubClient` + 回放资源 | M0 | 无 Windows 也能演示 |
| M4-10 | 非 Windows 平台降级提示 | M4-08 | 手机端不显示可用入口 |

### 完成标准

- SimHub 未启动时，战绩模块完全可用。
- 插件与 App 同时启动后，2 秒内显示“已连接”。
- 完成一场比赛后，战绩列表出现一条 `SimHub 自动记录`。
- 断开 SimHub 后状态变为“已断开”，并自动重连。
- `schemaVersion` 不匹配时拒绝连接并提示升级插件。

---

## M5 资料库、设置、打磨与发布

### 目标

补齐资料库、设置、备份、可访问性与发布构建。

### 任务

| ID | 任务 | 依赖 | 验收 |
|---|---|---|---|
| M5-01 | 资料库：车手/车队/赛道列表与搜索 | M1/M3 | 中文/英文/缩写均可搜 |
| M5-02 | 详情页与关联比赛记录 | M5-01 | 跳转正确 |
| M5-03 | 内置常见模拟赛道映射 | M5-01 | ACC/LMU 常用赛道可匹配 |
| M5-04 | 设置：缓存管理、主题、关于、非官方声明 | M2/M4 | 所有开关生效 |
| M5-05 | 数据导出 JSON 与导入恢复 | M3 | 导出后可恢复 |
| M5-06 | 清空数据（输入 DELETE 确认） | M5-05 | 只删用户数据，不删缓存 |
| M5-07 | 可访问性：语义标签、字体缩放 1.3x | 全部 | 无溢出、无截断 |
| M5-08 | 性能检查：列表、图表、启动 | 全部 | 满足 PRD 预算 |
| M5-09 | 发布构建：Windows / APK / iOS | 全部 | 构建成功 |
| M5-10 | 编写用户安装说明（含插件安装） | M5-09 | 按文档可复现 |

### 完成标准

- 全量手工回归清单通过。
- 三端构建成功。
- 关于页包含数据来源、隐私说明、非官方声明。
- 安装文档从零开始可完成：装 App → 装插件 → 连接 → 记录一场比赛。

---

## 测试矩阵

| 场景 | 类型 | 数据 |
|---|---|---|
| 赛历正常/空/断网 | Widget + 单元 | OpenF1 fixtures |
| 分站详情缺失字段 | Widget | 构造缺字段 fixture |
| 积分榜变化 | 单元 | 两站 standings |
| 表单全部校验 | Widget | 边界值 |
| CSV 合法/非法/空文件 | 单元 | CSV fixtures |
| ACC/LMU 样本 | 单元 | `samples/` 真实文件 |
| 去重与覆盖 | 单元 | 重复导入 |
| SimHub 连接/断线/重连 | 集成 | MockSimHubClient |
| 手机/桌面布局 | Widget | 多尺寸 `tester.view.physicalSize` |
| 断网启动 | 集成 | 禁用网络 + 预置缓存 |

---

## Definition of Done

一个功能只有同时满足以下条件才算完成：

- [ ] 代码已实现并通过 `flutter analyze` / `flutter test`。
- [ ] 正常、空、错误、加载四态齐全。
- [ ] 手机与桌面布局均验证。
- [ ] 缺失值显示 `—`。
- [ ] 无硬编码中文字符串散落在 Widget 内（统一放 `AppStrings`）。
- [ ] 外部请求走 Repository，UI 无直接网络调用。
- [ ] 相关单元测试或 Widget 测试存在。
- [ ] 文档中列出的验收标准逐条勾选。

---

## 风险登记

| 风险 | 概率 | 影响 | 应对 |
|---|---|---|---|
| SimHub 属性名与预期不符 | 高 | M4 返工 | 先做 M4-00 诊断，映射表配置化 |
| ACC/LMU 文件格式差异 | 高 | 导入失败 | 先采集样本；解析器容错；失败给明确提示 |
| OpenF1 限流或不可用 | 中 | F1 页面降级 | 缓存 + 退避 + 提示 |
| iOS 本地网络权限问题 | 中 | 手机连不上 | v1 手机不做自动采集，仅查看 |
| 桌面宽屏布局复杂 | 中 | 体验差 | M0 先定响应式骨架，后续只填充 |
| 范围膨胀 | 高 | 延期 | 严格执行 P0/P1/P2，P2 不进入 v1 |
| 商标与素材风险 | 中 | 上架受阻 | 非官方命名、无 Logo、注明来源 |

---

## 样本采集清单

在开始 M3/M4 前必须准备：

```text
samples/
├── acc/
│   └── 2026-11-15_monza_race.json
├── lmu/
│   └── 2026-11-15_spa_race.xml
├── csv/
│   ├── valid.csv
│   └── invalid.csv
├── openf1/
│   ├── sessions_2026.json
│   ├── meetings_2026.json
│   ├── drivers_11234.json
│   ├── result_11234.json
│   ├── championship_drivers_1279.json
│   └── championship_teams_1279.json
└── simhub/
    ├── properties-dump_acc.json
    ├── properties-dump_lmu.json
    └── stream_sample.jsonl
```

采集要求：

- 真实文件可脱敏（车手名可替换），但结构不得修改。
- 每个样本记录来源游戏版本、SimHub 版本、采集日期。
- 样本只用于解析测试，不随发布包分发。
