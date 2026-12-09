# AI Usage Indicator

Desktop panel widgets for monitoring AI coding assistant rate-limit windows, model quotas, and API account balances.

<p align="center">
  <img src="https://img.shields.io/badge/License-GPL--3.0--or--later-blue?style=flat-square" alt="License">
  <img src="https://img.shields.io/badge/KDE%20Plasma-6-blue?style=flat-square&logo=kde" alt="KDE Plasma 6">
  <img src="https://img.shields.io/badge/GNOME-45%2B-blue?style=flat-square&logo=gnome" alt="GNOME 45+">
  <img src="https://img.shields.io/badge/Platform-Linux-blue?style=flat-square&logo=linux" alt="Linux">
</p>

[English](#overview) | [简体中文](#简体中文)

Maintainer: [gonwe](https://github.com/gonwe) · [Project standards](https://github.com/gonwe/gonwe/blob/main/PROJECT_STANDARDS.md)

---

## Overview

AI Usage Indicator brings real-time AI service usage limits and API credit balances directly to your Linux desktop panel. The repository ships two independent frontends:

- **KDE Plasma 6 Widget** (`plasma/`): Full-featured applet (`io.github.gonwe.aiusageindicator`) with multi-window panel readout, OriginOS-inspired popup cards, ring gauges, reset countdowns, and 9 supported providers.
- **GNOME Shell Extension** (`extension/`): Lightweight top-panel indicator for GNOME 45+ supporting Codex and DeepSeek.

## Features

- **Multi-window panel readout**: Display all quota windows simultaneously (e.g., `100%/46%` for 5-hour and 7-day limits) or switch to primary-only mode, with optional panel icons and low-quota color alerts.
- **Detailed quota dashboard**: OriginOS-inspired hero header, animated ring gauges for percentage windows, remaining/used breakdown, exact local reset timestamps with live countdowns, Codex reset-credit counts and expiry, and itemized currency balances.
- **Unified environment configuration**: Reads credentials from `~/.config/ai-usage-indicator/env` (with backward compatibility for `~/.config/quota-glance/env`).
- **Zero-telemetry local execution**: All API queries run locally on your machine using your own credentials.

## Supported Providers

| Provider | Metrics | Credential Source |
| --- | --- | --- |
| **Codex** | 5h & 7d remaining/used %, reset countdown, credits, reset-credit count & expiry | Logged-in Codex CLI (`codex app-server` / `~/.codex/auth.json`) |
| **Claude Code** | 5h, 7d, 7d Opus, 7d Sonnet remaining/used %, extra usage | `~/.claude/.credentials.json` or `CLAUDE_CODE_OAUTH_TOKEN` |
| **Gemini CLI** | Per-model remaining/used % quota & reset time | `~/.gemini/oauth_creds.json` |
| **GitHub Copilot** | Premium interactions, chat, completions remaining % & counts | Logged-in GitHub CLI (`gh`) |
| **Z.ai** | 5h & 7d Coding Plan remaining/used % & token counts | `Z_AI_API_KEY` |
| **OpenCode Go** | 5h, 7d, monthly remaining/used % & reset countdown | `OPENCODE_GO_WORKSPACE_ID` & `OPENCODE_GO_AUTH_COOKIE` |
| **DeepSeek** | Total, granted, and topped-up balances (CNY/USD) | `DEEPSEEK_API_KEY` |
| **Kimi (Moonshot)** | Available, voucher, and cash balances (CNY/USD) | `MOONSHOT_API_KEY` |
| **OpenRouter** | Remaining credits, key limit %, daily/weekly/monthly usage | `OPENROUTER_API_KEY` |

## Requirements

- **KDE Plasma 6** (`kpackagetool6` / `plasmashell` 6.0+) and **Python 3.9+** for the Plasma widget.
- **GNOME Shell 45+** for the GNOME extension.
- Provider CLIs (`codex`, `gh`, `claude`, `gemini`) are all optional and only required if you enable the corresponding provider.

## Installation

### KDE Plasma 6 (`plasma/`)

```bash
git clone https://github.com/gonwe/ai-usage-indicator.git
cd ai-usage-indicator
kpackagetool6 -t Plasma/Applet -i plasma
```

To upgrade an existing installation:

```bash
kpackagetool6 -t Plasma/Applet -u plasma
```

After installation, right-click your Plasma panel, choose **Add Widgets...**, and search for **AI Usage Indicator**.

### GNOME Shell (`extension/`)

```bash
cp -r extension ~/.local/share/gnome-shell/extensions/ai-usage@gonwex-gmail.com
gnome-extensions enable ai-usage@gonwex-gmail.com
```

Restart GNOME Shell before enabling the extension (on X11 press `Alt+F2`, then `r`; on Wayland sign out and back in). Alternatively install `ai-usage@gonwex-gmail.com.shell-extension.zip` and configure keys in extension preferences.

## Configuration

You can configure credentials directly in the widget UI under **Settings → Credentials** (leave any field blank to fall back to defaults), or via environment files.

Precedence (highest to lowest):

1. Non-empty values entered in **Settings → Credentials** (stored in Plasma's local `0600` config file and read directly by `fetch.py`, never passed via CLI arguments)
2. `~/.config/ai-usage-indicator/env`
3. `~/.config/quota-glance/env`
4. System environment variables (`~/.config/environment.d/*.conf`, `/etc/environment`, process env)
5. Default CLI credential files (`~/.codex/auth.json`, `~/.claude/.credentials.json`, `~/.gemini/oauth_creds.json`, `gh` CLI)

If you prefer environment files, create `~/.config/ai-usage-indicator/env` (never commit this file):

| Variable | Provider | Required | Description |
| --- | --- | --- | --- |
| `DEEPSEEK_API_KEY` | DeepSeek | For DeepSeek | DeepSeek API key |
| `Z_AI_API_KEY` | Z.ai | For Z.ai | Z.ai API key |
| `OPENCODE_GO_WORKSPACE_ID` | OpenCode Go | For OpenCode Go | Workspace ID from OpenCode Go URL |
| `OPENCODE_GO_AUTH_COOKIE` | OpenCode Go | For OpenCode Go | Session cookie (`auth=...` or full cookie) |
| `CLAUDE_CODE_OAUTH_TOKEN` | Claude Code | Optional | Overrides `~/.claude/.credentials.json` |
| `MOONSHOT_API_KEY` | Kimi | For Kimi | Moonshot API key |
| `MOONSHOT_API_BASE` | Kimi | Optional | API base URL (defaults to `https://api.moonshot.cn`; `.ai` uses USD) |
| `OPENROUTER_API_KEY` | OpenRouter | For OpenRouter | OpenRouter API key |
| `GEMINI_OAUTH_CLIENT_ID` | Gemini CLI | Optional | OAuth client ID for automatic in-memory token refresh |
| `GEMINI_OAUTH_CLIENT_SECRET` | Gemini CLI | Optional | OAuth client secret for automatic in-memory token refresh |

### Setting up Gemini CLI

1. Install the official CLI: `npm install -g @google/gemini-cli`
2. Run `gemini` and choose **Login with Google**.
3. Credentials are stored in `~/.gemini/oauth_creds.json`.
4. Enable **Gemini CLI** in the widget settings. When the access token expires, re-run `gemini` to refresh it, or optionally set `GEMINI_OAUTH_CLIENT_ID` and `GEMINI_OAUTH_CLIENT_SECRET` in your env file for automatic in-memory refresh.

## Privacy & Security

- **Local-only processing**: All data collection and formatting run locally via `fetch.py`.
- **Read-only credentials**: Credential files (`~/.codex/auth.json`, `~/.claude/.credentials.json`, `~/.gemini/oauth_creds.json`) are never modified or written back.
- **Direct provider requests**: Network calls go only to the official endpoints of the providers you enable.
- **No telemetry**: No analytics, tracking, or third-party relays are included. Never commit `.env` or credential files.

## Troubleshooting

- **Test data collection directly**:
  ```bash
  python3 ~/.local/share/plasma/plasmoids/io.github.gonwe.aiusageindicator/contents/code/fetch.py --providers=codex | python3 -m json.tool
  ```
- **Widget UI does not update after upgrade**:
  ```bash
  systemctl --user restart plasma-plasmashell
  ```
- **Preview in a standalone window**:
  ```bash
  plasmawindowed io.github.gonwe.aiusageindicator
  ```

## FAQ

- **Why is Antigravity not supported?**
  Antigravity does not expose a public or documented quota API. Retrieving its quota would require extracting internal local language-server CSRF tokens to bypass local access controls, which this project will not do.
- **Are Gemini CLI and Antigravity quotas the same?**
  No. Gemini CLI quotas are tied to Google Cloud Code Assist (`~/.gemini/oauth_creds.json`) and are generally accounted separately from Antigravity quotas.

## Project Structure

```text
ai-usage-indicator/
├── plasma/                          # KDE Plasma 6 widget (io.github.gonwe.aiusageindicator)
│   ├── metadata.json
│   └── contents/
│       ├── code/fetch.py            # Provider data collector
│       ├── config/                  # KConfig schema and config model
│       ├── icons/                   # Symbolic SVG provider icons
│       └── ui/                      # QML UI (main.qml, RingGauge.qml, GeneralConfig.qml)
├── extension/                       # GNOME Shell 45+ extension
├── LICENSE                          # GPL-3.0-or-later
└── README.md
```

## Credits

The KDE Plasma widget is based on / references [Quota Glance](https://github.com/geequlim/quota-glance) by geequlim (GPL-3.0-or-later).

## License

GPL-3.0-or-later. See [LICENSE](LICENSE) for the full license text.

---

## 简体中文

在 Linux 桌面面板实时显示 AI 编程助手的限流周期、模型配额与 API 账户余额。本仓库同时提供 **KDE Plasma 6 插件**（`plasma/`）和 **GNOME Shell 扩展**（`extension/`）。

### 功能特性

- **面板多窗口显示**：支持在任务栏同时显示多个时间窗口（如 5 小时 / 7 天限额显示为 `100%/46%`），也可切换为仅显示主要值，并支持开关面板图标与低额度警告色。
- **详细额度弹窗**：采用 OriginOS 风格视觉设计，包含顶部状态横幅、环形进度条、剩余与已用比例、精确本地重置时间与实时倒计时、Codex 重置次数与到期时间、余额分项卡片。
- **统一环境配置**：读取 `~/.config/ai-usage-indicator/env`（兼容读取 `~/.config/quota-glance/env`，前者优先级更高）。
- **纯本地运行**：无任何遥测，所有请求仅在本地直接发往对应服务商接口。

### 支持的数据来源

| 数据来源 | 显示指标 | 凭据来源 |
| --- | --- | --- |
| **Codex** | 5 小时 / 7 天剩余与已用比例、重置倒计时、点数、重置次数与最近到期时间 | 已登录的 Codex CLI（`codex app-server` / `~/.codex/auth.json`） |
| **Claude Code** | 5 小时、7 天、7 天 Opus、7 天 Sonnet 剩余与已用比例、额外用量 | `~/.claude/.credentials.json` 或 `CLAUDE_CODE_OAUTH_TOKEN` |
| **Gemini CLI** | 各模型剩余与已用配额及重置时间 | `~/.gemini/oauth_creds.json` |
| **GitHub Copilot** | 高级请求、对话、代码补全剩余比例与次数 | 已登录的 GitHub CLI（`gh`） |
| **Z.ai** | 5 小时 / 7 天 Coding Plan 剩余与已用比例、Token 用量 | `Z_AI_API_KEY` |
| **OpenCode Go** | 5 小时、7 天、月度剩余与已用比例、重置倒计时 | `OPENCODE_GO_WORKSPACE_ID` 与 `OPENCODE_GO_AUTH_COOKIE` |
| **DeepSeek** | 总余额、赠送余额、充值余额（CNY/USD） | `DEEPSEEK_API_KEY` |
| **Kimi (Moonshot)** | 可用余额、代金券余额、现金余额（CNY/USD） | `MOONSHOT_API_KEY` |
| **OpenRouter** | 剩余点数、Key 限额比例、今日 / 本周 / 本月用量 | `OPENROUTER_API_KEY` |

### 环境要求

- **KDE Plasma 插件**：KDE Plasma 6（`kpackagetool6` / `plasmashell` 6.0+）、Python 3.9+。
- **GNOME 扩展**：GNOME Shell 45+。
- 各服务商 CLI（`codex`、`gh`、`claude`、`gemini`）均为可选，仅在启用对应来源时需要。

### 安装方式

#### KDE Plasma 6（`plasma/`）

```bash
git clone https://github.com/gonwe/ai-usage-indicator.git
cd ai-usage-indicator
kpackagetool6 -t Plasma/Applet -i plasma
```

升级已安装的插件：

```bash
kpackagetool6 -t Plasma/Applet -u plasma
```

安装后在桌面任务栏右键 → **添加部件** → 搜索 **AI Usage Indicator** 并添加到面板。

#### GNOME Shell（`extension/`）

```bash
cp -r extension ~/.local/share/gnome-shell/extensions/ai-usage@gonwex-gmail.com
gnome-extensions enable ai-usage@gonwex-gmail.com
```

启用前请重启 GNOME Shell（X11 下按 `Alt+F2` 输入 `r`；Wayland 下注销重新登录），或直接安装 `ai-usage@gonwex-gmail.com.shell-extension.zip`。

### 配置说明

你可以直接在插件的 **设置 → 凭据设置** 中填写各项 API Key、Token、Cookie 或凭据文件路径；**留空时将自动回退**到环境变量或各 CLI 的默认登录凭据。

凭据优先级（从高到低）：

1. **设置 → 凭据设置** 中填写的非空值（由 Plasma 保存在本地 `0600` 权限的配置文件中，由 `fetch.py` 直接读取，绝不通过命令行参数传递）
2. `~/.config/ai-usage-indicator/env`
3. `~/.config/quota-glance/env`
4. 系统环境变量（`~/.config/environment.d/*.conf`、`/etc/environment`、进程环境）
5. 各 CLI 默认凭据文件（`~/.codex/auth.json`、`~/.claude/.credentials.json`、`~/.gemini/oauth_creds.json`、`gh` CLI）

若偏好使用环境变量文件，可在 `~/.config/ai-usage-indicator/env` 中写入所需变量（切勿提交任何密钥文件）：

| 变量名 | 所属来源 | 是否必需 | 说明 |
| --- | --- | --- | --- |
| `DEEPSEEK_API_KEY` | DeepSeek | 启用时必需 | DeepSeek API Key |
| `Z_AI_API_KEY` | Z.ai | 启用时必需 | Z.ai API Key |
| `OPENCODE_GO_WORKSPACE_ID` | OpenCode Go | 启用时必需 | OpenCode Go 工作区 ID |
| `OPENCODE_GO_AUTH_COOKIE` | OpenCode Go | 启用时必需 | 登录 Cookie（`auth=...` 或完整 Cookie） |
| `CLAUDE_CODE_OAUTH_TOKEN` | Claude Code | 可选 | 覆盖 `~/.claude/.credentials.json` 中的令牌 |
| `MOONSHOT_API_KEY` | Kimi | 启用时必需 | Moonshot API Key |
| `MOONSHOT_API_BASE` | Kimi | 可选 | API 地址前缀（默认 `https://api.moonshot.cn`，含 `.ai` 时使用 USD） |
| `OPENROUTER_API_KEY` | OpenRouter | 启用时必需 | OpenRouter API Key |
| `GEMINI_OAUTH_CLIENT_ID` | Gemini CLI | 可选 | 用于内存自动刷新 Gemini 令牌的 OAuth Client ID |
| `GEMINI_OAUTH_CLIENT_SECRET` | Gemini CLI | 可选 | 用于内存自动刷新 Gemini 令牌的 OAuth Client Secret |

#### 配置 Gemini CLI

1. 安装官方 CLI：`npm install -g @google/gemini-cli`
2. 运行 `gemini` 并选择 **Login with Google** 完成登录。
3. 凭据将保存在 `~/.gemini/oauth_creds.json`。
4. 在插件设置中勾选 **Gemini CLI**。当 access token 过期后，需重新运行 `gemini` 刷新登录；如需自动刷新，可在 env 文件中可选配置 `GEMINI_OAUTH_CLIENT_ID` 与 `GEMINI_OAUTH_CLIENT_SECRET`。

### 隐私与安全

- **仅本地处理**：数据采集与格式化全部由本地 `fetch.py` 执行。
- **凭据只读**：不会修改或回写 `~/.codex/auth.json`、`~/.claude/.credentials.json`、`~/.gemini/oauth_creds.json` 等凭据文件。
- **直连官方接口**：仅请求你启用的服务商官方 API，无第三方中转或遥测统计。

### 故障排查

- **手动调试数据采集**：
  ```bash
  python3 ~/.local/share/plasma/plasmoids/io.github.gonwe.aiusageindicator/contents/code/fetch.py --providers=codex | python3 -m json.tool
  ```
- **升级后界面未刷新**：
  ```bash
  systemctl --user restart plasma-plasmashell
  ```
- **独立窗口预览插件**：
  ```bash
  plasmawindowed io.github.gonwe.aiusageindicator
  ```

### 常见问题

- **为什么不支持 Antigravity？**
  Antigravity 目前没有公开或文档化的额度查询 API，网上的查询方式需要读取本地语言服务进程的 CSRF 令牌来调用内部 RPC，属于绕过本地访问保护，因此本项目不予实现。
- **Gemini CLI 的额度和 Antigravity 是一样的吗？**
  一般不是同一个。Gemini CLI 额度绑定在 Google Cloud Code Assist（`~/.gemini/oauth_creds.json`），通常与 Antigravity 的额度分开计算。

### 项目结构

```text
ai-usage-indicator/
├── plasma/                          # KDE Plasma 6 插件（io.github.gonwe.aiusageindicator）
│   ├── metadata.json
│   └── contents/
│       ├── code/fetch.py            # 各服务商数据采集脚本
│       ├── config/                  # 配置架构与选项定义
│       ├── icons/                   # 单色 SVG 服务图标
│       └── ui/                      # QML 界面（main.qml、RingGauge.qml、GeneralConfig.qml）
├── extension/                       # GNOME Shell 45+ 扩展
├── LICENSE                          # GPL-3.0-or-later 许可证
└── README.md
```

### 致谢

本项目的 KDE Plasma 插件部分参考了 geequlim 开发的 [Quota Glance](https://github.com/geequlim/quota-glance)（GPL-3.0-or-later）。

### 许可证

GPL-3.0-or-later，完整文本见 [LICENSE](LICENSE)。
