# pushpush 执行文档包

版本：v1.0  
日期：2026-11-15  
用途：把本目录文档交给 AI 编码助手，按里程碑直接产出可运行的 Flutter 应用与 SimHub 桥接插件。

---

## 1. 项目定位

pushpush 是一个「F1 赛事 + 模拟赛车数据」跨平台应用：

- **Windows 桌面端**：负责数据采集与写入，接 OpenF1、SimHub 桥接插件、成绩文件导入。
- **手机端（Android / iOS）**：只读查看 F1 赛程、成绩、积分榜、个人战绩与资料库，支持轻量手动录入。
- **本地优先**：所有数据先落本地 SQLite；云同步只预留接口，不在 v1 实现。
- **非官方应用**：不使用 F1 官方 Logo、车队 Logo 或官方素材，不宣称与 Formula 1、Kunos、SimHub 有合作关系。

一句话：**F1 看赛程和成绩，模拟赛车记录自己的比赛数据。**

---

## 2. 已锁定决策

| 项目 | 决策 |
|---|---|
| 客户端技术 | Flutter 单一代码库，目标平台 Windows / Android / iOS |
| Flutter 版本 | stable 3.50.x（开发时锁定 `3.50.0`，Dart 3.x） |
| 状态管理 | Riverpod 2.x |
| 本地数据库 | Drift + SQLite |
| 网络 | dio |
| 路由 | go_router |
| 图表 | fl_chart |
| F1 数据 | OpenF1 API，只读 + 本地缓存 |
| 模拟赛车数据 | 自写 SimHub C# 插件 → 本地 WebSocket/HTTP JSON → 桌面端 |
| 兜底导入 | ACC `results.json`、LMU/rF2 Results XML、CSV |
| 云同步 | 预留字段与 outbox，不在 v1 实现 |
| 界面语言 | 简体中文为主，英文赛道/车型名保留原文 |
| 主题 | 深色优先的 Material 3，支持浅色切换 |

---

## 3. v1 范围

### 必须交付（P0）

1. F1 赛程：按年份、月份分组的赛历，下一站倒计时，已结束/进行中/未开始状态。
2. F1 分站详情：练习、排位、冲刺、正赛的 session 列表与成绩；缺失数据显示 `—`。
3. F1 积分榜：车手积分榜、车队积分榜。
4. 模拟赛车战绩：手动新增比赛记录、CSV 导入、ACC/LMU 成绩文件导入。
5. SimHub 实时接入：Windows 桌面端连接本机桥接插件，自动记录圈速与单场摘要。
6. 资料库：F1 车手、车队、赛道，以及常见模拟赛车赛道/车型；支持搜索与详情。
7. 设置：SimHub 地址配置、连接测试、缓存清理、主题切换、关于。
8. 离线可用：无网络时展示缓存数据；所有本地数据可读写。

### 暂不实现（P1/P2）

- 云账号、跨设备同步、分享链接。
- 全场实时计时、车队无线电、转播级遥测图表。
- AI 调校建议、赛道走线分析。
- macOS / Linux 采集端（只允许查看与导入）。
- Web 端正式发布。

---

## 4. 文档清单与阅读顺序

| 文件 | 内容 | 谁必须读 |
|---|---|---|
| `00-README.md` | 项目边界、决策、验收总览 | 全部 |
| `01-product-spec.md` | 功能需求、页面、交互、异常状态 | 前端/产品 |
| `02-architecture.md` | 技术架构、目录结构、依赖、平台差异 | 前后端 |
| `03-data-model.md` | 实体、SQLite 表结构、字段映射、同步字段 | 数据层 |
| `04-integrations.md` | OpenF1 接口、SimHub 协议、文件导入格式 | 数据层/插件 |
| `05-implementation-plan.md` | 里程碑、任务拆解、验收命令、风险 | 全部 |
| `06-ai-builder-prompt.md` | 可直接粘贴给 AI 的执行提示词 | AI 编码助手 |

**执行顺序：00 → 01 → 02 → 03 → 04 → 05 逐里程碑实现；06 用于启动 AI。**

---

## 5. 目标仓库结构

```text
pushpush/
├── app/                         # Flutter 应用
│   ├── lib/
│   ├── test/
│   ├── integration_test/
│   └── pubspec.yaml
├── simhub-bridge/               # C# SimHub 插件（Windows）
│   ├── PushpushBridge/
│   └── README.md
├── samples/                     # 真实样本：ACC JSON、LMU XML、CSV、SimHub 属性转储
└── docs/                        # 本目录文档副本
```

`app/` 的内部结构见 `02-architecture.md`。

---

## 6. 验收总览

每个里程碑完成时必须通过：

```bash
cd app
flutter pub get
flutter analyze          # 0 error，warning 需说明
flutter test             # 全部通过
```

发布前额外执行：

```bash
flutter build windows --release
flutter build apk --release
# iOS 需在 macOS + Xcode 环境执行
flutter build ios --release --no-codesign
```

人工验收必须覆盖：

- 断网启动仍能看到上次 F1 赛程缓存。
- 手机端竖屏、桌面端宽屏布局都不溢出。
- SimHub 未启动时，战绩模块仍可手动录入与导入，不阻塞使用。
- 所有缺失字段显示为 `—`，不得显示 `0` 或 `null`。
- 所有时间统一按用户本地时区展示。

---

## 7. 必须先验证的假设

以下内容不能凭空写死，必须先采集样本再定字段：

1. **SimHub 属性名因游戏和版本而异。** 先做诊断插件，导出当前游戏可用属性清单，再建立映射表。
2. **ACC `results.json` 的实际字段结构。** 先用一场真实比赛生成样本，再实现解析器。
3. **LMU / rF2 Results XML 的实际路径与节点名。** 先采集样本，再实现 XPath 映射。
4. **iOS 本地网络权限与 ATS 配置。** 真机连接局域网 SimHub 服务前必须验证。
5. **OpenF1 频率限制的当前策略。** 客户端必须缓存、退避、串行请求，不能假设无限额度。

---

## 8. 给 AI 的硬性约束

- 不要生成占位图片；图标统一使用 Material Icons。
- 不要一次性生成整个项目；按 `05-implementation-plan.md` 的 M0–M5 顺序推进，每阶段运行 `flutter analyze` 与 `flutter test`。
- 不要在没有样本的情况下臆造 ACC/LMU 文件字段；解析器必须容错并可跳过未知字段。
- SimHub 相关代码只能在 Windows 生效，其他平台必须优雅降级。
- 所有外部数据源都必须通过 Repository 接口访问，禁止在 UI 层直接发 HTTP 请求。
- 任何未实现功能必须显示明确状态（“即将上线”/“未连接”），不能静默失败。
- 数据表结构变更必须提供 Drift migration，禁止直接删库。
