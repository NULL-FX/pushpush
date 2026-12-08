# pushpush

模拟赛车遥测与比赛数据分析的桌面应用（Flutter，非官方项目）。

当前版本：**1.0.0-beta**（Windows x64，Dart AOT 混淆构建）。

- **数据版块**：游戏成绩文件导入，交叉校验后统一入库，支持分段时间、速度与对手对比。
- **遥测版块**：原生 ACC / AC 实时遥测（共享内存，无需 SimHub / 插件）、实时遥测页、历史数据页、录制回放与同条件数据对比。
- **资料库**：18 条主流赛道的高清赛道图与规格（来自 51GT3，离线内置），以及蒙扎 / 勒芒 / 银石 / 斯帕四条赛道的刹车点、走线与各游戏调教建议。
- **账号**：本地邮箱注册/登录，预留多端同步接口。
- **下载站**：<https://37no0dladir0fnx5uwk.traesite.cn>（`website/` 静态落地页，提供最新 Windows 发布包）。

> 本文档是项目的**结构说明书**。项目约定：**任何代码、配置或文档改动后，都必须同步更新本 README 与 [`PROJECT_GUIDE.md`](PROJECT_GUIDE.md)**（见文末「维护约定」）。

---

## 1. 功能概览

| 模块 | 说明 |
|---|---|
| 登录 | 邮箱注册/登录（PBKDF2 哈希本地校验）；默认以游客态直接进入首页，横幅右上角提供「登录 / 注册」入口，已登录后显示账号并可进入设置 |
| 首页 | 品牌横幅（含账号入口）、我的数据摘要（场次/总圈数/车型数）、里程赛道表（按游戏展示里程/赛道/场次/圈数，数据取自数据库）、车型里程（跨游戏合并相同车型，前三名领奖台 + 品牌徽标，里程少的默认折叠）、遥测快捷入口 |
| 数据 | 场次列表 + 文件同步条 + 来源徽标（历史录制 / 文件 / 手动）、按游戏/赛道/车辆筛选、手动录入、CSV/JSON/XML 导入 |
| 数据详情 | 单圈曲线、分段时间与速度表（含理论最快圈、均值参考行）、车手参考对比（对手最快圈/均速/最高速/分段 delta） |
| 遥测 | 原生 ACC / AC 实时数据（100 Hz 采样、1 ms 时间戳；折线图面板顶部显示车速/挡位/方向盘，图中绘制车速/油门/刹车三线；四轮胎压·内中外温·磨损·刹车温与台面示意；按车辆实时世界坐标绘制赛道轨迹；圈速/油量；卡片顺序、显隐与列数可自定义）；自动保存与回放（JSONL，每局一个文件，切换赛道或场次自动新建；回放折线图默认近 15 秒放大，播放/暂停/微秒拖动/0.5x/1x/2x） |
| 资料库 | 18 条主流赛道图鉴：高清赛道图、FIA 等级、长度、落差、弯道数、位置与简介；蒙扎 / 勒芒 / 银石 / 斯帕附逐弯刹车点走线与 ACC / AC / LMU / iRacing 调教建议，以及该赛道我的场次 |
| 教程 | 原生遥测使用教程、常见问题、自动保存与历史回放说明、示例数据说明 |
| 设置 | 账号、主题、遥测状态、自动保存与「保存其他玩家遥测」开关、游戏根目录绑定与扫描、备份/清空 |

桌面窗口为**无边框**（`window_manager`），不再单独占用一行标题栏：最小化 / 最大化·还原 / 关闭按钮内嵌在顶部 banner 右上角（`core/widgets/window_controls.dart`）；品牌区与导航空白区可按住拖动窗口，双击品牌区切换最大化；窗口宽度小于 900 时改为顶部一条极简拖动条 + 紧凑窗口按钮。

---

## 1.1 视觉系统（v3.0）

