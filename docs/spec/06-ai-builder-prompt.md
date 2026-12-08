# 06 AI 执行提示词

> 用法：把本文件与 00–05 文档一起交给 AI 编码助手。先发送「总提示词」，然后按里程碑逐个发送阶段提示词。**不要一次让它生成完整项目。**

---

## 1. 总提示词（先发送）

```text
你是一名资深 Flutter 工程师，擅长离线优先应用、数据建模和桌面/移动响应式 UI。

请根据同目录下的执行文档，从零实现 pushpush：
- 00-README.md：项目边界与决策
- 01-product-spec.md：功能与页面要求
- 02-architecture.md：技术架构与目录结构
- 03-data-model.md：数据库与 JSON 协议
- 04-integrations.md：OpenF1、SimHub 桥接、文件导入
- 05-implementation-plan.md：里程碑与验收标准
- 06-ai-builder-prompt.md：本文件

硬性要求：
1. 严格按 M0 → M1 → M2 → M3 → M4 → M5 顺序实施；我每次只让你做一个里程碑。
2. 使用 Flutter stable 3.50.x、Riverpod、Drift、dio、go_router、fl_chart。
3. 目标平台：Windows、Android、iOS。SimHub 自动采集仅在 Windows 生效，其他平台必须优雅降级。
4. 所有外部数据通过 Repository 访问，UI 层禁止直接发 HTTP 或打开 WebSocket。
5. 缺失值显示 "—"，禁止显示 0、null、NaN。
6. 不要生成占位图片，图标使用 Material Icons。
7. 不要臆造 SimHub 属性名或 ACC/LMU 文件字段；没有样本时先实现容错框架并明确标注待验证。
8. 每个里程碑结束必须运行并报告：flutter analyze、flutter test。
9. 不要为了"跑通"而删除测试、吞异常、写死假数据到生产路径。
10. 任何偏离文档的决定，先说明理由并等待我确认。

工作方式：
- 先输出本阶段的文件清单与实现顺序。
- 再逐个文件写入代码，不要只给片段。
- 最后输出验收报告：已完成项、未完成项、测试结果、风险、下一阶段建议。
- 如果缺少必要信息（如样本文件），明确列出需要我提供什么，不要自行猜测。

现在先不要写代码。请先复述你对项目的理解，并列出 M0 的实施清单，等我确认后再开始。
```

---

## 2. M0 阶段提示词

```text
开始执行 M0：工程初始化与设计系统。

请完成：
1. 创建 Flutter 工程（Windows / Android / iOS），包名 com.pushpush.app。
2. 配置 pubspec 依赖、assets、analysis_options。
3. 实现 AppTheme（深色优先 + 浅色）、ResponsiveScaffold（BottomNavigationBar / 桌面顶部赛车风 banner）。
4. 配置 go_router，建立首页、F1、战绩、资料库、设置占位页。
5. 建立 test/ 与 integration_test/ 基线。
6. 配置 Android INTERNET 权限、iOS 本地网络描述。
7. 建立 assets/mock/ 目录结构与占位资源说明。

验收：
- flutter analyze 0 error
- flutter test 通过
- 手机与桌面导航可切换
- 主题切换生效

完成后输出：
- 目录树
- 关键文件说明
- analyze/test 原始结果
- 下一阶段 M1 的计划
```

---

## 3. M1 阶段提示词

```text
开始执行 M1：数据层与 F1 缓存。

请严格按 03-data-model.md 建表，按 04-integrations.md 实现 OpenF1 客户端。

必须实现：
1. Drift 表与 AppDatabase（schemaVersion=1）。
2. DAO：meetings、sessions、results、standings、api_cache。
3. Dio 客户端、串行限流（≥300ms）、指数退避、统一异常。
4. OpenF1Api：sessions、meetings、drivers、session_result、starting_grid、championship_drivers、championship_teams。
5. F1RepositoryImpl：聚合、缓存 TTL、断网降级、空结果处理。
6. fixtures 与单元测试：成功、空、429、超时、解析异常。
7. 处理 {"detail":"No results found."} 这种空数据形态。

禁止：
- 在 UI 里发请求。
- 用假数据替代真实解析。
- 测试访问真实网络。

验收：
- flutter analyze / flutter test
- 断网返回 isStale=true 的缓存
- 429 触发退避且不崩溃

完成后输出验收报告。
```

---

## 4. M2 阶段提示词

```text
开始执行 M2：F1 页面与首页。

请实现：
1. 赛历页：年份切换、月份分组、状态标签、下一站高亮。
2. 分站详情：按实际 session 动态生成 Tab、成绩表、排序、DNF/DSQ 标签。
3. 积分榜：车手/车队切换、名次变化。
4. 首页：下一站倒计时、最近结果、快捷入口、数据源状态。
5. 离线提示、下拉刷新、四态（加载/成功/空/错误）。
6. Widget 测试。

约束：
- 表格手机端横向滚动，名次列固定。
- 缺失值 "—"。
- 倒计时要释放 Timer。
- 断网时展示缓存并提示。

验收后输出报告。
```

