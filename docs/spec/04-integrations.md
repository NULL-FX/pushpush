# 04 外部数据源与 SimHub 桥接协议

## 1. OpenF1

### 1.1 基本信息

- Base URL：`https://api.openf1.org/v1`
- 当前实测无需鉴权；若后续启用 API Key，使用 `Authorization: Bearer <key>`。
- 所有时间字段为 ISO-8601；部分字段可能为 `null`。
- 请求必须串行，最小间隔 300ms；失败退避 1s / 2s / 4s / 8s，最多 3 次。

### 1.2 使用到的接口

| 用途 | 请求 | 关键参数 |
|---|---|---|
| 赛季赛程 | `GET /sessions?year={year}` | year |
| 分站列表 | `GET /meetings?year={year}` | year |
| 单站信息 | `GET /meetings?meeting_key={key}` | meeting_key |
| 车手 | `GET /drivers?session_key={key}` | session_key |
| session 成绩 | `GET /session_result?session_key={key}` | session_key |
| 发车格 | `GET /starting_grid?session_key={key}` | session_key |
| 车手积分榜 | `GET /championship_drivers?meeting_key={key}` | meeting_key |
| 车队积分榜 | `GET /championship_teams?meeting_key={key}` | meeting_key |
| 圈速（可选） | `GET /laps?session_key={key}&driver_number={n}` | session_key, driver_number |

### 1.3 实测响应要点

- `sessions` 返回数组，字段包含 `session_key`、`meeting_key`、`session_type`、`session_name`、`date_start`、`date_end`、`circuit_short_name`、`country_code`、`location`、`year`、`is_cancelled`。
- `meetings` 返回数组，包含 `meeting_name`、`meeting_official_name`、`circuit_key`、`circuit_short_name`、`circuit_type`、`date_start`、`date_end`、`country_flag`、`circuit_image`。
- `session_result` 返回数组，正赛包含 `points`、`duration`、`gap_to_leader`；练习/排位可能没有 `points`。
- `championship_drivers` 返回 `position_start`、`position_current`、`points_start`、`points_current`、`driver_number`。
- `championship_teams` 返回 `team_name`、`position_*`、`points_*`。
- **空数据形态**：部分接口在无数据时返回 `{"detail":"No results found."}`，而不是空数组。解析器必须同时支持数组与错误对象。
- **缺失数据**：练习赛可能没有发车格；任何接口都不保证字段齐全。

### 1.4 聚合流程

```text
getSeason(year)
  → meetings?year
  → sessions?year
  → 按 meeting_key 分组
  → 计算 meeting 的 date_start/date_end（取 session 的最值，缺失时用 meeting 字段）
  → 写入 f1_meetings / f1_sessions

getMeetingDetail(meetingKey)
  → 读取本地 sessions
  → 仅对"已结束或在缓存过期"的 session 拉取 drivers + session_result
  → 写入 f1_drivers / f1_session_results

getStandings(meetingKey)
  → championship_drivers / championship_teams
  → 写入 f1_standings
```

### 1.5 缓存键

```text
openf1:sessions:{year}
openf1:meetings:{year}
openf1:drivers:{sessionKey}
openf1:results:{sessionKey}
openf1:grid:{sessionKey}
openf1:standings:drivers:{meetingKey}
openf1:standings:teams:{meetingKey}
```

### 1.6 错误码

| 内部码 | 触发 | 用户提示 |
|---|---|---|
| `O1_TIMEOUT` | 连接/读取超时 | 网络超时，请稍后重试 |
| `O1_RATE_LIMIT` | 429 | 请求过于频繁，正在使用缓存数据 |
| `O1_HTTP` | 其他非 2xx | F1 数据服务暂时不可用 |
| `O1_PARSE` | JSON 结构异常 | 数据格式异常，请稍后重试 |
| `O1_EMPTY` | 空数组/空结果 | 暂无数据 |