- **概念**：RACE CONTROL / 赛道控制台。取计时台、仪表盘与工程师席的秩序感；比上一版更安静：去掉格子旗、斜向速度线与切角，把注意力留给数据。
- **色彩**：深色 `#08090B` 石墨底、`#13161B` 面板、`#1A1E25` 内嵌瓦片、`#262B34` 描边、`#F5F6F8` 文本、`#A9B0BB` 次要、`#FFB020` 计时琥珀、`#FF453A` 实时红、`#6AA9FF` 次要信息蓝、`#32D74B` 连接绿；浅色 `#F2F2F6` / `#FFFFFF` / `#17181C` / `#5C626C` / `#A86400`。
- **语义**：琥珀 = 计时/主操作/焦点；红 = 实时/录制/告警；绿 = 已连接；蓝 = AC / 次要信息。
- **字体**：Bahnschrift 用于数字与标题，Segoe UI 用于界面与正文；桌面正文 13–15px，最小 10px。
- **卡片三级**：Board（20px 圆角主板块）/ Panel（16px 标准面板）/ Tile（12px 内嵌瓦片）；统一 1px 描边，层级靠底色与留白，不叠阴影。
- **签名元素**：三段式计时线（琥珀 / 白 / 红），只出现在顶部与章节标题下。
- **动效**：入场淡入上移 300ms、数字累加、图表游标；尊重系统减少动态效果。
- **可访问性**：正文与次要文字对比度 ≥ 4.5:1；键盘焦点环；浅/深色同步。

## 2. 技术栈

| 层面 | 选型 |
|---|---|
| UI | Flutter 3.x（Material 3）、黑红赛车视觉主题 |
| 状态管理 | Riverpod（`NotifierProvider` / `FutureProvider` / `Provider`） |
| 路由 | go_router（`ShellRoute` + `redirect` 登录守卫） |
| 本地数据库 | drift + sqlite3_flutter_libs（schemaVersion = 4） |
| 实时数据 | dart:ffi 读取 ACC / AC 共享内存（`Local\acpmf_physics` / `acpmf_graphics` / `acpmf_static`） |
| 其它 | crypto（PBKDF2）、xml、csv、file_picker、fl_chart、shared_preferences、uuid、window_manager |

---

## 3. 仓库结构

```
pushpush/
├── PROJECT_GUIDE.md            # 项目阅读入口：现状、约束、变更记录（v3.2）
├── README.md                   # 本文档：结构与内容说明（每次改动后更新）
├── spec.md / tasks.md          # 早期规格与任务清单
├── app/                        # Flutter 应用
│   ├── lib/
│   ├── test/                   # 单元测试 + Widget 测试
│   ├── assets/                # images/logo.png、brand_logos/、track_maps/
│   └── pubspec.yaml
├── scripts/
│   └── package-windows.ps1     # Windows Release 混淆构建与打包（仅运行文件）
├── docs/spec/                  # 规格归档：产品、架构、数据模型、集成、实现计划
├── samples/csv/                # 导入器样例数据（有效/缺列）
├── release/                    # 打包产物 pushpush-<version>-win-x64.zip（混淆构建）
└── .trae/documents/            # 已批准的实施方案（数据融合与账号体系）
```

### 3.1 `app/lib` 分层

```
lib/
├── main.dart                   # 入口：初始化 window_manager、无边框窗口、ProviderScope
├── app.dart                    # MaterialApp.router
├── core/                       # 跨业务基础设施
│   ├── config/                 # 全局常量（应用名、导入大小上限）
│   ├── db/                     # drift 数据库、表定义、DAO（garage / library / settings）
│   ├── network/                # 网络异常类型（文件导入等复用）
│   ├── router/                 # go_router 路由表与登录守卫
│   ├── strings/                # UI 文案常量（AppStrings）
│   ├── sync/                   # SyncService（多端同步预留，当前 Noop）
│   ├── theme/                  # 主题与配色
│   ├── utils/                  # 格式化（圈速/分段/速度/里程）、日志
│   └── widgets/                # 窗口按钮、背景、Logo、响应式脚手架、Reveal、状态标签等
├── features/                   # 按业务切分，内部再分 data / domain / presentation
│   ├── auth/                   # 本地邮箱账号：PBKDF2、仓库、登录页、AuthNotifier
│   ├── garage/                 # 模拟赛车数据（核心）
│   │   ├── data/import/        # CSV / AC JSON / ACC JSON / LMU XML 解析、本地扫描、CM 统计、交叉校验
│   │   ├── domain/             # 实体、仓库接口
│   │   └── presentation/       # 列表 / 详情 / 表单 / 导入 + 分段表、车手对比
│   ├── telemetry/              # 原生 ACC/AC 遥测
│   │   ├── domain/             # 遥测帧 / 状态 / 圈次索引 / 卡片布局实体、TelemetrySource 接口
│   │   ├── data/sources/       # 共享内存 FFI、纯字节解码器、ACC/AC 轮询源（10ms）
│   │   ├── data/recording/     # JSONL 录制器、录制目录与历史列表
│   │   └── presentation/       # 实时页 / 历史页 / 对比页 / 回放页 / 仪表盘 / 图表 / 时间条 / providers
│   ├── home/                   # 首页与里程赛道表
│   ├── library/                # 赛道图鉴/攻略静态数据 + 资料库页面
│   ├── settings/               # 设置页与仓库
│   └── help/                   # 教程页
└── shared/models/              # AppSettings 等跨模块模型
```

