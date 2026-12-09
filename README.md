# AI Usage Indicator

Desktop panel widgets for monitoring AI coding assistant rate-limit windows, model quotas, and API account balances.

<p align="center">
  <img src="https://img.shields.io/badge/License-GPL--3.0--or--later-blue?style=flat-square" alt="License">
  <img src="https://img.shields.io/badge/KDE%20Plasma-6-blue?style=flat-square&logo=kde" alt="KDE Plasma 6">
  <img src="https://img.shields.io/badge/GNOME-45%2B-blue?style=flat-square&logo=gnome" alt="GNOME 45+">
  <img src="https://img.shields.io/badge/Platform-Linux-blue?style=flat-square&logo=linux" alt="Linux">
</p>

[English](README.md) | [简体中文](README.zh-CN.md)

Maintainer: [gonwe](https://github.com/gonwe) · [Project standards](https://github.com/gonwe/gonwe/blob/main/PROJECT_STANDARDS.md)

---

## Overview

AI Usage Indicator brings real-time AI service usage limits and API credit balances directly to your Linux desktop panel. The repository ships two independent frontends:

- **KDE Plasma 6 Widget** (`plasma/`): Full-featured applet (`io.github.gonwe.aiusageindicator`) with multi-window panel readout, OriginOS-inspired popup cards, ring gauges, reset countdowns, in-UI credential settings, and 9 supported providers.
- **GNOME Shell Extension** (`extension/`): Lightweight top-panel indicator for GNOME 45+ supporting Codex and DeepSeek.

## Features

- **Multi-window panel readout**: Separate 5-hour and weekly quota display in stacked (two-line), inline (`5h 100% · 7d 46%`), or compact (`100%/46%`) styles, with configurable Antigravity core model group (Gemini, Claude/GPT, or both), optional panel icons, and per-window low-quota alerts.
- **Detailed quota dashboard**: OriginOS-inspired hero header, 2-column ring gauge grid for percentage windows, remaining/used breakdown, two-line reset timestamps with live countdowns, Codex reset-credit counts and expiry, itemized currency balances, and configurable popup columns.
- **OriginOS-style settings & credential management**: Grouped card-based **Sources**, **Panel Layout**, and **Credentials** settings; leave any credential blank to fall back to `~/.config/ai-usage-indicator/env`, environment variables, or CLI login files.
- **Zero-telemetry local execution**: All API queries run locally on your machine using your own credentials.

## Supported Providers

| Provider | Metrics | Credential Source |
| --- | --- | --- |
| **Codex** | 5h & 7d remaining/used %, reset countdown, credits, reset-credit count & expiry | Logged-in Codex CLI (`codex app-server` / `~/.codex/auth.json`) |
| **Claude Code** | 5h, 7d, 7d Opus, 7d Sonnet remaining/used %, extra usage | `~/.claude/.credentials.json` or `CLAUDE_CODE_OAUTH_TOKEN` |
| **Antigravity** | 5h & weekly remaining/used % per model group (Gemini, Claude/GPT) & reset countdown | Logged-in Antigravity CLI (`agy usage --json`, v1.5.22+) |
| **GitHub Copilot** | Premium interactions, chat, completions remaining % & counts | Logged-in GitHub CLI (`gh`) |
| **Z.ai** | 5h & 7d Coding Plan remaining/used % & token counts | `Z_AI_API_KEY` |
| **OpenCode Go** | 5h, 7d, monthly remaining/used % & reset countdown | `OPENCODE_GO_WORKSPACE_ID` & `OPENCODE_GO_AUTH_COOKIE` |
| **DeepSeek** | Total, granted, and topped-up balances (CNY/USD) | `DEEPSEEK_API_KEY` |
| **Kimi (Moonshot)** | Available, voucher, and cash balances (CNY/USD) | `MOONSHOT_API_KEY` |
| **OpenRouter** | Remaining credits, key limit %, daily/weekly/monthly usage | `OPENROUTER_API_KEY` |

## Requirements

- **KDE Plasma 6** (`kpackagetool6` / `plasmashell` 6.0+) and **Python 3.9+** for the Plasma widget.
- **GNOME Shell 45+** for the GNOME extension.
- Provider CLIs (`codex`, `agy`, `gh`, `claude`) are all optional and only required if you enable the corresponding provider.

## Installation

### KDE Plasma 6 (`plasma/`)

**Recommended (from GitHub Releases):**

Download `ai-usage-indicator-plasma-v1.2.0.plasmoid` from [GitHub Releases](https://github.com/gonwe/ai-usage-indicator/releases) and install it:

```bash
kpackagetool6 -t Plasma/Applet -i ai-usage-indicator-plasma-v1.2.0.plasmoid
# To upgrade an existing installation:
# kpackagetool6 -t Plasma/Applet -u ai-usage-indicator-plasma-v1.2.0.plasmoid
```

**From source:**

```bash
git clone https://github.com/gonwe/ai-usage-indicator.git
cd ai-usage-indicator
kpackagetool6 -t Plasma/Applet -i plasma
# To upgrade: kpackagetool6 -t Plasma/Applet -u plasma
```

After installation, right-click your Plasma panel, choose **Add Widgets...**, and search for **AI Usage Indicator**.

### GNOME Shell (`extension/`)

Download `ai-usage@gonwex-gmail.com.shell-extension.zip` from [GitHub Releases](https://github.com/gonwe/ai-usage-indicator/releases) or install from source:

```bash
cp -r extension ~/.local/share/gnome-shell/extensions/ai-usage@gonwex-gmail.com
gnome-extensions enable ai-usage@gonwex-gmail.com
```

Restart GNOME Shell before enabling the extension (on X11 press `Alt+F2`, then `r`; on Wayland sign out and back in), and configure keys in extension preferences.

## Configuration

You can configure credentials directly in the widget UI under **Settings → Credentials** (leave any field blank to fall back to defaults), or via environment files.

Precedence (highest to lowest):

1. Non-empty values entered in **Settings → Credentials** (stored in Plasma's local `0600` config file and read directly by `fetch.py`, never passed via CLI arguments)
2. `~/.config/ai-usage-indicator/env`
3. `~/.config/quota-glance/env`
4. System environment variables (`~/.config/environment.d/*.conf`, `/etc/environment`, process env)
5. Default CLI credential files (`~/.codex/auth.json`, `~/.claude/.credentials.json`, `agy`, `gh` CLI)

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
| `ANTIGRAVITY_CLI_PATH` | Antigravity | Optional | Custom path to the `agy` CLI binary (defaults to `agy` in `PATH` or `/usr/bin/agy`) |

### Setting up Antigravity

1. Install Antigravity CLI (`v1.5.22+`) and sign in with your Google account by running `agy`.
2. Verify that `agy usage --json` outputs your quota groups (note: `agy usage` is not available when signed in with a raw Gemini API key).
3. Enable **Antigravity** in the widget settings.

## Privacy & Security

- **Local-only processing**: All data collection and formatting run locally via `fetch.py`.
- **Read-only credentials**: Credential files (`~/.codex/auth.json`, `~/.claude/.credentials.json`) are never modified or written back.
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

- **How does Antigravity quota monitoring work?**
  It runs the official `agy usage --json` command (available in Antigravity CLI v1.5.22+) and displays the 5-hour and weekly limits for each model group. Google account sign-in is required; raw Gemini API key authentication is not supported by `agy usage`.

## Project Structure

```text
ai-usage-indicator/
├── .github/workflows/release.yml    # Automated Release packaging workflow
├── plasma/                          # KDE Plasma 6 widget (io.github.gonwe.aiusageindicator)
│   ├── metadata.json
│   └── contents/
│       ├── code/fetch.py            # Provider data collector
│       ├── config/                  # KConfig schema and config model
│       ├── icons/                   # Symbolic SVG provider icons
│       └── ui/                      # QML UI (main.qml, RingGauge.qml, GeneralConfig.qml, CredentialsConfig.qml)
├── extension/                       # GNOME Shell 45+ extension
├── LICENSE                          # GPL-3.0-or-later
├── README.md                        # English documentation
└── README.zh-CN.md                  # Simplified Chinese documentation
```

## Credits

The KDE Plasma widget is based on / references [Quota Glance](https://github.com/geequlim/quota-glance) by geequlim (GPL-3.0-or-later).

## License

GPL-3.0-or-later. See [LICENSE](LICENSE) for the full license text.
