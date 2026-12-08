# 03 数据模型与字段映射

## 1. 通用约定

- **时间点**：UTC ISO-8601 字符串，例如 `2026-03-08T04:00:00Z`；展示时转本地时区。
- **时长/圈速**：`INTEGER` 毫秒，禁止用浮点秒存储。
- **布尔**：`INTEGER` 0/1。
- **枚举**：小写字符串，见各表说明。
- **主键**：F1 数据用自然键；用户数据用 UUID v4。
- **同步字段**（所有用户数据表）：`created_at`、`updated_at`、`deleted_at`、`remote_id`、`sync_state`。
- **软删除**：`deleted_at IS NOT NULL` 视为已删除；列表查询默认过滤。
- **命名**：数据库 snake_case；Dart 使用 camelCase，由 Drift 映射。

---

## 2. F1 缓存表

### 2.1 `f1_meetings`

```sql
CREATE TABLE f1_meetings (
  meeting_key       INTEGER PRIMARY KEY,
  year              INTEGER NOT NULL,
  name              TEXT    NOT NULL,
  official_name     TEXT,
  location          TEXT,
  country_code      TEXT,
  country_name      TEXT,
  circuit_key       INTEGER,
  circuit_short_name TEXT,
  circuit_type      TEXT,
  date_start        TEXT,
  date_end          TEXT,
  is_cancelled      INTEGER NOT NULL DEFAULT 0,
  updated_at        TEXT    NOT NULL
);
CREATE INDEX idx_f1_meetings_year ON f1_meetings(year, date_start);
```

### 2.2 `f1_sessions`

```sql
CREATE TABLE f1_sessions (
  session_key        INTEGER PRIMARY KEY,
  meeting_key        INTEGER NOT NULL,
  session_type       TEXT    NOT NULL,
  session_name       TEXT,
  date_start         TEXT,
  date_end           TEXT,
  gmt_offset         TEXT,
  circuit_key        INTEGER,
  circuit_short_name TEXT,
  country_code       TEXT,
  country_name       TEXT,
  location           TEXT,
  is_cancelled       INTEGER NOT NULL DEFAULT 0,
  updated_at         TEXT    NOT NULL
);
CREATE INDEX idx_f1_sessions_meeting ON f1_sessions(meeting_key, date_start);
```

`session_type` 取值来自 OpenF1：`Practice`、`Qualifying`、`Sprint`、`Race`，可能还有测试类 session；UI 只映射已定义类型，其余显示原文。

### 2.3 `f1_drivers`

```sql
CREATE TABLE f1_drivers (
  session_key    INTEGER NOT NULL,
  meeting_key    INTEGER NOT NULL,
  driver_number  INTEGER NOT NULL,
  full_name      TEXT,
  broadcast_name TEXT,
  name_acronym   TEXT,
  team_name      TEXT,
  team_colour    TEXT,
  country_code   TEXT,
  headshot_url   TEXT,
  updated_at     TEXT NOT NULL,
  PRIMARY KEY (session_key, driver_number)
);
```

### 2.4 `f1_session_results`

```sql
CREATE TABLE f1_session_results (
  session_key     INTEGER NOT NULL,
  driver_number   INTEGER NOT NULL,
  position        INTEGER,
  number_of_laps  INTEGER,
  points          REAL,
  duration_ms     INTEGER,
  gap_to_leader_ms INTEGER,
  dnf             INTEGER NOT NULL DEFAULT 0,
  dns             INTEGER NOT NULL DEFAULT 0,
  dsq             INTEGER NOT NULL DEFAULT 0,
  updated_at      TEXT NOT NULL,
  PRIMARY KEY (session_key, driver_number)
);
```

映射规则：

- OpenF1 `duration` 单位为秒（浮点），写入时 `round(duration * 1000)`。
- OpenF1 `gap_to_leader` 单位为秒；`0` 表示领先者，UI 显示 `—`，不显示 `+0.000`。
- `dnf/dns/dsq` 为 true 时，名次列仍显示原值，状态列额外加标签。

### 2.5 `f1_standings`

```sql
CREATE TABLE f1_standings (
  id               TEXT PRIMARY KEY,   -- driver:{meetingKey}:{driverNumber} / team:{meetingKey}:{teamName}
  meeting_key      INTEGER NOT NULL,
  session_key      INTEGER,
  standing_type    TEXT NOT NULL,      -- driver / team
  driver_number    INTEGER,
  team_name        TEXT,
  position_start   INTEGER,
  position_current INTEGER,
  points_start     REAL,
  points_current   REAL,
  updated_at       TEXT NOT NULL
);
CREATE INDEX idx_f1_standings_type ON f1_standings(standing_type, meeting_key);
```