分层规则：`presentation` 只依赖 `domain` 接口与 Riverpod Provider；`data` 实现仓库；`core` 不反向依赖 `features`。

---

## 4. 数据版块（核心流程）

### 4.1 数据来源

| 来源 | 标识 | 内容 |
|---|---|---|
| 旧版 SimHub 录制（兼容） | `simhub` | 历史遗留的逐圈成绩、分段、速度数据；v2.24 起不再新增，仅保留展示 |
| 旧版 SimHub 历史库（兼容） | `simhub_datastore` | 旧版从 `SimHub\PluginsData\<游戏>\DataStore.db` 导入的历史场次；不再读取，仅保留旧数据 |
| Content Manager 统计 | `ac_cm` | `%LOCALAPPDATA%\AcTools Content Manager\Progress\Profile (Sessions).data`（JSON Lines）：AC 每场真实里程 `Distance`（米）、最高速、时长。**AC 里程的权威来源**：游戏 `out/race_out.json` 只保留最后一场，旧版 SimHub 历史库会定期清理 |
| ACC 成绩文件 | `acc_json` | `Results/*.json`：圈速、分段、对手 leaderboard |
| AC 成绩文件 | `ac_json` | 单圈/多圈成绩 |
| LMU 成绩文件 | `lmu_xml` | 场次与圈速 |
| CSV | `csv` | 通用表格导入 |
| 手动录入 | 手动 | 表单填写 |

首页「里程赛道表」不再逐文件扫描，而是统一读取数据库聚合结果（上述来源已入库并交叉去重），因此历史场次不会因原始文件被覆盖而丢失。每个游戏下方会标注 `历史录制 x 场 · 成绩文件 y 场 · CM 统计 z 场`，可直接确认各来源数据都已计入。

本地成绩**始终自动扫描各游戏默认目录**，无需手动绑定：

| 游戏 | 默认目录 |
|---|---|
| AC | `文档\Assetto Corsa\out` |
| ACC | `文档\Assetto Corsa Competizione\Results` |
| LMU | `<Steam>\steamapps\common\Le Mans Ultimate\UserData\Log\Results` |

文档目录通过注册表 `Personal` 解析（兼容重定向到 `D:\文档` 等）。用户额外绑定的根目录只在默认目录未覆盖时补充扫描，避免重复解析；同步结束后会写入 `app.log`（扫描条数、各游戏文件数、CM 场次、历史录制条数、入库结果）。

AC 另外自动读取 Content Manager 的 `%LOCALAPPDATA%\AcTools Content Manager\Progress\Profile (Sessions).data`（无需绑定），这是 AC 唯一保留全部历史的本地统计文件。

### 4.2 交叉校验（`SessionMatcher` + `importVerified`）

- 同场次判定：**游戏相同 + 赛道名归一化后互相包含 + 场次类型相同 + 开始时间差 ≤ 10 分钟**。
- 去重：同 `sourceHash` 直接跳过；命中同场次时，**文件成绩覆盖历史录制**（计为 `merged`），其余情况跳过。
- CM 统计（`ac_cm`）特殊处理：CM 每条记录都是独立场次（同一赛道 10 分钟内重开的多次练习也分别计入），**不参与上面的通用同场次匹配**；仅当 15 分钟内存在同赛道且尚无真实里程的非 CM 行时，才把 `Distance` 补写到该行（避免与 `ac_json` 重复计数）。CM 可用时会清理 AC 的旧版 `simhub_datastore` 行并跳过其导入，两者记录的是同一批 AC 场次。
- 结果汇总 `ImportResult{scanned, inserted, merged, skipped, failed}`，在数据页顶部同步条展示。

