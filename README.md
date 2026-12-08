# AI Usage Indicator

[English](#ai-usage-indicator) | [简体中文](#简体中文)

Maintainer: [gonwe](https://github.com/gonwe) · [Project standards](https://github.com/gonwe/gonwe/blob/main/PROJECT_STANDARDS.md)

A GNOME Shell extension for displaying AI API usage quotas and balances in the top panel. Supports Codex usage and DeepSeek API balance. Built with GJS and GLib/Gio; the existing project targets GNOME 45+.

## Installation

```bash
cp -r extension ~/.local/share/gnome-shell/extensions/ai-usage@gonwex-gmail.com
gnome-extensions enable ai-usage@gonwex-gmail.com
```

Restart GNOME Shell before enabling the extension (on X11 use Alt+F2, then r; on Wayland sign out and back in). Alternatively install the existing extension ZIP archive.

## Configuration

Open extension preferences and configure the Codex and DeepSeek API keys. Never commit your API keys.

## License

MIT © Gonwe.

## 简体中文

GNOME Shell 扩展 — 在顶部面板实时显示 AI API 使用额度。

<p align="center">
  <img src="https://img.shields.io/badge/License-MIT-blue?style=flat-square">
  <img src="https://img.shields.io/badge/GNOME-45%2B-blue?style=flat-square&logo=gnome">
  <img src="https://img.shields.io/badge/Platform-Linux-blue?style=flat-square&logo=linux">
</p>

### ✨ 功能

- 📊 显示 Codex 使用额度
- 💰 显示 DeepSeek API 余额
- 🎨 集成 GNOME 顶部面板

### 📦 安装

```bash
# 复制到 GNOME Shell 扩展目录
cp -r extension ~/.local/share/gnome-shell/extensions/ai-usage@gonwex-gmail.com

# 重启 GNOME Shell (X11: Alt+F2 → r; Wayland: 注销重新登录)

# 启用扩展
gnome-extensions enable ai-usage@gonwex-gmail.com
```

或直接安装 `ai-usage@gonwex-gmail.com.shell-extension.zip` 压缩包。

### ⚙️ 配置

打开 GNOME 扩展设置，配置 API Key：

- **Codex API Key** — 从 Codex 设置获取
- **DeepSeek API Key** — 从 DeepSeek 控制台获取

### 🛠 技术栈

- GNOME Shell Extension API
- GJS (GNOME JavaScript)
- GLib/Gio

### 📄 License

MIT © Gonwe
