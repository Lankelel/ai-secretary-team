# AI 秘书团 · 个人日常助手集合

> 一支跑在 Claude Code 里的**个人 AI 秘书团**——5 个各管一摊的日常助手，配一套**本地 + 云端联合推送**，让"在电脑前用"和"在手机上收"无缝衔接。
>
> *A personal AI secretary team: 5 daily-life assistants with local-desktop + cloud-to-phone dual delivery.*

![Claude Code](https://img.shields.io/badge/runtime-Claude%20Code-blueviolet)
![Status](https://img.shields.io/badge/status-active-success)

> ⚠️ **隐私声明**：公开版**不含任何个人数据**——记忆、健康、持仓、日报等全部以**空模板 / 示例**呈现，仅展示框架与机制，**不构成任何投资 / 健康建议**。

---

## 这是什么

把日常琐事拆给 5 个固定人设的助手，每个有自己的**角色卡（人设）**和**独立记忆**，用一句话就能找到对应的那位：

| 秘书 | 管什么 |
|---|---|
| 🗂️ 生活助理 | to-do / 日程 / 日报 / 碎片整理 |
| 🧭 人生导师 | 目标 / 价值对齐 / 迷茫疏导 / 晚间复盘 |
| 📊 投资顾问 | 解读投资系统产出 / 持仓答疑 / 再平衡提醒（只解读不下单） |
| 🚀 创业·价值顾问 | 产品 / 事业的 Challenger 拷问 |
| 🥗 健康顾问 | 饮食 / 运动 / 体重记录与建议 |

**核心特点**
- 🧩 **一套人设 + 分层记忆**：角色卡是人设唯一真相源；共享"用户档案" + 每人独立记忆，互不串台。
- 🔀 **秘书长式路由**：一句 `/秘书 <你的话>` 自动分派给对应助手，也可直接点名。
- 📲 **本地 + 云端联合推送**：重活在电脑、提醒/送达在手机，两端用 git 同步（见下）。
- 🧱 **纯文件、可版本化**：人设/记忆/产出都是 markdown，git 管理，可回溯。

---

## 双前台架构 + 推送流程

系统分两个"前台"，**git 仓库是它们之间的总线**：本地写、推送；云端拉取、转发到手机。

```mermaid
%%{init: {'theme':'base', 'themeVariables': {'fontSize':'18px'}, 'flowchart': {'nodeSpacing': 55, 'rankSpacing': 75, 'padding': 14}}}%%
flowchart LR
    classDef local fill:#eef2ff,stroke:#6366f1,stroke-width:1.5px,color:#1e1b4b;
    classDef cloud fill:#fff1f2,stroke:#fb7185,stroke-width:1.5px,color:#4c0519;
    classDef bus fill:#fffbeb,stroke:#f59e0b,stroke-width:3px,color:#451a03;
    classDef phone fill:#ecfdf5,stroke:#10b981,stroke-width:2.5px,color:#022c22;

    subgraph A["　前台A · 本地 Claude Code（重活）　"]
        direction TB
        SLASH["/秘书 · /晨报 · /复盘<br/>/投资简报 · /运动"]
        TASK["Windows 任务计划<br/>每日 08:07 自动出投资简报"]
        FILES["写入 记忆 / 日报 / outbox"]
        SLASH --> FILES
        TASK --> FILES
    end

    REPO[("📦 Git 仓库<br/>本地 ↔ 云端总线")]:::bus

    subgraph B["　前台B · 云端 Agent（轻活 + 推送）　"]
        direction TB
        CRON["定时任务<br/>晨报 / 体重 / 三餐 / 复盘提醒"]
        PUSH["手机 App 推送"]
        CRON --> PUSH
    end

    PHONE["📱 手机"]:::phone

    FILES ==>|git push| REPO
    REPO ==>|git pull · 每 15min| CRON
    PUSH ==> PHONE

    class SLASH,TASK,FILES local
    class CRON,PUSH cloud
```

**两条设计轴**（决定每个任务放哪）：
1. **算力轴**：重活（联网 + 重计算，如出投资简报、复盘）放**本地 Claude**；轻活（提醒 / 定性点评 / relay）放**云端**。
2. **送达轴**：要在手机上消费、人不在电脑前 → **云端中转推手机**；纯在电脑前做 → 本地即可。

**推送流程举例**（5 个秘书各自的链路）
- 📈 **投资简报**（投资顾问）：本地 08:07 自动出稿 → `push` → 云端 09:00「晨报」任务 `pull` 读它 → 合并今日待办 → 推手机。
- 📊 **持仓解读 / 再平衡提醒**（投资顾问）：在电脑前问它解读配置系统的调仓单、季度再平衡提醒——**只解读、不下单**。
- 🌅 **晨报**（生活助理）：本地 `/复盘` 生成「明日晨报」→ `push` → 次日 09:00 云端 `pull` → 推手机。
- 🌙 **晚间复盘**（人生导师）：云端 23:00 推提醒 → 回电脑跑本地 `/复盘`（**复盘三问 + 饮食日结 + 生成明日晨报**）→ `push`，次日晨报就用它。
- 🍽️ **三餐点评**（健康顾问）：手机发照片 → 云端做**定性结构点评**（主食/蛋白/蔬菜/油 偏多偏少，不估卡路里）。
- ⚖️ **体重提醒**（健康顾问）：云端 08:00 推"晨起空腹称重" → 本地录入 `health/体重记录`。
- 🚀 **创业追问**（创业顾问）：云端 22:30 推一条 Challenger 追问 → 回电脑跟进创业进展。

---

## 目录结构

```
assistants/
├── 团队规章.md            # "宪法"：成员/路由规则/共同原则/git 纪律
├── 角色卡/                # 5 份人设（Role-Task-Context-Format）
├── memory/                # 分层记忆：用户档案 + 5 个角色各自记忆（公开版为空模板）
├── templates/             # 日报/晨报/投资简报/三餐点评/标的研究… 模板
├── automation/            # 前台A：本地无人值守（Windows 任务计划 + 脚本）
├── openclaw/              # 前台B：云端落地指引 + cron 清单 + persona
└── outbox/                # 推送出口（投资简报/明日晨报，公开版为示例）
```

---

## 快速开始

### 1. 前台A（本地 · Claude Code）

```bash
git clone <your-repo>
# 在 Claude Code 里打开仓库根，slash 命令即用：
#   /秘书 <你的话>   自动路由到对应助手
#   /晨报  /复盘  /投资简报  /运动
```

无人值守（可选）：按 [`automation/README.md`](automation/README.md) 注册 Windows 任务计划，让投资简报每日 08:07 自动出稿并 push。

### 2. 前台B（云端 · 推送到手机，可选）

把一台常开的云端 Agent（本项目用 JVS Claw ClawBot，**可替换为任意支持 MCP + 定时 + 手机推送的云 Agent**）按 [`openclaw/SETUP.md`](openclaw/SETUP.md) 配好：
1. 配 MCP（filesystem + git，指向云端的仓库副本）
2. 为 5 个秘书建 persona（用 `openclaw/personas/`）
3. 设 cron（含每 15 分钟 `git pull` + 各推送任务，见 `openclaw/crons.md`）
4. 冒烟测试：手动触发一次「晨报」，确认手机收到

> 只想在电脑上用？**跳过前台B 即可**，前台A 是完整自洽的。云端只负责"把内容送到手机"这一层。

---

## 设计原则

- **角色卡 = 人设唯一真相源**：agent / persona 只引用，不另写人设，防"人设漂移"。
- **记忆只追加、不改旧行**，每条带日期；身份/价值观写共享"用户档案"，其余写各角色记忆。
- **先 pull 后做、做完 push**：两个前台都遵守，git 是唯一同步通道。
- **投资/健康只解读、给框架**，不下单、不替代专业意见。

---

## 可替换部件（给想复用的人）

| 部件 | 本项目用的 | 可替换为 |
|---|---|---|
| 本地运行时 | Claude Code | 任意支持 slash/agent 的本地 AI 工具 |
| 云端 Agent | JVS Claw ClawBot | 任意支持 MCP + cron + 手机推送的云 Agent |
| 同步总线 | Git（GitHub） | 任意 git 远端 |
| 推送渠道 | 云 Agent 手机 App | 飞书 / Telegram / 邮件等 |

---

## 声明

仅作个人效率工具的框架展示；记忆/健康/简报均为空模板或示例，**不含个人数据**，**不构成投资 / 健康建议**。