### 4.3 详情页展示
- 摘要：最快圈、理论最快圈（最佳分段之和）、最高速度、平均速度、赛道长度。
- 「分段时间与速度」：每圈 S1/S2/S3、单圈、最高速、平均速；附加「理论」「均值」参考行。
- 「车手参考」：选择对手车手，对比最快圈 / 均速 / 最高速 / 分段 delta 并给出建议。
- 平均速度优先用采样值，缺失时按 `赛道长度 / 单圈时间` 换算。

### 4.4 车辆维度

| 游戏 | 车辆字段来源 |
|---|---|
| AC | 成绩文件的车型 ID（如 `cadillac_formula1_mac_26`），统一下划线转空格并首字母大写 |
| ACC | 优先 `carName` → `车队 #车号`（如 `GSM #29`）→ `车型 #carModel`；玩家车按 `playerId`（AI 为 `0`，真人多为 Steam ID）识别，其次按 `account.json` 的玩家名匹配 |
| LMU | 结果 XML 的 `<CarType>` / `<VehName>` |

ACC 成绩文件不含赛道名，导入时用 `Config/menuSettings.json` 的 `globalSeasonTrackName`（当前赛季赛道）兜底；玩家最佳圈只取自己的 `timing.bestLap`/圈速，不再把全场最快圈算到玩家头上。同一份成绩在解析规则更新后会按 `sourceHash` 就地刷新（赛道/车名/圈数/最快圈），无需清库重导。

数据页筛选条新增「全部车辆」下拉，选项来自数据库中已出现过的车辆（`knownCars()`），列表项与详情页同时展示车名。

### 4.5 里程统计规则

- 单场里程优先取真实里程 `distance_m`（Content Manager 的 `Distance`）；缺失时按 `圈数 × 赛道长度` 估算，圈数优先取场次 `lapCount`，再缺失时用 `game_laps` 的实际条数兜底。
- 赛道长度取值顺序：场次入库的 `trackLengthM` → 内置赛道长度表（含 AC/ACC/LMU 常用赛道别名）→ `平均速度 × 单圈时间` 估算 → `最高速度 × 0.62` 估算。
- 仍无法确定长度的场次计入 `unknownTracks`，不影响其余赛道里程。
- 实测本机 AC：CM 统计 258 场 / 9,705.2 km（完整覆盖 2026-08 至 2026-11），与 CM 文件逐条合计一致；此前仅统计到约 1.8 千公里。

### 4.6 车型里程

- 首页「车型里程」按车型汇总 `distance_m`（缺失时按圈数估算），并按里程从高到低排列。
- 跨游戏合并：车型名归一化（忽略大小写、空格与标点）后相同，或短名被长名包含（如 `Ferrari 488 Gt3` 与 `Ferrari 488 GT3 Evo`）时视为同一车型，行内用 AC / ACC / LMU 标签标明来源。
- 默认展示里程最高的 5 个车型，其余折叠在「展开剩余 N 个车型」按钮内；首页顶部「我的数据」不再展示最快圈，改为车型数量。
- 品牌徽标：**内置品牌 logo 资源**（`assets/brand_logos/*.png`，白色透明底，直接随程序分发：Cadillac / McLaren / Ferrari / Porsche / BMW / Mercedes-AMG / Audi / Aston Martin / Corvette（雪佛兰）/ Lamborghini / Ford / Peugeot / Toyota / Xiaomi），显示在品牌色圆角徽章上，无白边；无内置资源的品牌（Lexus / Ginetta / Oreca / Duqueine / ADESS / Lynk & Co / Geely / Li Auto / Yangwang / Lotus / Alpine / Isotta）回退品牌色 + 缩写。
- LMU 车型匹配：`car_brand_catalog.dart` 内置全部 LMU 车型 → 品牌映射（LMGT3 / LMP2 / Hypercar），并按车型名关键词兜底匹配，直接调用内置 logo，不依赖 LMU 打包资源。
- 里程前三名以领奖台形式展示（2 - 1 - 3 布局，金/银/铜奖牌色描边与高低底座），并**读取车辆缩览图** `content\cars\<carId>\skins\<皮肤>\preview.jpg`；缩览图按等比完整显示（`BoxFit.contain`），缺失时回退品牌徽标或品牌色占位缩略图。
- 领奖台与排行榜均展示游戏来源标签（AC / ACC / LMU），跨游戏合并的车型会同时标注多个来源。
- ACC 与 LMU 的车辆资源打包在 `.pak` / `.mas` 内（压缩归档，无独立图片文件），无法直接读取缩览图，使用「品牌色卡片 + 内置品牌 logo」占位缩略图。
- 数据来自 `garageCarMileageProvider`（`aggregateCarMileage`），与里程赛道表共用同一份数据库聚合结果。

