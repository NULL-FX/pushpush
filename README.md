<p align="center">
  <img src="docs/screenshots/logo-160.png" width="104" alt="pushpush logo">
</p>

<h1 align="center">pushpush</h1>

<p align="center"><b>把每一圈，读成数据。</b><br>
直接从 ACC / AC 的共享内存读取 100 Hz 实时遥测，把每一局自动录成可回放、可对比的文件，
并把游戏成绩整理成能长期积累的场次与里程。<br>
本地运行 · 不装插件 · 不经过 SimHub · 不联网</p>

<p align="center"><img src="docs/screenshots/timing-line.svg" width="100%" alt=""></p>

<p align="center">
  <a href="https://37no0dladir0fnx5uwk.traesite.cn"><img src="https://img.shields.io/badge/下载-Windows%20x64-FFB020?style=flat-square&labelColor=13161B" alt="download"></a>
  <img src="https://img.shields.io/badge/version-1.0.0--beta-FFB020?style=flat-square&labelColor=13161B" alt="version">
  <img src="https://img.shields.io/badge/realtime-ACC%20%7C%20AC-32D74B?style=flat-square&labelColor=13161B" alt="realtime">
  <img src="https://img.shields.io/badge/results-AC%20%7C%20ACC%20%7C%20LMU-6AA9FF?style=flat-square&labelColor=13161B" alt="results">
  <img src="https://img.shields.io/badge/runtime-Flutter%20%2B%20dart%3Affi-262B34?style=flat-square&labelColor=13161B" alt="runtime">
</p>

<p align="center">
  <a href="#工作原理">工作原理</a> ·
  <a href="#界面">界面</a> ·
  <a href="#快速上手">快速上手</a> ·
  <a href="#数据在哪">数据在哪</a> ·
  <a href="#能力边界">能力边界</a>
</p>

![首页](docs/screenshots/01-home.png)

*首页：场次、总圈数、车型数，按游戏分开的里程赛道表，以及跨游戏合并的车型里程排行。*

---

## 它是什么

模拟赛车的遥测台与成绩册。开车时看到的数据和开完车留下的记录，在同一个窗口里：

- **遥测** — 车速、挡位、踏板、方向盘、G 值、四轮胎温胎压磨损、油量、圈速、赛道位置，每秒刷新 100 帧。
- **录制** — 每局结束自动落盘成一个 JSONL 文件，可以拖时间轴回放，也可以把两圈叠在一起对比。
- **成绩** — 读取 AC / ACC / LMU 的成绩文件与 Content Manager 统计，交叉去重后入库，形成场次与里程。
- **资料** — 18 条赛道图鉴与 4 条赛道逐弯攻略，全部离线内置。

---

## 工作原理

### 一条数据的通路

游戏把遥测写进三块 Windows 共享内存，pushpush 用 `dart:ffi` 调用 Win32 API 只读映射，再按字节偏移解码。

```mermaid
flowchart LR
  subgraph GAME["游戏进程"]
    direction TB
    P["acpmf_physics<br/>物理帧"]
    GR["acpmf_graphics<br/>圈速 · 坐标"]
    ST["acpmf_static<br/>车型 · 赛道"]
  end

  subgraph APP["pushpush"]
    direction TB
    MAP["Win32 共享内存映射<br/>OpenFileMappingW"]
    DEC["纯字节解码<br/>ByteData + 偏移"]
    POL["10 ms 轮询<br/>packetId 变化才出帧"]
    STA["状态缓存<br/>近 3000 帧"]
    UI["仪表 · 曲线 · 悬浮窗"]
    REC["JSONL 录制"]
  end

  P --> MAP
  GR --> MAP
  ST --> MAP
  MAP --> DEC --> POL
  POL --> STA --> UI
  POL --> REC
```

没有中间进程，没有 WebSocket，没有 DLL 注入。游戏和界面之间只隔着一次内存映射。

| 映射名 | 主要内容 | 读取频率 |
|---|---|---|
| `Local\acpmf_physics` | 车速、转速、挡位、油门/刹车/离合、方向盘、G 值、油量、四轮温度压力磨损、刹车温度 | 每帧 |
| `Local\acpmf_graphics` | 圈数、名次、当前圈/上一圈/最快圈、圈进度、世界坐标、是否在维修区 | 每帧 |
| `Local\acpmf_static` | 车型、赛道、最高转速、游戏版本 | 开局识别一次 |

三个让它稳的细节：

