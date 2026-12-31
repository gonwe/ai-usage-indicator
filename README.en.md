<div align="center">

# AI Usage Indicator

**Desktop panel widgets for monitoring AI coding assistant rate-limit windows, model quotas, and API account balances on Linux.**

[![Release](https://img.shields.io/github/v/release/gonwe/ai-usage-indicator?label=Release&color=415fff)](https://github.com/gonwe/ai-usage-indicator/releases)
[![License: GPL-3.0-or-later](https://img.shields.io/badge/License-GPL--3.0--or--later-blue.svg)](LICENSE)
[![KDE Plasma 6](https://img.shields.io/badge/KDE%20Plasma-6-1D99F3?logo=kde&logoColor=white)](plasma/)
[![GNOME 45+](https://img.shields.io/badge/GNOME-45%2B-4A86CF?logo=gnome&logoColor=white)](extension/)
[![Platform](https://img.shields.io/badge/Platform-Linux-333?logo=linux&logoColor=white)](#requirements)

[简体中文](README.md) | English

</div>

---

## Overview

**AI Usage Indicator** brings real-time AI service rate limits and API credit balances directly to your Linux desktop panel. The repository ships two independent frontends:

- **KDE Plasma 6 Widget** (`plasma/`, `io.github.gonwe.aiusageindicator`): Full-featured applet with multi-window panel readout, OriginOS-inspired popup cards, ring gauges, live reset countdowns, in-UI credential settings, and **9 supported providers**.
- **GNOME Shell Extension** (`extension/`): Lightweight top-panel indicator for GNOME 45+ supporting Codex and DeepSeek.

---

## Features

- **Multi-window panel readout**: Separate 5-hour and weekly quota display in stacked (`5h` / `7d`), inline (`5h 100% · 7d 46%`), or compact (`100%/46%`) styles, with configurable Antigravity model groups (Gemini, Claude/GPT, or both), optional panel icons, and per-window low-quota alerts.
- **Detailed quota dashboard**: OriginOS-inspired hero header, 2-column ring gauge grid, remaining/used breakdowns, live reset countdowns, Codex reset-credit counts and expiry, itemized currency balances, and configurable popup columns.
- **In-UI credential management**: Grouped **Sources**, **Panel Layout**, and **Credentials** cards; leave any field blank to fall back to `~/.config/ai-usage-indicator/env`, environment variables, or CLI login files.
- **Zero-telemetry local execution**: All API queries run locally via `fetch.py` directly against enabled providers; credential files are read-only.

---

## Supported Providers (9)

| Provider | Metrics | Credential Source |
| :--- | :--- | :--- |
| **Codex** | 5h & 7d remaining/used %, reset countdown, credits, reset-credit count & expiry | Logged-in Codex CLI (`codex app-server` / `~/.codex/auth.json`) |
| **Claude Code** | 5h, 7d, 7d Opus, 7d Sonnet remaining/used %, extra usage | `~/.claude/.credentials.json` or `CLAUDE_CODE_OAUTH_TOKEN` |
| **Antigravity** | 5h & weekly remaining/used % per model group (Gemini, Claude/GPT) & reset countdown | Logged-in Antigravity CLI (`agy usage --json`, v1.5.22+) |
| **GitHub Copilot** | Premium interactions, chat, completions remaining % & counts | Logged-in GitHub CLI (`gh`) |
| **Z.ai** | 5h & 7d Coding Plan remaining/used % & token counts | `Z_AI_API_KEY` |
| **OpenCode Go** | 5h, 7d, monthly remaining/used % & reset countdown | `OPENCODE_GO_WORKSPACE_ID` & `OPENCODE_GO_AUTH_COOKIE` |
| **DeepSeek** | Total, granted, and topped-up balances (CNY / USD) | `DEEPSEEK_API_KEY` |
| **Kimi (Moonshot)** | Available, voucher, and cash balances (CNY / USD) | `MOONSHOT_API_KEY` |
| **OpenRouter** | Remaining credits, key limit %, daily/weekly/monthly usage | `OPENROUTER_API_KEY` |

---

## Requirements

- **KDE Plasma 6** (`kpackagetool6` / `plasmashell` 6.0+) and **Python 3.9+** for the Plasma widget.
- **GNOME Shell 45+** for the GNOME extension.
- Provider CLIs (`codex`, `agy`, `gh`, `claude`) are optional and only needed when enabling the matching provider.

---

## Installation

### KDE Plasma 6 (Recommended)

Download the latest `.plasmoid` package from [GitHub Releases](https://github.com/gonwe/ai-usage-indicator/releases):

```bash
kpackagetool6 -t Plasma/Applet -i ai-usage-indicator-plasma-*.plasmoid
# Upgrade an existing installation:
kpackagetool6 -t Plasma/Applet -u ai-usage-indicator-plasma-*.plasmoid
```

Or install from source:

```bash
git clone https://github.com/gonwe/ai-usage-indicator.git
cd ai-usage-indicator
kpackagetool6 -t Plasma/Applet -i plasma
```

Right-click your Plasma panel → **Add Widgets...** → search for **AI Usage Indicator**.

### GNOME Shell 45+

Download `ai-usage@gonwex-gmail.com.shell-extension.zip` from [GitHub Releases](https://github.com/gonwe/ai-usage-indicator/releases) or install from source:

```bash
cp -r extension ~/.local/share/gnome-shell/extensions/ai-usage@gonwex-gmail.com
gnome-extensions enable ai-usage@gonwex-gmail.com
```

Restart GNOME Shell before enabling (X11: `Alt+F2` → `r`; Wayland: log out and back in), then configure keys in extension preferences.

---

## Configuration & Precedence

Configure credentials in **Settings → Credentials** (stored locally in Plasma's `0600` config file and read directly by `fetch.py`, never passed via CLI arguments), or leave blank to fall back in this order:

1. Non-empty values in **Settings → Credentials**
2. `~/.config/ai-usage-indicator/env`
3. `~/.config/quota-glance/env`
4. System environment variables (`~/.config/environment.d/*.conf`, `/etc/environment`, process env)
5. Default CLI credential files (`~/.codex/auth.json`, `~/.claude/.credentials.json`, `agy`, `gh`)

Supported variables: `DEEPSEEK_API_KEY`, `Z_AI_API_KEY`, `OPENCODE_GO_WORKSPACE_ID`, `OPENCODE_GO_AUTH_COOKIE`, `CLAUDE_CODE_OAUTH_TOKEN`, `MOONSHOT_API_KEY`, `MOONSHOT_API_BASE`, `OPENROUTER_API_KEY`, `ANTIGRAVITY_CLI_PATH`.

> **Antigravity note:** Requires Antigravity CLI `v1.5.22+` signed in with a Google account (`agy usage --json`). Raw Gemini API key login does not support `agy usage`.

---

## Troubleshooting

```bash
# Test data collection directly
python3 ~/.local/share/plasma/plasmoids/io.github.gonwe.aiusageindicator/contents/code/fetch.py --providers=codex | python3 -m json.tool

# Refresh Plasma panel after upgrading
systemctl --user restart plasma-plasmashell

# Preview widget in a standalone window
plasmawindowed io.github.gonwe.aiusageindicator
```

---

## Credits & License

- **Credits**: The KDE Plasma widget references [Quota Glance](https://github.com/geequlim/quota-glance) by geequlim (`GPL-3.0-or-later`).
- **License**: [GPL-3.0-or-later](LICENSE)
- **Maintainer**: [gonwe](https://github.com/gonwe) · [Project standards](https://github.com/gonwe/gonwe/blob/main/PROJECT_STANDARDS.md)