---

## 5. 原生遥测（ACC / AC）

- 数据来源：Windows 下通过 `dart:ffi` + Win32 API 直接读取 ACC / AC 共享内存（`Local\acpmf_physics`、`Local\acpmf_graphics`、`Local\acpmf_static`），**无需安装 SimHub 或任何插件**。
- 使用方式：启动 ACC 或 AC 并进入赛道后自动读取；以 **10 ms（100 Hz）** 轮询，帧时间戳精度 **1 ms**，`packetId` 变化才产出新帧；未检测到游戏时显示「未检测到游戏」并定时自动重试，不弹错误对话框。
- 游戏识别：通过静态页版本字符串（`acVersion` / `smVersion`）区分 ACC（`1.8.x` / `1.9.x`）与 AC（`1.7.x` / `1.16.x`），两者使用同一套物理偏移（刹车温度 348、离合 364、胎内/中/外温 368/384/400）；赛道、车型与场次类型每帧刷新，切换到新赛道 / 新车型时即时更新。
- 模块位置：`app/lib/features/telemetry/`（`domain` / `data` / `presentation`）；数据源接口 `TelemetrySource`，实时源 `AccTelemetrySource`。
- 页面拆分：`/telemetry` 为实时遥测（实时图表、仪表盘、录制）；`/telemetry/history` 为历史数据（录制列表、回放、删除、对比）；两页顶部用「实时遥测 / 历史数据」分段按钮切换。
- 仪表与图表：折线图面板顶部集成车速（km/h）、挡位与方向盘指示，车速右侧显示本圈均速与本圈最高速（截至当前时间点），图中只绘制油门、刹车两条曲线并显示 3 位小数时间轴；挡位按共享内存原始编码转换为 `R / N / 1…`；卡片拆分为场次、圈速、转速、踏板、方向盘、G 值、胎压、胎温、磨损剩余与刹车温度、油量、赛道位置，长按任意卡片可直接拖动排序，显隐与列数在「布局」中设置并持久化；G 值纵向以加速为正、制动为负；轮胎磨损显示剩余寿命（1 - 磨损值）并标注「剩余」；胎温卡片含内 / 中 / 外三列温度与轮胎台面示意；「赛道位置」根据记录的车辆世界坐标（`carCoordinates`）整合赛道轮廓，仅在轮廓上叠加实时位置与圈进度，不绘制行驶轨迹，也不依赖资料库赛道图（资料库未收录的赛道同样可用）；进维修区 / 一键回 P、坐标缺失或位置跳变（> 80 m）处会断开轮廓，不会画出穿越赛道的连线，历史回放按当前圈的位置采样生成；实时页状态推送按 25 Hz（40 ms）节流，游戏运行中页面仍可滚动与切换。
- 悬浮遥测：每张卡片标题右侧的图钉会为该指标创建一个**独立置顶窗口**，每种数据一个窗口，可拖到屏幕任意位置（不受主窗口边界限制）。窗口沿用软件内深色面板、强调色与等宽数字，数值、进度条、方向盘位置与 G 点带 160–280ms 补间动画与轻微入场动效，并在系统开启「减少动态效果」时自动关闭动画。悬浮窗不进入任务栏，主软件可正常最小化到任务栏而悬浮窗继续显示；关闭悬浮窗会自动取消对应图钉，主程序退出时悬浮窗自动结束，启动时按已保存图钉恢复。每个悬浮窗是独立进程，选中较多卡片时内存占用会相应增加。
- 自动保存：默认开启，检测到实时数据后先写入临时文件，**本局结束（离开游戏、切换赛道 / 车型 / 场次）时才合并保存为一个 JSONL 文件**；录制期间不会出现在历史列表。赛道、车型或场次变化会分别成局。可在设置中关闭后改用手动开始 / 停止录制，手动停止同样立即保存本局。设置页另有「保存其他玩家的遥测」开关（默认关闭）：关闭时只录制图形页状态为实时（2）的本机驾驶数据，开启后回放 / 观战（1）其他玩家的画面也会录制。为避免菜单、回放、暂停产生的无意义文件，只有游戏已识别、图形页状态符合、赛道 / 车型 / 场次齐备且连续 10 帧稳定后才开始录制，且录制至少 3 帧、最高车速 ≥5 km/h 才落盘，否则直接删除临时文件；历史列表也会自动清理单帧遗留文件。文件写入 `getApplicationSupportDirectory()/telemetry/records`（Windows 即 `%APPDATA%` 下应用支持目录的 `telemetry/records`），文件名格式 `telemetry-yyyyMMdd-HHmmss.jsonl`（重名时追加 `-1`、`-2`）。
- JSONL 结构：首行 `header`（版本、开始时间、游戏、赛道、车型、场次类型、采样间隔），随后每帧一行 `frame`（相对开始时间的 `t` 与全部遥测字段），本局结束时追加 `end` 尾行并生成正式文件；异常退出留下的 `.pending` 临时文件会在下次开局前清理。
- 历史与回放：历史列表展示游戏、时间、赛道/车型/场次、时长与大小；支持按游戏、赛道、车型、场次筛选并一键清除，工具栏可进入多选模式，勾选非示例录制后批量删除（示例数据锁定，避免误删后重建）。首次加载会自动生成约 2 分钟、2 圈的示例录制（文件名 `sample-*`，标题旁标「示例」）。回放页同样提供「布局」入口，与实时页共用卡片配置；时间条置顶且高度更低，按圈号变化在每圈开始处绘制竖线与圈号，支持播放/暂停、微秒精度拖动、0.5x/1x/2x 倍速，时间显示 `mm:ss.SSS`；折线图默认显示以播放位置为中心的 **近 15 秒**放大窗口（横轴使用固定时间窗口并以整段录制首帧为基准，播放时游标不抖动、窗口内曲线正常显示），可用「总览」按钮切换为当前圈完整曲线。
- 数据对比：历史页「对比」先选数据 A，数据 B 可以再次选择 A（同一录制的不同圈），也可以选择与 A **同游戏、同赛道、同车型** 的其他录制；单条录制也能直接对比其圈次。对比页可分别选择圈次（同文件时默认自动选另一圈），按各圈起点对齐，叠加速度 / 油门 / 刹车曲线，显示圈速、均速、最高速、B-A 圈速差，并可拖动游标读取同一时刻双方读数与差值，支持一键交换 A/B；两侧选中同一圈时会提示曲线重合。对比页另含 A/B 赛道位置图（按所选圈位置生成的赛道轮廓 + 游标时刻实时位置），以及游标时刻的时速、转速、档位、油门、刹车读数；圈速按圈起止时间计算，避免圈末帧跨圈导致误显示为 0:00.009。
- 旧数据库中的 `source='simhub'` / `'simhub_datastore'` 历史数据保留兼容，UI 统一显示为「历史录制」；新遥测录制只写 JSONL，不写入 garage 场次表。