1. **只在数据真的变了才出帧。** 每 10 ms 轮询一次，但只有物理页 `packetId` 变化才生成新帧——保住 100 Hz 的采样密度，也不把同一帧重复推给界面。
2. **时间戳用单调时钟合成。** 以墙钟起点加 `Stopwatch` 计算，精度 1 ms，避开 `DateTime.now()` 在 Windows 上的分辨率抖动。
3. **解码器是纯函数。** FFI 只负责「把映射变成一段字节」，解码只依赖字节与偏移，因此没有游戏、没有 Windows 的机器上也能用合成字节做单元测试，偏移写错会立刻暴露。

> **为什么不用 SimHub**<br>
> 旧方案要装插件、开 WebSocket、维护连接状态，任何一环断了遥测就没了。原生读取去掉中间层后，依赖只剩游戏本身和 Windows 的一对 API，启动即读，关掉软件也不残留。

### 一局比赛怎样变成一个文件

```mermaid
stateDiagram-v2
  IDLE: 待机
  REC: 录制中（.jsonl.pending）
  CHECK: 收尾校验
  DONE: 已保存 .jsonl

  IDLE --> REC: 连续 10 帧稳定
  REC --> CHECK: 离开游戏 / 换赛道 / 换车型
  CHECK --> DONE: ≥ 3 帧 且 最高速 ≥ 5 km/h
  CHECK --> IDLE: 丢弃临时文件
```

录制期间不产生正式文件，也不会出现在历史列表里，所以不会留下一堆「进菜单」「看回放」的碎片。异常退出残留的 `.pending` 会在下次开局前清理。

---

## 界面

### 遥测与回放

开车时看到的是实时仪表；跑完之后，同一套卡片变成回放画面——时间条按圈打点，曲线跟随播放位置滚动，两圈可以叠在一起对比。

![回放](docs/screenshots/02-replay.png)

*回放页：时间条按圈号在每圈起点打点；折线图默认只显示播放位置前后约 15 秒，可切「总览」看整圈；0.5x / 1x / 2x 与微秒级拖动。*

### 卡片与悬浮窗

十一张数据卡片可以长按拖动排序，显隐与列数在「布局」里设置并持久化。卡片标题右侧的图钉，会为这一项数据单独启动一个**置顶小窗**——可以拖到主窗口之外、铺满副屏；主程序最小化后它继续显示。

| 场次与赛道位置 | 胎压、G 值与胎温 |
|---|---|
| ![卡片](docs/screenshots/03-cards-track.png) | ![卡片](docs/screenshots/04-cards-tires.png) |

*赛道位置由车辆实时世界坐标拼出轮廓，只叠加当前位置与圈进度，不依赖资料库赛道图；进维修区或坐标跳变时会断开，不会画出穿越赛道的连线。*

### 成绩与资料

| 成绩 | 赛道攻略 |
|---|---|
| ![数据](docs/screenshots/05-sessions.png) | ![赛道](docs/screenshots/07-track-guide.png) |

同场次判定为「游戏相同 + 赛道名归一化后互相包含 + 场次类型相同 + 开始时间差 ≤ 10 分钟」，命中时以成绩文件覆盖历史录制，避免同一场车算两次。里程优先取真实里程，缺失时按 `圈数 × 赛道长度` 推算，实在确定不了的场次单独归入「未知赛道」，不污染其他数字。

---

## 视觉与读法

界面按赛道控制台的秩序来做：石墨底色、极细描边、等宽数字，颜色只承担语义。