---

## 5. M3 阶段提示词

```text
开始执行 M3：战绩 CRUD 与文件导入。

请实现：
1. game_sessions / game_laps DAO 与 GarageRepository。
2. 战绩列表：筛选、排序、分页。
3. 新增/编辑表单与全部校验。
4. 战绩详情、圈速表、fl_chart 趋势图。
5. CSV 导入：预览、行级错误、事务、去重。
6. ACC / LMU 解析器框架：先容错，再根据我提供的 samples/ 真实样本完善。
7. 导入结果页。

约束：
- 单文件 ≤20MB。
- 解析失败不得写入部分脏数据。
- 没有真实样本时，不要编造字段；明确标注待验证。
- 测试使用 fixtures，不访问网络。

验收后输出报告，并列出还需要我提供哪些样本。
```

---

## 6. M4 阶段提示词

```text
开始执行 M4：SimHub 桥接与实时记录。

先确认：我已经提供 samples/simhub/properties-dump_*.json；如果没有，请先只实现 Mock 与客户端框架，不要猜属性名。

请实现：
1. C# SimHub 插件（net48）：IPlugin、DataUpdated 订阅、GetPropertyValue 封装。
2. 属性诊断：/properties 与 properties-dump.json。
3. 本地服务：/health、/snapshot、/stream；默认绑定 127.0.0.1:8777，端口回退。
4. 事件聚合：sessionStart / sessionUpdate / lapCompleted / sessionEnd。
5. 节流 2Hz、队列上限、日志。
6. Flutter SimHubClient：连接、重连、解析、schemaVersion 校验。
7. SimHubRecorder：聚合并落库，避免重复 session。
8. 设置页与连接测试；非 Windows 平台降级提示。
9. MockSimHubClient + stream_sample.jsonl 回放。

验收：
- SimHub 未启动时战绩模块可用。
- 连接后 2 秒内显示已连接。
- 跑一圈产生 lapCompleted 并落库。
- 断线自动重连。

完成后输出插件安装步骤与验收报告。
```

---

## 7. M5 阶段提示词

```text
开始执行 M5：资料库、设置、打磨与发布。

请实现：
1. 资料库：车手/车队/赛道列表、搜索、详情、关联记录。
2. 常见模拟赛道映射。
3. 设置：缓存管理、主题、SimHub、关于、非官方声明。
4. 数据导出/恢复 JSON、清空数据（输入 DELETE）。
5. 可访问性、字体缩放、性能检查。
6. Windows/APK/iOS 构建与安装说明。

验收：
- 全量手工回归清单。
- flutter analyze / flutter test。
- 三端构建成功。

完成后输出最终交付说明与已知限制。
```

---

## 8. 验收报告模板

要求 AI 每次阶段结束时按此格式输出：

```markdown
## 阶段：Mx

### 已完成
- ...

### 未完成 / 阻塞
- ...（说明原因与需要我提供的内容）

### 测试结果
- flutter analyze: ...
- flutter test: ...（通过数/失败数）

### 关键决策
- ...

### 风险
- ...

### 下一阶段计划
- ...
```

---

## 9. 常见偏差与纠正提示词

当 AI 出现以下行为时，直接发送对应纠正语句：

**开始臆造字段时：**

```text
停止猜测。没有 samples/ 真实样本前，不要写死 SimHub 属性名或 ACC/LMU 字段。请改为可配置映射 + 容错解析，并列出需要我采集的样本。
```

**在 UI 里直接请求时：**

```text
把网络请求移到 Repository/DataSource 层，UI 只能通过 Provider 读取状态。请重构后再继续。
```

**用假数据冒充功能时：**

```text
不要把 mock 数据接到生产路径。Mock 只能用于测试和显式的"演示模式"，必须在设置页可见并可关闭。
```

**一次生成过多时：**

```text
停止。只完成当前里程碑，运行 flutter analyze 和 flutter test，输出验收报告后再继续。
```

**测试失败却跳过时：**

```text
不要删除或跳过失败测试。请定位根因、修复实现，或说明测试本身哪里不符合文档。
```

---

## 10. 交付前最终检查提示词

```text
请对当前仓库做一次交付前审计，逐项输出 PASS/FAIL：
1. flutter analyze 0 error。
2. flutter test 全部通过。
3. 四个主模块 + 设置均可访问。
4. 缺失值显示 "—"。
5. 断网启动可读缓存。
6. SimHub 断开不影响本地功能。
7. 手机/桌面布局无溢出。
8. 数据库 migration 存在。
9. 无官方 Logo/素材。
10. 关于页包含数据来源、隐私、非官方声明。
11. 安装文档可从零复现。
12. 无 TODO 占位功能出现在 P0 路径。
```