---

## 6. 数据库（drift，schemaVersion = 4）

| 表 | 用途 |
|---|---|
| `game_sessions` | 场次：游戏、赛道、车型、类型、时间、最快/平均圈、正赛均速、赛道长度、真实里程 `distance_m` 等 |
| `game_laps` | 圈速：单圈、S1~S3、最高速/平均速、各分段最高速 |
| `session_participants` | 多人比赛车手数据：名次、最快圈、均速、最高速、分段 |
| `library_tracks` | 赛道资料库缓存 |
| `app_settings` | 应用设置（含 `gameRoots`、`autoSaveTelemetry`） |
| `sync_outbox` | 多端同步待发送队列（预留） |
| `local_accounts` | 本地账号：邮箱、密码哈希、盐、昵称、时间戳 |

迁移：`onUpgrade` 从 v1 通过 `addColumn` + `createTable` 平滑升级（v2 速度字段与车手表、v3 `game_sessions.distance_m`、v4 删除已下线的 F1 缓存表与 `library_drivers` / `library_teams` / `api_cache`）。

---

## 7. 路由

| 路径 | 页面 |
|---|---|
| `/login` | 登录/注册 |
| `/` | 首页 |
| `/garage` | 数据列表 |
| `/garage/new`、`/garage/import`、`/garage/:id` | 手动录入 / 导入 / 场次详情 |
| `/telemetry` | 实时遥测页（实时仪表 + 录制） |
| `/telemetry/history` | 历史数据页（录制列表 + 回放 + 对比入口） |
| `/telemetry/replay/:name` | 遥测回放页（`:name` 为 JSONL 文件名） |
| `/telemetry/compare/:first/:second` | 遥测对比页（两个 JSONL 文件名） |
| `/library`、`/library/track/:name` | 资料库 / 赛道攻略 |
| `/help`、`/settings` | 教程 / 设置 |