---

## 2. SimHub 桥接插件（PushpushBridge）

### 2.1 目标

在 Windows 上把 SimHub 的实时属性整理成稳定 JSON，通过本机 WebSocket/HTTP 提供给 Flutter 桌面端。**不要求 SimHub 本身支持导出，也不依赖其内部 Web 端口。**

### 2.2 工程约束

```text
simhub-bridge/
├── PushpushBridge.sln
├── PushpushBridge/
│   ├── PushpushBridge.csproj      # net48, Library
│   ├── Plugin.cs                  # IPlugin 实现（PushpushBridgePlugin）
│   ├── BridgeServer.cs           # HttpListener + WebSocket
│   ├── SessionAggregator.cs      # 圈速/会话聚合
│   ├── PropertyReader.cs         # GetPropertyValue 封装
│   ├── Models/BridgeMessage.cs
│   └── config.default.json
└── README.md
```

- 目标框架：`.NET Framework 4.8`（以 SimHub 当前版本插件模板为准；若模板为 4.7.2，则跟随模板）。
- 引用：SimHub 安装目录下的 `SimHub.Plugins.dll`、`GameReaderCommon.dll`。
- 安装：运行 `simhub-bridge/install.ps1`（自动编译并复制 DLL），重启 SimHub 后在 `设置 → 插件` 启用 **pushpush Bridge**；详见 `simhub-bridge/README.md`。
- 前提：.NET Framework 4.8 运行环境；无需安装 Visual Studio，脚本使用 Build Tools 自带 Roslyn 编译器。
- 插件特性：

```csharp
[PluginDescription("pushpush data bridge")]
[PluginAuthor("pushpush")]
[PluginName("pushpush Bridge")]
public class PushpushBridgePlugin : IPlugin
{
    public PluginManager PluginManager { get; set; }
    public void Init(PluginManager pluginManager) { /* 启动服务、订阅数据 */ }
    public void End(PluginManager pluginManager) { /* 停止服务 */ }
}
```

- 订阅 `PluginManager.DataUpdated`（事件名以实际 SDK 为准），在回调中读取属性。
- 通过 `pluginManager.GetPropertyValue("...")` 读取属性；返回 `object`，需做空值与类型转换。
- **禁止在数据回调里做磁盘 IO 或网络阻塞**；只更新内存快照，由后台线程广播。

### 2.3 第一步：属性诊断（必须先做）

不同游戏、不同 SimHub 版本的属性名不同，不能直接硬编码。插件先提供诊断能力：

1. 配置文件 `%LOCALAPPDATA%\PushpushBridge\mapping.json`：

```json
{
  "bindAddress": "127.0.0.1",
  "port": 8777,
  "allowLan": false,
  "token": "",
  "throttleHz": 2,
  "propertyProbeList": [
    "DataCore.GameName",
    "DataCore.CurrentSession.SessionType",
    "DataCore.CurrentSession.TrackName",
    "DataCore.CurrentSession.TrackId",
    "DataCore.Player.CarModel",
    "DataCore.Player.CarId",
    "DataCore.Player.CurrentLapTime",
    "DataCore.Player.LastLapTime",
    "DataCore.Player.BestLapTime",
    "DataCore.Player.CompletedLaps",
    "DataCore.Player.Position",
    "DataCore.Player.Fuel",
    "DataCore.Player.Speed",
    "DataCore.Player.TyreCompound",
    "DataCore.Player.CurrentSectorIndex",
    "DataCore.Player.IsInPit",
    "DataCore.Player.CurrentLapValid"
  ]
}
```

2. 启动游戏并进入 session 后，插件把每个属性解析结果写入：

```text
%LOCALAPPDATA%\PushpushBridge\properties-dump.json
```

格式：

```json
{
  "capturedAt": "2026-11-15T12:00:00Z",
  "game": "ACC",
  "resolved": {
    "DataCore.Player.BestLapTime": { "exists": true, "value": "00:01:47.980", "type": "TimeSpan" }
  },
  "missing": ["DataCore.GameName"]
}
```