### 2.6 `f1_starting_grid`（可选，数据缺失时不写入）

```sql
CREATE TABLE f1_starting_grid (
  session_key   INTEGER NOT NULL,
  driver_number INTEGER NOT NULL,
  position      INTEGER,
  PRIMARY KEY (session_key, driver_number)
);
```

---

## 3. 用户数据表

### 3.1 `game_sessions`

```sql
CREATE TABLE game_sessions (
  id              TEXT PRIMARY KEY,
  game            TEXT NOT NULL,          -- AC / ACC / LMU
  track_name      TEXT NOT NULL,
  track_id        TEXT,
  car_name        TEXT NOT NULL,
  car_id          TEXT,
  session_type    TEXT NOT NULL,          -- practice / qualifying / race / other
  started_at      TEXT NOT NULL,
  ended_at        TEXT,
  lap_count       INTEGER,
  best_lap_ms     INTEGER,
  average_lap_ms  INTEGER,
  position        INTEGER,
  total_time_ms   INTEGER,
  notes           TEXT,
  source          TEXT NOT NULL,          -- manual / csv / acc_json / lmu_xml / simhub
  source_hash     TEXT,
  source_file     TEXT,
  created_at      TEXT NOT NULL,
  updated_at      TEXT NOT NULL,
  deleted_at      TEXT,
  remote_id       TEXT,
  sync_state      TEXT NOT NULL DEFAULT 'local'  -- local / pending / synced / conflict
);
CREATE UNIQUE INDEX idx_game_sessions_hash
  ON game_sessions(source_hash) WHERE source_hash IS NOT NULL;
CREATE INDEX idx_game_sessions_list
  ON game_sessions(game, started_at DESC) WHERE deleted_at IS NULL;
CREATE INDEX idx_game_sessions_track ON game_sessions(track_name);
```

校验规则（Repository 层强制）：

- `best_lap_ms > 0`；`average_lap_ms >= best_lap_ms`。
- `total_time_ms >= best_lap_ms`。
- `lap_count` 与 `game_laps` 数量不一致时允许，但 UI 标注「圈数不完整」。
- `position` 为 1–99；缺失存 NULL。

### 3.2 `game_laps`

```sql
CREATE TABLE game_laps (
  id            TEXT PRIMARY KEY,
  session_id    TEXT NOT NULL REFERENCES game_sessions(id) ON DELETE CASCADE,
  lap_number    INTEGER NOT NULL,
  lap_time_ms   INTEGER NOT NULL,
  is_valid      INTEGER NOT NULL DEFAULT 1,
  fuel_liters   REAL,
  tyre_compound TEXT,
  sector1_ms    INTEGER,
  sector2_ms    INTEGER,
  sector3_ms    INTEGER,
  created_at    TEXT NOT NULL,
  updated_at    TEXT NOT NULL,
  UNIQUE (session_id, lap_number)
);
CREATE INDEX idx_game_laps_session ON game_laps(session_id, lap_number);
```

### 3.3 `library_drivers` / `library_teams` / `library_tracks`

```sql
CREATE TABLE library_drivers (
  id           TEXT PRIMARY KEY,     -- f1:{driver_number} / manual:{uuid}
  source       TEXT NOT NULL,        -- f1 / manual
  full_name    TEXT NOT NULL,
  acronym      TEXT,
  number       INTEGER,
  team_name    TEXT,
  team_colour  TEXT,
  country_code TEXT,
  headshot_url TEXT,
  updated_at   TEXT NOT NULL
);

CREATE TABLE library_teams (
  id         TEXT PRIMARY KEY,       -- f1:{team_name}
  source     TEXT NOT NULL,
  name       TEXT NOT NULL,
  colour     TEXT,
  updated_at TEXT NOT NULL
);

CREATE TABLE library_tracks (
  id            TEXT PRIMARY KEY,    -- f1:{circuit_key} / sim:{slug}
  source        TEXT NOT NULL,
  name          TEXT NOT NULL,
  short_name    TEXT,
  country       TEXT,
  circuit_type  TEXT,
  length_m      INTEGER,
  layout_url    TEXT,
  updated_at    TEXT NOT NULL
);
CREATE INDEX idx_library_tracks_name ON library_tracks(name);
```

`library_tracks` 需要内置一份常见模拟赛车赛道映射（至少覆盖 ACC 与 LMU 的常用赛道），用 `sim:` 前缀；名称同时保留英文原名，便于和成绩文件匹配。

### 3.4 `api_cache`