应用默认以游客态启动（`initialLocation: '/'`），未登录也能直接使用全部本地功能；已登录用户访问 `/login` 会自动回到首页。登录入口位于首页品牌横幅右上角（未登录显示「登录 / 注册」，已登录显示账号并可进入设置）。

---

## 8. 构建与运行

本机 Flutter SDK 位于 `.tools\flutter`（未安装 git，直接调用 `flutter.bat`）：

```powershell
# 依赖
d:\major\pushpush\.tools\flutter\bin\flutter.bat pub get          # 在 app/ 下

# 调试运行（Windows）
d:\major\pushpush\.tools\flutter\bin\flutter.bat run -d windows

# 静态分析 / 单元测试
d:\major\pushpush\.tools\flutter\bin\flutter.bat analyze --no-fatal-infos --no-fatal-warnings
d:\major\pushpush\.tools\flutter\bin\flutter.bat test

# drift 代码生成（dart.bat 依赖 git，改用 dart.exe）
d:\major\pushpush\.tools\flutter\bin\cache\dart-sdk\bin\dart.exe run build_runner build

# 构建并打包 Windows（AOT 混淆，输出 release/pushpush-<version>-win-x64.zip）
powershell -ExecutionPolicy Bypass -File scripts\package-windows.ps1

# 仅打包、跳过重新构建
powershell -ExecutionPolicy Bypass -File scripts\package-windows.ps1 -SkipBuild
```

发布包只包含运行所需的 `pushpush.exe`、DLL 与 `data/` 目录，不含任何游戏插件、源码、测试、文档或调试符号；实时遥测由应用自身通过共享内存读取。

程序防逆向：发布构建使用 `flutter build windows --release --obfuscate --split-debug-info=build\symbols`，Dart AOT 代码中的类名、函数名等标识符会被重命名，符号文件只保留在本地 `app/build/symbols`（`app.windows-x64.symbols`），禁止随包发布；发布包不含 PDB、符号、源码与文档。压缩包本身不设密码——压缩包密码只保护传输，无法阻止逆向。

如需商业级加壳、授权校验或反调试，需要接入 VMProtect / Themida / Enigma 等方案并对 Flutter 引擎做兼容验证，属于当前工程之外的可选加固。当前版本为 `1.0.0-beta`。

### 8.1 工程与安全约定

- **主线程不阻塞**：Release 日志通过常驻 `IOSink` 异步追加，不再逐条同步写盘；设置保存合并为一次数据库事务。
- **重绘收敛**：折线图、仪表盘、轮胎与赛道图等高频 `CustomPaint` 均包在 `RepaintBoundary` 内；主题 `ThemeData` 构建一次后复用。
- **动效可关闭**：所有循环或入场动画均检查 `MediaQuery.disableAnimations`，系统开启「减少动态效果」时停止常驻 ticker。
- **账号密码**：PBKDF2 在后台 isolate 计算，哈希比较使用恒定时间实现；密码长度限制 128 位，登录输入框关闭自动更正与联想。
- **输入边界**：遥测录制文件名必须位于录制目录且以 `.jsonl` 结尾；本地成绩导入、设置备份恢复均限制文件大小。
- **发布保护**：AOT 混淆 + 符号外置；打包脚本按白名单收集运行文件，并在压缩后再次校验，确保发布包内没有 README、项目文档、源码、PDB 或符号文件。
- **状态一致性**：遥测连接状态徽章由 `telemetry/presentation/widgets/telemetry_status_chip.dart` 统一提供图标与语义色，各页面不再各自定义。