3. 也可以访问 `GET /properties` 获取同一份数据。

**验收：** 在 AC、ACC、LMU 各跑一次，得到三份 dump；根据实际存在的属性更新映射表，再进入正式实现。

### 2.4 映射表

映射表放 `config.json` 的 `mapping` 节点，支持每个游戏一套：

```json
{
  "mapping": {
    "ACC": {
      "game": "DataCore.GameName",
      "trackName": "DataCore.CurrentSession.TrackName",
      "carName": "DataCore.Player.CarModel",
      "sessionType": "DataCore.CurrentSession.SessionType",
      "lastLapTime": "DataCore.Player.LastLapTime",
      "bestLapTime": "DataCore.Player.BestLapTime",
      "completedLaps": "DataCore.Player.CompletedLaps",
      "position": "DataCore.Player.Position",
      "fuelLiters": "DataCore.Player.Fuel",
      "tyreCompound": "DataCore.Player.TyreCompound"
    }
  }
}
```

- 游戏名为键，允许 `AC`、`ACC`、`LMU`、`DEFAULT`。
- 缺失映射时回退到 `DEFAULT`；仍未配置则字段为 `null`。
- 时间值可能是 `TimeSpan`、`double` 秒或格式化字符串，`PropertyReader` 必须统一转成毫秒。
- 修改映射后热重载，不需要重启 SimHub（插件监听配置文件 mtime）。

### 2.5 本地服务

默认只绑定 `127.0.0.1`。

| 方法 | 路径 | 说明 |
|---|---|---|
| GET | `/health` | 版本、游戏、session 状态、客户端数 |
| GET | `/snapshot` | 最近一次完整 session 快照 |
| GET | `/properties` | 属性诊断结果 |
| GET | `/stream` | WebSocket 升级，推送事件 |
| OPTIONS | `*` | CORS 预检（仅本机） |

`/health` 示例：

```json
{
  "bridgeVersion": "1.0.0",
  "simhubVersion": "9.x",
  "game": "ACC",
  "sessionActive": true,
  "clients": 1,
  "port": 8777
}
```

- 端口被占用时依次尝试 8777 → 8778 → 8779，并把实际端口写入 `%LOCALAPPDATA%\PushpushBridge\port.txt`。
- Flutter 端先读默认端口；失败时读取 `port.txt`（仅 Windows 本机）。
- `allowLan=false` 时拒绝非回环地址。
- `allowLan=true` 时必须配置 `token`，客户端连接 `/stream?token=...`；否则拒绝。
- 不实现 TLS；局域网使用需在设置页明确风险提示。

### 2.6 事件与聚合

- `DataUpdated` 回调频率可能为 60Hz；插件内部节流到 `throttleHz`（默认 2Hz）再广播 `sessionUpdate`。
- 检测到 session 变化（游戏、赛道、车型、session 类型任一变化）时：
  1. 若存在旧 session，发送 `sessionEnd`。
  2. 重置聚合器，发送 `sessionStart`。
- 检测到圈号增加时发送 `lapCompleted`；圈速从 `LastLapTime` 差值或属性读取，必须校验 `timeMs > 0`。
- 无效圈（出界、维修区）标记 `valid=false`，但仍记录。
- 广播队列上限 100 条，超出丢弃最旧 `sessionUpdate`，但 **不丢** `lapCompleted` / `sessionEnd`。
- WebSocket 断开后客户端重连，服务端从 `hello` 重新开始，不补发历史；Flutter 端以落库数据为准。

### 2.7 安装与启用