| 色板 | 值 | 含义 |
|---|---|---|
| ![#08090B](https://img.shields.io/badge/-08090B-08090B?style=flat-square) | `#08090B` | 窗口背景 |
| ![#13161B](https://img.shields.io/badge/-13161B-13161B?style=flat-square) | `#13161B` | 卡片与区块 |
| ![#FFB020](https://img.shields.io/badge/-FFB020-FFB020?style=flat-square) | `#FFB020` | 计时、主操作、焦点 |
| ![#FF453A](https://img.shields.io/badge/-FF453A-FF453A?style=flat-square) | `#FF453A` | 录制中、告警、刹车曲线 |
| ![#32D74B](https://img.shields.io/badge/-32D74B-32D74B?style=flat-square) | `#32D74B` | 已连接 |
| ![#6AA9FF](https://img.shields.io/badge/-6AA9FF-6AA9FF?style=flat-square) | `#6AA9FF` | AC、次要信息 |

数字与标题用 **Bahnschrift**（等宽数字，读数不跳动），正文用 **Segoe UI**。卡片分三级圆角（20 / 16 / 12），统一 1 px 描边，靠底色分层而不是阴影。琥珀—白—红的三段式计时线只出现在顶部与章节标题下，是整套界面唯一的装饰。系统开启「减少动态效果」时，入场动画与数字补间自动停用。

---

## 快速上手

1. **启动游戏** — 打开 ACC 或 AC，进入练习、排位或正赛。停在主菜单时没有遥测数据。
2. **打开遥测页** — 顶部「遥测」→ 状态从「检测中」变成「已连接」，仪表开始跳动。
3. **跑完再看** — 默认开启自动保存，退出或换赛道后到「历史数据」就能看到这一局，点开即可回放。

> **状态怎么看**<br>
> 绿点「已连接」= 正在读数据；灰点「未检测到游戏」= 共享内存还不存在，软件会自动重试；红点「读取异常」= 读到了但解码失败，通常意味着游戏版本变了。

第一次打开历史列表会生成一条约 2 分钟、2 圈的示例录制，没有游戏也能完整体验回放与对比。

---

## 数据在哪

发布包解压即用，约 34 MB（`pushpush.exe` + `data/app.so` + Flutter 引擎）。运行时数据写在应用支持目录，不在安装目录：

```text
%APPDATA%\pushpush\pushpush\
├── pushpush.sqlite              # 成绩、圈速、设置、本地账号
└── telemetry\records\
    ├── telemetry-YYYYMMDD-HHmmss.jsonl
    └── sample-telemetry-*.jsonl

%LOCALAPPDATA%\pushpush\app.log   # 导入与扫描日志
```

录制文件是 JSONL：首行描述这一局，之后每帧一行（约 40 个字段），末尾补一行 `end`。列表页只读首行和文件尾部 2 KB 就能显示元信息。

```jsonl
{"type":"header","version":1,"startedAt":"2026-12-08T16:35:30.328706","game":"AC","trackName":"rt_suzuka","carName":"cadillac_formula1_mac_26","sessionType":"热圈","intervalMs":10}
{"type":"frame","t":0,"speedKph":0.0,"rpm":3701,"gear":0,"throttle":0.0,"brake":1.0, ...}
{"type":"end","t":642127,"frames":36919}
```

删除录制文件不影响成绩库；换电脑时把 `telemetry\records` 整个复制过去即可继续回放。

---

## 能力边界

- **平台**：仅 Windows 10 / 11 x64。没有移动端，没有网页版。
- **实时遥测**：仅 ACC 与 AC。LMU / iRacing 只支持成绩文件导入。
- **ACC 缺项**：共享内存不提供胎面磨损，界面如实显示「—」，不编造数值。
- **录制体积**：100 Hz 原始记录较大，实测 17 分钟约 105 MB，长局请留意磁盘。
- **悬浮窗开销**：每个悬浮窗是独立进程，图钉越多内存占用越高。
- **账号**：纯本地（PBKDF2 哈希），没有云端同步，换机不会带走账号。

---

## 技术栈

| 层面 | 选型 |
|---|---|
| UI | Flutter 3.x（Material 3） |
| 状态 / 路由 | Riverpod · go_router |
| 本地数据库 | drift + sqlite3（schemaVersion 4，7 张表） |
| 实时数据 | `dart:ffi` + Win32 共享内存映射 |
| 图表 / 窗口 | fl_chart · window_manager（无边框窗口） |
| 账号 | crypto（PBKDF2，后台 isolate，恒定时间比较） |

```powershell
# 依赖与运行
cd app
flutter pub get
flutter run -d windows

# 测试与静态分析
flutter analyze --no-fatal-infos --no-fatal-warnings
flutter test

# 打包（AOT 混淆，输出 release/pushpush-<version>-win-x64.zip）
powershell -ExecutionPolicy Bypass -File scripts\package-windows.ps1
```

单元测试覆盖解码偏移、JSONL 录制与回放引擎、成绩解析与同场匹配、赛道图鉴完整性，以及仪表盘与悬浮窗的渲染。

---

<p align="center"><img src="docs/screenshots/timing-line.svg" width="60%" alt=""></p>

<p align="center"><code>pushpush 1.0.0-beta</code> · Windows x64 · 非官方项目，与 Kunos Simulazioni 无关联<br>
ACC / AC 为其各自权利人的商标 · 工程结构与内部约定见 <a href="PROJECT_GUIDE.md">PROJECT_GUIDE.md</a></p>
