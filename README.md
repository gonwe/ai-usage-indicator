# AI Usage Indicator

[English](#ai-usage-indicator) | [简体中文](#简体中文)

Maintainer: [gonwe](https://github.com/gonwe) · [Project standards](https://github.com/gonwe/gonwe/blob/main/PROJECT_STANDARDS.md)

Display AI API usage quotas, rate-limit windows, and account balances directly in your desktop panel. This repository provides both a **KDE Plasma 6 widget** (`plasma/`) and a **GNOME Shell extension** (`extension/`).

## KDE Plasma 6 Widget (`plasma/`)

### Features

- Multi-window panel display (e.g., `62%/88%` for 5-hour & 7-day windows) or primary-only mode, with optional panel icons
- Detailed popup cards showing remaining & used percentages, color-coded thresholds, progress bars, exact reset timestamps with live countdowns, and Codex reset-credit counts & expiry
- Supports 9 providers:
  - **Codex** — Reads logged-in Codex CLI (`codex app-server` / `~/.codex/auth.json`)
  - **Claude Code** — Reads `~/.claude/.credentials.json` or `CLAUDE_CODE_OAUTH_TOKEN`
  - **Gemini CLI** — Reads `~/.gemini/oauth_creds.json`
  - **GitHub Copilot** — Reads logged-in GitHub CLI (`gh`)
  - **Z.ai** — `Z_AI_API_KEY`
  - **OpenCode Go** — `OPENCODE_GO_WORKSPACE_ID` & `OPENCODE_GO_AUTH_COOKIE`
  - **DeepSeek** — `DEEPSEEK_API_KEY` (total, granted, and topped-up balances)
  - **Kimi (Moonshot)** — `MOONSHOT_API_KEY` (optional `MOONSHOT_API_BASE`, defaults to `https://api.moonshot.cn`)
  - **OpenRouter** — `OPENROUTER_API_KEY` (credits balance, key limit, and daily/weekly/monthly usage)

### Installation (Plasma 6)

```bash
kpackagetool6 -t Plasma/Applet -i plasma
# To upgrade an existing installation:
# kpackagetool6 -t Plasma/Applet -u plasma
```

Then right-click your Plasma panel → **Add Widgets...** → search for **AI Usage Indicator**.

### Configuration (Plasma 6)

Create `~/.config/ai-usage-indicator/env` (never commit your API keys) and add the keys you need:

```env
DEEPSEEK_API_KEY=your_key_here
Z_AI_API_KEY=your_key_here
OPENCODE_GO_WORKSPACE_ID=your_workspace_id
OPENCODE_GO_AUTH_COOKIE=your_auth_cookie
CLAUDE_CODE_OAUTH_TOKEN=your_token_here
MOONSHOT_API_KEY=your_key_here
OPENROUTER_API_KEY=your_key_here
```

*(Existing `~/.config/quota-glance/env` files are also read for compatibility; `~/.config/ai-usage-indicator/env` takes precedence.)*

> **Note for Gemini CLI:** When the Gemini access token expires, re-run `gemini` to refresh it. To enable automatic in-memory token refresh, optionally set `GEMINI_OAUTH_CLIENT_ID` and `GEMINI_OAUTH_CLIENT_SECRET` in the env file.

## GNOME Shell Extension (`extension/`)

Targets GNOME 45+ (built with GJS and GLib/Gio), supporting Codex usage and DeepSeek API balance.

```bash
cp -r extension ~/.local/share/gnome-shell/extensions/ai-usage@gonwex-gmail.com
gnome-extensions enable ai-usage@gonwex-gmail.com
```

Restart GNOME Shell before enabling the extension (on X11 use `Alt+F2`, then `r`; on Wayland sign out and back in). Alternatively install `ai-usage@gonwex-gmail.com.shell-extension.zip`. Open extension preferences to configure your keys.

## Credits

The KDE Plasma widget is based on / references [Quota Glance](https://github.com/geequlim/quota-glance) by geequlim (GPL-3.0-or-later).

## License

GPL-3.0-or-later. See [LICENSE](LICENSE) for the full license text.

---

## 简体中文

在桌面面板实时显示 AI API 使用额度、限流周期与账户余额。本仓库同时包含 **KDE Plasma 6 插件**（`plasma/`）和 **GNOME Shell 扩展**（`extension/`）。

<p align="center">
  <img src="https://img.shields.io/badge/License-GPL--3.0--or--later-blue?style=flat-square">
  <img src="https://img.shields.io/badge/KDE%20Plasma-6-blue?style=flat-square&logo=kde">
  <img src="https://img.shields.io/badge/GNOME-45%2B-blue?style=flat-square&logo=gnome">
  <img src="https://img.shields.io/badge/Platform-Linux-blue?style=flat-square&logo=linux">
</p>

### ✨ KDE Plasma 6 插件（`plasma/`）

#### 功能特性

- 面板支持同时显示多个时间窗口（如 `62%/88%`）或仅显示主要值，支持开关面板图标
- 弹窗卡片展示详细额度：剩余/已用百分比、低额度预警颜色、进度条、精确重置时间与实时倒计时、Codex 重置次数及最近到期时间、DeepSeek 总/赠送/充值余额分项展示
- 支持 9 个数据来源：
  - **Codex** — 读取已登录的 Codex CLI（`codex app-server` / `~/.codex/auth.json`）
  - **Claude Code** — 读取 `~/.claude/.credentials.json` 或环境变量 `CLAUDE_CODE_OAUTH_TOKEN`
  - **Gemini CLI** — 读取 `~/.gemini/oauth_creds.json`
  - **GitHub Copilot** — 读取已登录的 GitHub CLI（`gh`）
  - **Z.ai** — `Z_AI_API_KEY`
  - **OpenCode Go** — `OPENCODE_GO_WORKSPACE_ID` 与 `OPENCODE_GO_AUTH_COOKIE`
  - **DeepSeek** — `DEEPSEEK_API_KEY`（分别显示总余额、赠送余额、充值余额）
  - **Kimi (Moonshot)** — `MOONSHOT_API_KEY`（可选 `MOONSHOT_API_BASE`，默认 `https://api.moonshot.cn`）
  - **OpenRouter** — `OPENROUTER_API_KEY`（点数余额、Key 限额及今日/本周/本月用量）

#### 安装（Plasma 6）

```bash
kpackagetool6 -t Plasma/Applet -i plasma
# 若已安装需要更新：
# kpackagetool6 -t Plasma/Applet -u plasma
```

安装后在任务栏右键 → **添加部件** → 搜索 **AI Usage Indicator** 添加到面板。

#### 配置（Plasma 6）

在 `~/.config/ai-usage-indicator/env` 中配置所需的环境变量（切勿提交任何密钥）：

```env
DEEPSEEK_API_KEY=your_key_here
Z_AI_API_KEY=your_key_here
OPENCODE_GO_WORKSPACE_ID=your_workspace_id
OPENCODE_GO_AUTH_COOKIE=your_auth_cookie
CLAUDE_CODE_OAUTH_TOKEN=your_token_here
MOONSHOT_API_KEY=your_key_here
OPENROUTER_API_KEY=your_key_here
```

*（同时兼容读取 `~/.config/quota-glance/env`，`~/.config/ai-usage-indicator/env` 优先级更高。）*

> **Gemini CLI 说明：** 当 Gemini 的 access token 过期后，需要重新运行 `gemini` 刷新登录；如需自动刷新，可在上述 env 文件中可选配置 `GEMINI_OAUTH_CLIENT_ID` 与 `GEMINI_OAUTH_CLIENT_SECRET`。

### 📦 GNOME Shell 扩展（`extension/`）

适用于 GNOME 45+，支持 Codex 使用额度与 DeepSeek API 余额。

```bash
# 复制到 GNOME Shell 扩展目录
cp -r extension ~/.local/share/gnome-shell/extensions/ai-usage@gonwex-gmail.com

# 重启 GNOME Shell (X11: Alt+F2 → r; Wayland: 注销重新登录)

# 启用扩展
gnome-extensions enable ai-usage@gonwex-gmail.com
```

或直接安装 `ai-usage@gonwex-gmail.com.shell-extension.zip` 压缩包，在扩展设置中配置 API Key。

### 🙏 致谢 / 参考

本项目的 KDE Plasma 插件部分参考了 geequlim 开发的 [Quota Glance](https://github.com/geequlim/quota-glance)（GPL-3.0-or-later）。

### 📄 许可证

GPL-3.0-or-later，详见 [LICENSE](LICENSE)。