### 8.2 测试清单（`app/test`）

| 文件 | 覆盖 |
|---|---|
| `unit/formatters_test.dart` | 圈速/时间/里程格式化 |
| `unit/telemetry_decoder_test.dart` | ACC/AC 共享内存字节解码、静态页布局识别、无效圈速处理 |
| `unit/telemetry_record_test.dart` | JSONL 录制、列表元信息、加载时间轴、无 end 行、删除、无意义空录制自动删除 |
| `unit/telemetry_record_filter_test.dart` | 历史录制按游戏 / 赛道 / 车型 / 场次筛选与清空条件 |
| `unit/app_settings_test.dart` | 保存其他玩家遥测开关、悬浮卡片设置与 copyWith |
| `unit/telemetry_replay_engine_test.dart` | 回放 seek、播放推进、倍速、末尾暂停与二分索引 |
| `unit/csv_parser_test.dart`、`file_parsers_test.dart` | CSV / AC / ACC / LMU 解析 |
| `unit/local_game_scanner_test.dart` | 本地成绩目录扫描 |
| `unit/session_matcher_test.dart` | 赛道归一化、同场判定、来源优先级 |
| `unit/content_manager_reader_test.dart` | Content Manager `Profile (Sessions).data`（JSON Lines）解析与非法记录过滤 |
| `unit/entities_test.dart` | 实体字段、默认值与派生计算 |
| `unit/auth_password_test.dart` | 盐、哈希一致性与密码校验 |
| `unit/track_guides_test.dart` | 四条赛道攻略完整性与别名匹配 |
| `unit/track_profiles_test.dart` | 18 条赛道图鉴完整性、赛道图资源与别名匹配 |
| `widget/telemetry_dashboard_test.dart` | 遥测仪表盘渲染（车速/挡位/本圈速度/踏板三柱/胎压/内外中温/剩余寿命/刹车温/赛道地图/圈速/油量）、卡片显隐与空状态、卡片图钉 |
| `widget/telemetry_overlay_card_test.dart` | 独立悬浮窗的转速/圈速/踏板/胎温读数与全部卡片尺寸不溢出 |
| `unit/telemetry_overlay_args_test.dart` | 悬浮窗启动参数、窗口尺寸与多窗口排布 |
| `widget/route_switcher_test.dart` | 切页先卸载旧页面 |

---

## 9. 文档索引

| 文档 | 内容 |
|---|---|
| [`PROJECT_GUIDE.md`](PROJECT_GUIDE.md) | 项目阅读入口：约束、架构规则、进度、变更记录（当前 v3.2） |
| [`docs/spec/01-product-spec.md`](docs/spec/01-product-spec.md) | 产品规格 |
| [`docs/spec/02-architecture.md`](docs/spec/02-architecture.md) | 架构与云同步预留 |
| [`docs/spec/03-data-model.md`](docs/spec/03-data-model.md) | 数据模型 |
| [`docs/spec/04-integrations.md`](docs/spec/04-integrations.md) | 文件导入（早期规格含 SimHub，已由原生遥测替代） |
| [`.trae/documents/pushpush-数据融合与账号体系.md`](.trae/documents/pushpush-数据融合与账号体系.md) | 已批准实施方案（P1–P7） |

---

## 10. 维护约定

1. **每次改动后必须更新本 README**：新增/删除文件或目录、路由、表结构、协议字段、页面功能、构建命令、测试清单，都要同步到对应章节。
2. 同时在 [`PROJECT_GUIDE.md`](PROJECT_GUIDE.md) 第 12 节更新进度、第 13 节追加变更记录。
3. 数据库 schema 变更必须提升 `schemaVersion` 并提供 `onUpgrade` 迁移，禁止删库。
4. 提交前至少执行 `flutter analyze` 与 `flutter test`。