1. 关闭 SimHub。
2. 将 `PushpushBridge.dll` 及依赖复制到 SimHub 安装目录。
3. 启动 SimHub → `Settings → Plugins` → 勾选 `pushpush Bridge`。
4. 访问 `http://127.0.0.1:8777/health` 验证。
5. 插件日志写入 `%LOCALAPPDATA%\PushpushBridge\bridge.log`，单文件上限 5MB，保留 2 个备份。

### 2.8 构建

- 推荐 Visual Studio 2022 + `.NET Framework 4.8` 开发。
- 构建命令（Windows）：

```powershell
msbuild PushpushBridge.sln /p:Configuration=Release
```

- 若使用 SDK-style 项目与 `dotnet build`，必须确保机器安装了 .NET Framework 4.8 Targeting Pack。
- 交付 ZIP：DLL + `config.default.json` + `README.md` + 安装说明。

### 2.9 许可与分发

- 不复制、不修改 SimHub 的 DLL 或资源；仅引用其 SDK。
- 插件独立分发，明确说明“非 SimHub 官方插件”。
- 正式发布前确认 SimHub 插件分发条款。

---

## 3. 成绩文件导入

### 3.1 ACC `results.json`

- 默认目录：`%USERPROFILE%\Documents\Assetto Corsa Competizione\Results`
- v1 只做手动选择文件，不做后台监听。
- **先采集真实样本**，把样本放 `samples/acc/`，再实现解析器。
- 解析策略：
  - 读取顶层对象，识别 `sessionType`、`trackName`、`carName`（字段名以样本为准）。
  - 车手成绩数组可能按 `sessionResult` / `results` / `classification` 命名，需容错。
  - 圈速字段可能是毫秒、`"1:48.432"` 或 `[h,m,s,ms]`，统一转毫秒。
- 无法识别的字段忽略；缺少赛道/车型时用文件名兜底并标记 `warnings`。
- 同一文件可包含多个 session 时，生成多条 `GameSessionDraft`。

### 3.2 LMU / rF2 Results XML

- 默认目录（以实际安装为准）：
  - `...\Le Mans Ultimate\UserData\Log\Results\*.xml`
  - `...\rFactor 2\UserData\Log\Results\*.xml`
- 使用 `package:xml` 解析，按节点名做容错匹配：
  - `RaceResults` / `Session` / `Track` / `Vehicle` / `Driver` / `Lap`
- 先采集样本，再确定 XPath；禁止猜测节点名后写死在代码里。
- 一个 XML 通常对应一场 session；若包含多个，拆分为多条。

### 3.3 CSV

格式见 `03-data-model.md` 第 6 节。实现要求：

- 使用 `csv` 包，支持引号与逗号转义。
- 校验表头；缺列直接失败。
- 逐行解析，错误行记录行号，不影响其他行。
- 所有行解析完成后一次性事务写入。

### 3.4 导入结果

```dart
class ImportResult {
  final int success;
  final int skipped;
  final int failed;
  final List<ImportIssue> issues;
}

class ImportIssue {
  final int? row;
  final String code;      // IMPORT_PARSE / IMPORT_EMPTY / IMPORT_DUPLICATE ...
  final String message;
}
```

---

## 4. 模拟与回放（保证无 Windows 环境可开发）

- `assets/mock/simhub_stream.json`：JSONL，每行一个事件信封，覆盖 `hello`、`sessionStart`、若干 `sessionUpdate`、`lapCompleted`、`sessionEnd`。
- `MockSimHubClient` 按 1x/10x 速度回放；设置页提供「使用模拟数据」开关（仅调试构建可见）。
- `assets/mock/openf1/` 存放赛程、成绩、积分榜 JSON，用于 Widget 测试与离线演示。
- 测试禁止访问真实网络。

---

## 5. 安全与隐私

- OpenF1 只发送必要请求，不携带设备标识。
- SimHub 默认仅回环地址；开启局域网必须设置 token。
- 不记录用户备注、文件内容到日志。
- 不把遥测数据上传到任何服务器。
- 设置页展示「本应用不会上传你的比赛数据」。
