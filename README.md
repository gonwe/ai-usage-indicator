<div align="center">

# AI Usage Indicator

**在 Linux 桌面面板实时监控 AI 编程助手限流周期、模型配额与 API 账户余额**

[![Release](https://img.shields.io/github/v/release/gonwe/ai-usage-indicator?label=Release&color=415fff)](https://github.com/gonwe/ai-usage-indicator/releases)
[![License: GPL-3.0-or-later](https://img.shields.io/badge/License-GPL--3.0--or--later-blue.svg)](LICENSE)
[![KDE Plasma 6](https://img.shields.io/badge/KDE%20Plasma-6-1D99F3?logo=kde&logoColor=white)](plasma/)
[![GNOME 45+](https://img.shields.io/badge/GNOME-45%2B-4A86CF?logo=gnome&logoColor=white)](extension/)
[![Platform](https://img.shields.io/badge/Platform-Linux-333?logo=linux&logoColor=white)](#环境要求)

简体中文 | [English](README.en.md)

</div>

---

## 概览

**AI Usage Indicator** 将主流 AI 编程助手的 5 小时 / 周限流窗口与 API 账户余额直接带入 Linux 桌面任务栏。本仓库包含两个独立前端实现：

- **KDE Plasma 6 面板部件**（`plasma/`，`io.github.gonwe.aiusageindicator`）：旗舰版本，提供多窗口面板读数、OriginOS 风格弹窗卡片、双列环形进度条、实时重置倒计时与图形化凭据管理，支持 **9 个数据来源**。
- **GNOME Shell 扩展**（`extension/`）：面向 GNOME 45+ 的轻量顶部面板指示器，支持 Codex 与 DeepSeek。

---

## 核心特性

- **多窗口面板读数**：将 5 小时与 7 天额度分开展示，支持双行堆叠（`5h` / `7d`）、单行分隔（`5h 100% · 7d 46%`）和极简斜杠（`100%/46%`）三种风格；支持选择 Antigravity 核心模型组（Gemini 优先 / Claude & GPT 优先 / 两组概览）与分窗口低额度预警。
- **可视化额度看板弹窗**：顶部渐变横幅、双列环形进度条网格、剩余/已用比例明细、防断行重置时间与实时倒计时、Codex 重置点数与到期提醒、主次分明的货币余额卡片，并支持自定义弹窗列数。
- **开箱即用的凭据管理**：图形化 **来源设置 / 状态栏布局 / 凭据设置**，支持直接在界面填写（Plasma 本地 `0600` 权限存储），留空自动回退至环境变量文件或各 CLI 默认凭据。
- **纯本地、零遥测**：全部请求由本地 `fetch.py` 直连你启用的服务商官方 API，不修改原有 CLI 凭据文件，无任何第三方中转或统计。

---

## 支持的数据来源（9 个）

| 数据来源 | 监控指标 | 凭据来源 |
| :--- | :--- | :--- |
| **Codex** | 5 小时 / 7 天剩余与已用比例、重置倒计时、点数、重置次数与到期时间 | 已登录的 Codex CLI（`codex app-server` / `~/.codex/auth.json`） |
| **Claude Code** | 5 小时、7 天、7 天 Opus、7 天 Sonnet 剩余/已用比例与额外用量 | `~/.claude/.credentials.json` 或 `CLAUDE_CODE_OAUTH_TOKEN` |
| **Antigravity** | Gemini、Claude/GPT 等各模型组 5 小时与 7 天剩余/已用比例及重置倒计时 | 已登录的 Antigravity CLI（`agy usage --json`，v1.5.22+） |
| **GitHub Copilot** | 高级请求、对话、代码补全剩余比例与次数 | 已登录的 GitHub CLI（`gh`） |
| **Z.ai** | 5 小时 / 7 天 Coding Plan 剩余与已用比例、Token 用量 | `Z_AI_API_KEY` |
| **OpenCode Go** | 5 小时、7 天、月度剩余与已用比例、重置倒计时 | `OPENCODE_GO_WORKSPACE_ID` 与 `OPENCODE_GO_AUTH_COOKIE` |
| **DeepSeek** | 总余额、赠送余额、充值余额（CNY / USD） | `DEEPSEEK_API_KEY` |
| **Kimi (Moonshot)** | 可用余额、代金券余额、现金余额（CNY / USD） | `MOONSHOT_API_KEY` |
| **OpenRouter** | 剩余点数、Key 限额比例、今日 / 本周 / 本月用量 | `OPENROUTER_API_KEY` |

---

## 环境要求

- **KDE Plasma 6 插件**：KDE Plasma 6（`kpackagetool6` / `plasmashell` 6.0+）、Python 3.9+。
- **GNOME 扩展**：GNOME Shell 45+。
- 各服务商 CLI（`codex`、`agy`、`gh`、`claude`）均为可选，仅在启用对应来源时需要。

---

## 安装方式

### KDE Plasma 6（推荐）

前往 [GitHub Releases](https://github.com/gonwe/ai-usage-indicator/releases) 下载最新的 `.plasmoid` 安装包：

```bash
kpackagetool6 -t Plasma/Applet -i ai-usage-indicator-plasma-*.plasmoid
# 升级已有安装：
kpackagetool6 -t Plasma/Applet -u ai-usage-indicator-plasma-*.plasmoid
```

或从源码安装：

```bash
git clone https://github.com/gonwe/ai-usage-indicator.git
cd ai-usage-indicator
kpackagetool6 -t Plasma/Applet -i plasma
# 升级：kpackagetool6 -t Plasma/Applet -u plasma
```

安装后右键任务栏 → **添加或管理部件** → 搜索 **AI Usage Indicator** 拖入面板即可。

### GNOME Shell 45+

从 [GitHub Releases](https://github.com/gonwe/ai-usage-indicator/releases) 下载 `ai-usage@gonwex-gmail.com.shell-extension.zip` 安装，或从源码手动安装：

```bash
cp -r extension ~/.local/share/gnome-shell/extensions/ai-usage@gonwex-gmail.com
gnome-extensions enable ai-usage@gonwex-gmail.com
```

> 启用前请重启 GNOME Shell（X11 下按 `Alt+F2` 输入 `r`；Wayland 下注销重新登录），并在扩展设置中填写 API Key。

---

## 凭据配置与优先级

你可以直接在插件 **设置 → 凭据设置** 填写各项凭据，留空时将按以下优先级自动回退（高 → 低）：

1. **插件设置页填写的非空值**（保存在 Plasma 本地 `0600` 配置文件中，由 `fetch.py` 直接读取，绝不通过命令行参数传递）
2. `~/.config/ai-usage-indicator/env`
3. `~/.config/quota-glance/env`
4. 系统环境变量（`~/.config/environment.d/*.conf`、`/etc/environment`、进程环境）
5. 各 CLI 默认凭据文件（`~/.codex/auth.json`、`~/.claude/.credentials.json`、`agy`、`gh` CLI）

<details>
<summary><b>查看全部支持的环境变量列表</b></summary>

| 变量名 | 所属来源 | 是否必需 | 说明 |
| :--- | :--- | :--- | :--- |
| `DEEPSEEK_API_KEY` | DeepSeek | 启用时必需 | DeepSeek API Key |
| `Z_AI_API_KEY` | Z.ai | 启用时必需 | Z.ai API Key |
| `OPENCODE_GO_WORKSPACE_ID` | OpenCode Go | 启用时必需 | OpenCode Go 工作区 ID |
| `OPENCODE_GO_AUTH_COOKIE` | OpenCode Go | 启用时必需 | 登录 Cookie（`auth=...` 或完整 Cookie） |
| `CLAUDE_CODE_OAUTH_TOKEN` | Claude Code | 可选 | 覆盖 `~/.claude/.credentials.json` 中的令牌 |
| `MOONSHOT_API_KEY` | Kimi | 启用时必需 | Moonshot API Key |
| `MOONSHOT_API_BASE` | Kimi | 可选 | API 地址前缀（默认 `https://api.moonshot.cn`，含 `.ai` 时使用 USD） |
| `OPENROUTER_API_KEY` | OpenRouter | 启用时必需 | OpenRouter API Key |
| `ANTIGRAVITY_CLI_PATH` | Antigravity | 可选 | 自定义 `agy` 可执行文件路径（默认查找 `PATH` 或 `/usr/bin/agy`） |

</details>

### 配置 Antigravity 说明

1. 安装 Antigravity CLI（`v1.5.22+`）并运行 `agy` 使用 Google 账号登录。
2. 确认终端运行 `agy usage --json` 能正常输出配额（注意：纯 Gemini API Key 登录不支持 `agy usage`）。
3. 在插件设置中勾选 **Antigravity** 即可。

---

## 故障排查

```bash
# 手动调试单个来源的采集输出
python3 ~/.local/share/plasma/plasmoids/io.github.gonwe.aiusageindicator/contents/code/fetch.py --providers=codex | python3 -m json.tool

# 升级插件后强制刷新 Plasma 面板
systemctl --user restart plasma-plasmashell

# 在独立窗口中预览和调试部件
plasmawindowed io.github.gonwe.aiusageindicator
```

---

## 项目结构

```text
ai-usage-indicator/
├── .github/workflows/release.yml    # GitHub Releases 自动打包发布工作流
├── plasma/                          # KDE Plasma 6 面板部件（io.github.gonwe.aiusageindicator）
│   ├── metadata.json
│   └── contents/
│       ├── code/fetch.py            # 各服务商本地数据采集脚本
│       ├── config/                  # KConfig 配置定义
│       ├── icons/                   # 单色 SVG 服务图标
│       └── ui/                      # QML 界面（main.qml / RingGauge.qml / 配置页）
├── extension/                       # GNOME Shell 45+ 扩展
├── LICENSE                          # GPL-3.0-or-later
├── README.md                        # 简体中文文档
└── README.en.md                     # English documentation
```

---

## 致谢与许可证

- **致谢**：KDE Plasma 插件部分参考了 geequlim 开发的 [Quota Glance](https://github.com/geequlim/quota-glance)（GPL-3.0-or-later）。
- **许可证**：[GPL-3.0-or-later](LICENSE)
- **维护者**：[gonwe](https://github.com/gonwe) · [项目规范](https://github.com/gonwe/gonwe/blob/main/PROJECT_STANDARDS.md)
