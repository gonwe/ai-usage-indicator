import Adw from 'gi://Adw';
import Gio from 'gi://Gio';
import GLib from 'gi://GLib';
import Gtk from 'gi://Gtk';

import { ExtensionPreferences } from 'resource:///org/gnome/Shell/Extensions/js/extensions/prefs.js';

import { CodexProvider } from './providers/codex.js';
import { DeepSeekProvider } from './providers/deepseek.js';

const CODEX_AUTH_PATH = GLib.build_filenamev([
  GLib.get_home_dir(),
  '.codex',
  'auth.json',
]);

const DEEPSEEK_KEY_PATH = GLib.build_filenamev([
  GLib.get_home_dir(),
  '.config',
  'deepseek',
  'api_key',
]);

const DEEPSEEK_KEYS_URL = 'https://platform.deepseek.com/api_keys';
const TRAE_USAGE_URL = 'https://www.trae.ai/account-setting#usage';

export default class AiUsagePrefs extends ExtensionPreferences {
  fillPreferencesWindow(window) {
    const settings = this.getSettings();
    const extensionPath = this.dir?.get_path?.() ?? this.path ?? '';

    window.set_default_size(720, 640);

    const page = new Adw.PreferencesPage({
      title: 'AI Usage Indicator',
      icon_name: 'utilities-terminal-symbolic',
    });

    const displayGroup = new Adw.PreferencesGroup({
      title: '显示设置',
      description: '控制面板展示方式与刷新频率',
    });

    const showRemainingRow = new Adw.SwitchRow({
      title: '显示剩余额度',
      subtitle: '关闭后显示已使用百分比',
      active: settings.get_boolean('show-remaining'),
    });
    showRemainingRow.connect('notify::active', row => {
      settings.set_boolean('show-remaining', row.active);
    });
    displayGroup.add(showRemainingRow);

    const refreshRow = new Adw.ActionRow({
      title: '刷新间隔',
      subtitle: '后台自动刷新频率（秒）',
    });

    const adjustment = new Gtk.Adjustment({
      lower: 60,
      upper: 3600,
      step_increment: 30,
      page_increment: 60,
      value: settings.get_uint('refresh-interval'),
    });

    const spin = new Gtk.SpinButton({
      adjustment,
      numeric: true,
      valign: Gtk.Align.CENTER,
    });
    spin.connect('value-changed', widget => {
      settings.set_uint('refresh-interval', widget.get_value_as_int());
    });

    refreshRow.add_suffix(spin);
    refreshRow.activatable_widget = spin;
    displayGroup.add(refreshRow);

    const providerGroup = new Adw.PreferencesGroup({
      title: 'Provider 配置',
      description: '管理 Codex / DeepSeek 的认证、连通性和本地数据来源',
    });

    const codexPathRow = new Adw.ActionRow({
      title: 'Codex 认证文件',
      subtitle: CODEX_AUTH_PATH,
    });
    addButtons(codexPathRow, [
      createButton('打开目录', () => openPath(GLib.path_get_dirname(CODEX_AUTH_PATH))),
      createButton('测试', async button => {
        await runProviderTest(button, codexPathRow, async () => {
          const provider = new CodexProvider();
          try {
            const usage = await provider.fetchUsage();
            return `连接成功：${usage.email || '已登录'} · ${usage.planType || '未知套餐'}`;
          } finally {
            provider.destroy();
          }
        });
      }),
    ]);
    providerGroup.add(codexPathRow);

    const deepseekApiKeyRow = new Adw.ActionRow({
      title: 'DeepSeek API Key',
      subtitle: '优先使用这里填写的 Key，留空时回退到 ~/.config/deepseek/api_key',
    });

    const apiKeyEntry = new Gtk.PasswordEntry({
      text: settings.get_string('deepseek-api-key'),
      placeholder_text: 'sk-...',
      show_peek_icon: true,
      valign: Gtk.Align.CENTER,
      hexpand: true,
      width_chars: 30,
    });
    apiKeyEntry.connect('changed', widget => {
      settings.set_string('deepseek-api-key', widget.get_text().trim());
    });

    deepseekApiKeyRow.add_suffix(apiKeyEntry);
    deepseekApiKeyRow.activatable_widget = apiKeyEntry;
    providerGroup.add(deepseekApiKeyRow);

    const deepseekTestRow = new Adw.ActionRow({
      title: 'DeepSeek 网络测试',
      subtitle: getDeepSeekSourceSubtitle(settings),
    });
    addButtons(deepseekTestRow, [
      createButton('打开目录', () => openPath(GLib.path_get_dirname(DEEPSEEK_KEY_PATH))),
      createButton('测试', async button => {
        await runProviderTest(button, deepseekTestRow, async () => {
          const provider = new DeepSeekProvider(settings);
          try {
            const usage = await provider.fetchUsage();
            const balanceMetric = usage.metrics.find(metric => metric.id.endsWith('-total'));
            return [
              '连接成功',
              balanceMetric ? `余额 ${formatCurrency(balanceMetric.value, balanceMetric.currency)}` : '',
            ].filter(Boolean).join(' · ');
          } finally {
            provider.destroy();
          }
        });
      }),
    ]);
    providerGroup.add(deepseekTestRow);

    settings.connect('changed::deepseek-api-key', () => {
      deepseekTestRow.subtitle = getDeepSeekSourceSubtitle(settings);
    });

    const toolsGroup = new Adw.PreferencesGroup({
      title: '开发工具',
      description: '常用入口、源码位置和外部控制台',
    });

    const deepseekKeysRow = new Adw.ActionRow({
      title: 'DeepSeek API Keys 页面',
      subtitle: DEEPSEEK_KEYS_URL,
    });
    addButtons(deepseekKeysRow, [
      createButton('打开链接', () => openUri(DEEPSEEK_KEYS_URL)),
    ]);
    toolsGroup.add(deepseekKeysRow);

    const traeRow = new Adw.ActionRow({
      title: 'Trae Usage 页面',
      subtitle: '快速打开你提供的 Trae usage 链接',
    });
    addButtons(traeRow, [
      createButton('打开链接', () => openUri(TRAE_USAGE_URL)),
    ]);
    toolsGroup.add(traeRow);

    const extensionRow = new Adw.ActionRow({
      title: '扩展源码目录',
      subtitle: extensionPath || '当前环境未暴露扩展路径',
    });
    addButtons(extensionRow, [
      createButton('打开目录', () => {
        if (extensionPath) openPath(extensionPath);
      }),
    ]);
    toolsGroup.add(extensionRow);

    page.add(displayGroup);
    page.add(providerGroup);
    page.add(toolsGroup);
    window.add(page);
  }
}