```sql
CREATE TABLE api_cache (
  cache_key  TEXT PRIMARY KEY,
  url        TEXT NOT NULL,
  status_code INTEGER NOT NULL,
  body       TEXT NOT NULL,
  fetched_at TEXT NOT NULL,
  expires_at TEXT NOT NULL
);
```

清理策略：启动时删除 `expires_at < now - 30 days` 的记录；设置页可手动清空。

### 3.5 `app_settings`

```sql
CREATE TABLE app_settings (
  key        TEXT PRIMARY KEY,
  value      TEXT NOT NULL,
  updated_at TEXT NOT NULL
);
```

键名约定：

```text
theme_mode                 system / dark / light
simhub_ws_url              ws://127.0.0.1:8777/stream
simhub_auto_record         0 / 1
f1_last_synced_at          ISO-8601
garage_last_filter         JSON
onboarding_done            0 / 1
```

### 3.6 `sync_outbox`（v1 只写入，不发送）

```sql
CREATE TABLE sync_outbox (
  id          TEXT PRIMARY KEY,
  entity_type TEXT NOT NULL,
  entity_id   TEXT NOT NULL,
  operation   TEXT NOT NULL,   -- upsert / delete
  payload     TEXT,
  created_at  TEXT NOT NULL,
  retry_count INTEGER NOT NULL DEFAULT 0
);
```

---

## 4. OpenF1 字段映射

### 4.1 `meetings` → `f1_meetings`

| OpenF1 | 本地 |
|---|---|
| `meeting_key` | `meeting_key` |
| `meeting_name` | `name` |
| `meeting_official_name` | `official_name` |
| `location` | `location` |
| `country_code` / `country_name` | 同名 |
| `circuit_key` / `circuit_short_name` / `circuit_type` | 同名 |
| `date_start` / `date_end` | 同名，转 UTC |
| `year` | `year` |
| `is_cancelled` | `is_cancelled` |
| `country_flag` / `circuit_image` | **不存储**，避免外链与版权问题 |

### 4.2 `sessions` → `f1_sessions`

| OpenF1 | 本地 |
|---|---|
| `session_key` / `meeting_key` | 同名 |
| `session_type` / `session_name` | 同名 |
| `date_start` / `date_end` | 同名 |
| `gmt_offset` | `gmt_offset` |
| `circuit_key` / `circuit_short_name` | 同名 |
| `country_code` / `country_name` / `location` | 同名 |
| `is_cancelled` | `is_cancelled` |

### 4.3 `drivers` → `f1_drivers`

| OpenF1 | 本地 |
|---|---|
| `session_key` / `meeting_key` / `driver_number` | 同名 |
| `full_name` / `broadcast_name` / `name_acronym` | 同名 |
| `team_name` / `team_colour` | 同名 |
| `country_code` | 同名 |
| `headshot_url` | 保留字段但不默认加载图片 |

### 4.4 `session_result` → `f1_session_results`

| OpenF1 | 本地 | 转换 |
|---|---|---|
| `position` | `position` | 原样 |
| `driver_number` | `driver_number` | 原样 |
| `number_of_laps` | `number_of_laps` | 原样 |
| `points` | `points` | 原样 |
| `duration` | `duration_ms` | `round(x * 1000)` |
| `gap_to_leader` | `gap_to_leader_ms` | `round(x * 1000)`；0 → NULL |
| `dnf` / `dns` / `dsq` | 同名 | 0/1 |

### 4.5 `championship_drivers` / `championship_teams` → `f1_standings`

| OpenF1 | 本地 |
|---|---|
| `meeting_key` / `session_key` | 同名 |
| `position_start` / `position_current` | 同名 |
| `points_start` / `points_current` | 同名 |
| `driver_number` | `driver_number` |
| `team_name` | `team_name` |

`id` 生成规则：

- 车手：`driver:{meeting_key}:{driver_number}`
- 车队：`team:{meeting_key}:{team_name}`

---

## 5. SimHub 桥接 JSON

### 5.1 信封

```json
{
  "schemaVersion": 1,
  "event": "hello",
  "seq": 1,
  "sentAt": "2026-11-15T12:00:00Z",
  "payload": {}
}
```

`event` 取值：

| event | 频率 | 说明 |
|---|---|---|
| `hello` | 连接时一次 | 版本、游戏、能力声明 |
| `sessionStart` | session 开始时 | 基本信息 |
| `sessionUpdate` | 1–5 Hz | 当前状态快照 |
| `lapCompleted` | 每圈一次 | 单圈完整数据 |
| `sessionEnd` | session 结束时 | 最终摘要 |
| `error` | 异常时 | 错误码与消息 |

