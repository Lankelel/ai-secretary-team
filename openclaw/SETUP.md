# 前台B 落地指引（在无影云电脑上执行）

前置：无影上已部署 OpenClaw、已 clone 本仓库到某绝对路径（下记为 REPO）。

1. **配 MCP**：把 `openclaw/mcp.json` 里的 `<无影上仓库的绝对路径>` 改成 REPO，应用到 OpenClaw 的 MCP 配置；`openclaw mcp status` 确认 filesystem、git 两个 server 正常。
2. **建 5 个秘书**：在 OpenClaw 里为每个秘书创建一个 agent/persona，内容用 `openclaw/personas/<角色>.md`。
3. **接飞书**：按 OpenClaw 控制台扫码一键接入飞书（或官方插件）；确认手机飞书能收到机器人消息、能发语音/图片。
4. **设 cron**：按 `crons.md` 在 OpenClaw 配置定时任务（含每 15 分钟 git pull）。
5. **冒烟测试**：手动触发一次"晨报"，确认飞书收到；在飞书对某秘书说一句，确认它读到角色卡、回复符合人设、并把记忆 commit+push（回本地 `git pull` 能看到新行）。

> 纪律：前台B 每次对话/任务都"先 pull、后 push"，记忆只追加。