function createButton(label, callback) {
  const button = new Gtk.Button({
    label,
    valign: Gtk.Align.CENTER,
  });

  button.connect('clicked', async widget => {
    try {
      await callback(widget);
    } catch (error) {
      console.error(`[AI Usage] Preferences button "${label}" failed: ${error}`);
    }
  });

  return button;
}

function addButtons(row, buttons) {
  const box = new Gtk.Box({
    orientation: Gtk.Orientation.HORIZONTAL,
    spacing: 6,
    valign: Gtk.Align.CENTER,
  });

  for (const button of buttons) {
    box.append(button);
  }

  row.add_suffix(box);
}

async function runProviderTest(button, row, runner) {
  const originalLabel = button.label;
  const originalSubtitle = row.subtitle;

  button.set_sensitive(false);
  button.label = '测试中...';
  row.subtitle = '正在测试网络请求...';

  try {
    row.subtitle = await runner();
  } catch (error) {
    row.subtitle = `测试失败：${error.message ?? error}`;
  } finally {
    button.set_sensitive(true);
    button.label = originalLabel;
    if (!row.subtitle) row.subtitle = originalSubtitle;
  }
}

function openPath(path) {
  openUri(GLib.filename_to_uri(path, null));
}

function openUri(uri) {
  Gio.AppInfo.launch_default_for_uri(uri, null);
}

function getDeepSeekSourceSubtitle(settings) {
  const fromSettings = settings.get_string('deepseek-api-key').trim();
  if (fromSettings) return '当前使用设置页里的 API Key';
  return `当前回退到文件：${DEEPSEEK_KEY_PATH}`;
}

function formatCurrency(value, currency) {
  const symbol = currency === 'USD' ? '$' : '¥';
  return `${symbol}${Number(value).toFixed(2)}`;
}