### 5.2 `sessionStart` payload

```json
{
  "simhubVersion": "9.0.0",
  "game": "ACC",
  "track": { "name": "Monza", "id": "monza" },
  "car": { "name": "Ferrari 488 GT3 Evo", "id": "ferrari_488_gt3_evo" },
  "session": {
    "type": "race",
    "name": "Race",
    "startedAt": "2026-11-15T12:00:00Z",
    "totalLaps": 20
  },
  "player": { "name": "Player", "position": 3 }
}
```

### 5.3 `sessionUpdate` payload

```json
{
  "player": {
    "position": 3,
    "lapNumber": 5,
    "fuelLiters": 32.4,
    "tyreCompound": "DHF",
    "lastLapMs": 108432,
    "bestLapMs": 107980
  }
}
```

### 5.4 `lapCompleted` payload

```json
{
  "lap": {
    "number": 5,
    "timeMs": 108432,
    "valid": true,
    "fuelLiters": 32.4,
    "tyreCompound": "DHF",
    "sectorsMs": [36000, 36500, 35932]
  }
}
```

### 5.5 `sessionEnd` payload

```json
{
  "session": {
    "endedAt": "2026-11-15T12:45:00Z",
    "totalLaps": 18
  },
  "player": {
    "position": 2,
    "bestLapMs": 107980,
    "averageLapMs": 108900
  }
}
```

### 5.6 约束

- 所有字段可空；消费端必须容错。
- `seq` 单调递增，用于断线补洞与去重。
- 时间统一 UTC；桥接层负责转换。
- 未知事件/字段直接忽略，不抛异常。
- `game` 只允许 `AC`、`ACC`、`LMU`，其他值按 `AC` 之外的 `other` 处理并在 UI 标注。

---

## 6. CSV 导入格式

### 6.1 文件头

```csv
game,track,car,session_type,started_at,lap_count,best_lap_ms,average_lap_ms,position,total_time_ms,notes,lap_times_ms
```

### 6.2 示例

```csv
ACC,Monza,Ferrari 488 GT3 Evo,race,2026-11-15T12:00:00Z,18,107980,108900,2,1958400,干地,107980;108432;108900;109100
```

### 6.3 规则

- 编码 UTF-8，允许 BOM。
- 首行必须是表头，列顺序不限，多余列忽略。
- 必填：`game`、`track`、`car`、`session_type`、`started_at`。
- `started_at` 支持 ISO-8601；无时区按 UTC 解释。
- `lap_times_ms` 用分号分隔，按顺序生成 `game_laps`，圈号从 1 开始。
- 单行错误不阻塞其他行；结果页展示行号、列名、原因。
- 文件级错误：编码错误、表头缺失、无有效数据行。

---

## 7. 去重与合并

- `source_hash = sha256(source + "|" + 关键字段)`：
  - 文件导入：文件内容 hash + session 在文件中的索引。
  - SimHub：`game|track|car|sessionType|startedAt`。
  - 手动录入不生成 hash，允许重复。
- 导入发现相同 hash：
  - 「跳过」：保留原记录。
  - 「覆盖」：更新原记录并级联替换圈速。
- 同一 session 多来源时，优先保留 `simhub`，其次 `acc_json`/`lmu_xml`，最后 `manual`；不做自动合并，由用户选择。

---

## 8. 示例查询

```sql
-- 最近 20 场战绩
SELECT * FROM game_sessions
WHERE deleted_at IS NULL
ORDER BY started_at DESC
LIMIT 20 OFFSET ?;

-- 某赛道最佳圈
SELECT MIN(best_lap_ms) FROM game_sessions
WHERE track_name = ? AND deleted_at IS NULL;

-- 某场比赛圈速
SELECT lap_number, lap_time_ms, is_valid
FROM game_laps
WHERE session_id = ?
ORDER BY lap_number;

-- 按游戏统计
SELECT game, COUNT(*) AS sessions, SUM(lap_count) AS laps, MIN(best_lap_ms) AS best
FROM game_sessions
WHERE deleted_at IS NULL
GROUP BY game;
```

---

## 9. 迁移策略

- 初始 `schemaVersion = 1`。
- 任何字段新增/改名必须：
  1. 提升 `schemaVersion`。
  2. 提供 `MigrationStrategy.onUpgrade`。
  3. 增加迁移测试（v1 → v2 打开旧库）。
- 禁止 Release 版本直接 `deleteDatabase`。
- 表结构以 Drift 定义为准，本文 SQL 用于评审与索引设计，不手写建表。
