import Clutter from 'gi://Clutter';
import Gio from 'gi://Gio';
import GLib from 'gi://GLib';
import GObject from 'gi://GObject';
import St from 'gi://St';

import { Extension } from 'resource:///org/gnome/shell/extensions/extension.js';
import * as Main from 'resource:///org/gnome/shell/ui/main.js';
import * as PanelMenu from 'resource:///org/gnome/shell/ui/panelMenu.js';
import * as PopupMenu from 'resource:///org/gnome/shell/ui/popupMenu.js';

import { CodexProvider } from './providers/codex.js';
import { DeepSeekProvider } from './providers/deepseek.js';

const PANEL_ICON_SIZE = 16;
const PROGRESS_BAR_WIDTH = 320;
const PROGRESS_BAR_HEIGHT = 7;
const TRAE_USAGE_URL = 'https://www.trae.ai/account-setting?user_id=7585383767214408721&username=gonwe&product=trae#usage';

const AiUsageIndicator = GObject.registerClass(
class AiUsageIndicator extends PanelMenu.Button {
  _init(extension) {
    super._init(0.5, 'AI Usage Indicator');

    this._extension = extension;
    this._settings = extension.getSettings();
    this._codex = new CodexProvider();
    this._deepseek = new DeepSeekProvider(this._settings);

    this._refreshing = false;
    this._lastProviders = [];
    this._lastUpdated = null;
    this._timerId = null;
    this._settingsSignals = [];

    this.menu.box.add_style_class_name('ai-usage-menu');

    const box = new St.BoxLayout({
      style_class: 'panel-status-menu-box ai-panel-root',
      style: 'spacing: 6px;',
    });

    const codexGroup = new St.BoxLayout({
      style_class: 'ai-panel-group',
      style: 'spacing: 4px;',
    });
    const deepseekGroup = new St.BoxLayout({
      style_class: 'ai-panel-group',
      style: 'spacing: 4px;',
    });

    this._codexIcon = new St.Icon({
      gicon: Gio.icon_new_for_string(GLib.build_filenamev([
        extension.path, 'icons', 'codex.png',
      ])),
      icon_size: PANEL_ICON_SIZE,
      style_class: 'system-status-icon ai-panel-icon',
      y_align: Clutter.ActorAlign.CENTER,
    });

    this._codexLabel = new St.Label({
      text: '--',
      style_class: 'ai-panel-label',
      y_align: Clutter.ActorAlign.CENTER,
    });

    this._dsIcon = new St.Icon({
      gicon: Gio.icon_new_for_string(GLib.build_filenamev([
        extension.path, 'icons', 'deepseek-symbolic.svg',
      ])),
      icon_size: PANEL_ICON_SIZE,
      style_class: 'system-status-icon ai-panel-icon',
      y_align: Clutter.ActorAlign.CENTER,
    });

    this._dsLabel = new St.Label({
      text: '--',
      style_class: 'ai-panel-label',
      y_align: Clutter.ActorAlign.CENTER,
    });

    codexGroup.add_child(this._codexIcon);
    codexGroup.add_child(this._codexLabel);
    deepseekGroup.add_child(this._dsIcon);
    deepseekGroup.add_child(this._dsLabel);

    box.add_child(codexGroup);
    box.add_child(deepseekGroup);
    this.add_child(box);

    this.menu.connect('open-state-changed', (_m, open) => {
      if (open && !this._refreshing) this.refresh();
    });

    this._settingsSignals.push(
      this._settings.connect('changed::show-remaining', () => {
        this._render(this._lastProviders);
      }),
      this._settings.connect('changed::refresh-interval', () => {
        this._restartTimer();
      }),
      this._settings.connect('changed::deepseek-api-key', () => {
        this.refresh();
      })
    );

    this._installTimer();
    this.refresh();
  }

  async refresh() {
    if (this._refreshing) return;
    this._refreshing = true;

    const results = await Promise.allSettled([
      this._codex.fetchUsage(),
      this._deepseek.fetchUsage(),
    ]);

    const providers = results.map((result, index) => {
      if (result.status === 'fulfilled') return result.value;

      const id = index === 0 ? 'codex' : 'deepseek';
      const cached = this._lastProviders.find(provider => provider.id === id);
      if (cached) {
        return { ...cached, error: result.reason?.message ?? String(result.reason) };
      }

      return {
        id,
        name: index === 0 ? 'Codex' : 'DeepSeek API',
        available: false,
        metrics: [],
        error: result.reason?.message ?? String(result.reason),
      };
    });

    this._lastProviders = providers;
    this._lastUpdated = GLib.DateTime.new_now_local();
    this._render(providers);
    this._refreshing = false;
  }

  _render(providers) {
    this.menu.removeAll();

    const codex = providers.find(provider => provider.id === 'codex');
    const deepseek = providers.find(provider => provider.id === 'deepseek');

    this._updatePanel(codex, deepseek);

    this._renderCodexSection(codex);
    this.menu.addMenuItem(new PopupMenu.PopupSeparatorMenuItem());
    this._renderDeepSeekSection(deepseek);
    this.menu.addMenuItem(new PopupMenu.PopupSeparatorMenuItem());
    this._renderActions();
  }

  _updatePanel(codex, deepseek) {
    if (codex?.error && !codex?.metrics?.length) {
      this._codexLabel.set_text('!');
    } else {
      const quota = codex?.metrics?.find(metric => metric.type === 'quota');
      if (quota) {
        const showRemaining = this._settings.get_boolean('show-remaining');
        const value = showRemaining ? quota.remainingPercent : quota.usedPercent;
        this._codexLabel.set_text(`${value}%`);
      } else {
        this._codexLabel.set_text('--');
      }
    }

    if (deepseek?.error && !deepseek?.metrics?.length) {
      this._dsLabel.set_text('!');
    } else {
      const balance = deepseek?.metrics?.find(metric => metric.id.endsWith('-total'));
      if (balance) {
        this._dsLabel.set_text(formatCurrency(balance.value, balance.currency, 0));
      } else {
        this._dsLabel.set_text('--');
      }
    }
  }

  _renderCodexSection(provider) {
    if (!provider) return;

    this.menu.addMenuItem(this._infoMenuItem(
      provider.email || provider.name,
      formatCodexSummary(provider),
      formatCodexMeta(provider),
    ));

    for (const metric of provider.metrics) {
      if (metric.type === 'quota') {
        this._renderQuotaMetric(metric);
      } else if (metric.type === 'number') {
        this._renderNumberMetric(metric);
      } else if (metric.type === 'string') {
        this._renderStringMetric(metric);
      }
    }
  }

  _renderQuotaMetric(metric) {
    const item = new PopupMenu.PopupBaseMenuItem({ reactive: false });
    const box = new St.BoxLayout({ vertical: true, x_expand: true });

    box.add_child(new St.Label({
      text: metric.label,
      x_align: Clutter.ActorAlign.START,
    }));

    const showRemaining = this._settings.get_boolean('show-remaining');
    const percent = showRemaining ? metric.remainingPercent : metric.usedPercent;
    box.add_child(new St.Label({
      text: `${percent}% ${showRemaining ? '剩余' : '已用'}`,
      style: 'font-weight: 600;',
      x_align: Clutter.ActorAlign.START,
    }));

    box.add_child(this._progressBar(percent, showRemaining));

    if (metric.resetsAt > 0) {
      box.add_child(new St.Label({
        text: formatResetTime(metric.resetsAt),
        style_class: 'dim-label',
        x_align: Clutter.ActorAlign.START,
      }));
    }

    item.add_child(box);
    this.menu.addMenuItem(item);
  }

  _renderNumberMetric(metric) {
    const item = new PopupMenu.PopupBaseMenuItem({ reactive: false });
    const box = new St.BoxLayout({ vertical: true, x_expand: true });

    box.add_child(new St.Label({
      text: metric.label,
      x_align: Clutter.ActorAlign.START,
    }));
    box.add_child(new St.Label({
      text: new Intl.NumberFormat().format(metric.value),
      style: 'font-weight: 600;',
      x_align: Clutter.ActorAlign.START,
    }));

    item.add_child(box);
    this.menu.addMenuItem(item);
  }

  _renderStringMetric(metric) {
    const item = new PopupMenu.PopupBaseMenuItem({ reactive: false });
    const box = new St.BoxLayout({ vertical: true, x_expand: true });

    box.add_child(new St.Label({
      text: metric.label,
      x_align: Clutter.ActorAlign.START,
    }));
    box.add_child(new St.Label({
      text: String(metric.value),
      style: 'font-weight: 600;',
      x_align: Clutter.ActorAlign.START,
    }));

    item.add_child(box);
    this.menu.addMenuItem(item);
  }

  _renderDeepSeekSection(provider) {
    if (!provider) return;

    this.menu.addMenuItem(this._infoMenuItem(
      provider.name,
      formatDeepSeekSummary(provider),
      formatDeepSeekMeta(provider),
    ));

    for (const metric of provider.metrics) {
      if (metric.type === 'currency') {
        this._renderCurrencyMetric(metric);
      } else if (metric.type === 'number') {
        this._renderNumberMetric(metric);
      }
    }
  }

  _renderCurrencyMetric(metric) {
    const item = new PopupMenu.PopupBaseMenuItem({ reactive: false });
    const row = new St.BoxLayout({ x_expand: true });

    row.add_child(new St.Label({
      text: metric.label,
      x_expand: true,
      x_align: Clutter.ActorAlign.START,
    }));
    row.add_child(new St.Label({
      text: formatCurrency(metric.value, metric.currency),
      style: 'font-weight: 600;',
      x_align: Clutter.ActorAlign.END,
    }));

    item.add_child(row);
    this.menu.addMenuItem(item);
  }

  _infoMenuItem(title, subtitle = '', meta = '') {
    const item = new PopupMenu.PopupBaseMenuItem({ reactive: false });
    const box = new St.BoxLayout({
      vertical: true,
      x_expand: true,
      style: 'spacing: 3px;',
    });

    box.add_child(new St.Label({
      text: title,
      style: 'font-weight: 600;',
      x_align: Clutter.ActorAlign.START,
    }));

    if (subtitle) {
      box.add_child(new St.Label({
        text: subtitle,
        style_class: 'dim-label',
        x_align: Clutter.ActorAlign.START,
      }));
    }

    if (meta) {
      box.add_child(new St.Label({
        text: meta,
        style_class: 'dim-label',
        x_align: Clutter.ActorAlign.START,
      }));
    }

    item.add_child(box);
    return item;
  }

  _renderActions() {
    const refreshItem = new PopupMenu.PopupBaseMenuItem();
    refreshItem.add_child(new St.Label({
      text: '立即刷新',
      x_expand: true,
      x_align: Clutter.ActorAlign.START,
    }));
    refreshItem.add_child(new St.Label({
      text: formatLastUpdatedValue(this._lastUpdated),
      style_class: 'dim-label',
      x_align: Clutter.ActorAlign.END,
    }));
    refreshItem.connect('activate', () => this.refresh());
    this.menu.addMenuItem(refreshItem);

    this.menu.addAction('打开 Trae Usage', () => {
      openUri(TRAE_USAGE_URL);
    });

    this.menu.addAction('设置', () => {
      this._extension.openPreferences();
    });
  }

  _progressBar(percent, showRemaining) {
    const clamped = Math.min(100, Math.max(0, percent));
    const color = getProgressColor(clamped, showRemaining);

    const track = new St.Widget({
      width: PROGRESS_BAR_WIDTH,
      height: PROGRESS_BAR_HEIGHT,
      x_align: Clutter.ActorAlign.START,
      layout_manager: new Clutter.FixedLayout(),
      style_class: 'ai-progress-track',
      style: [
        `border-radius: ${Math.floor(PROGRESS_BAR_HEIGHT / 2)}px;`,
      ].join(' '),
    });

    if (clamped > 0) {
      const fill = new St.Widget({
        width: Math.round(PROGRESS_BAR_WIDTH * clamped / 100),
        height: PROGRESS_BAR_HEIGHT,
        style_class: 'ai-progress-fill',
        style: [
          `background-color: ${color};`,
          `border-radius: ${Math.floor(PROGRESS_BAR_HEIGHT / 2)}px;`,
        ].join(' '),
      });
      fill.set_position(0, 0);
      track.add_child(fill);
    }

    return track;
  }

  _installTimer() {
    this._timerId = GLib.timeout_add_seconds(
      GLib.PRIORITY_DEFAULT,
      this._settings.get_uint('refresh-interval'),
      () => {
        if (!this.menu.isOpen) this.refresh();
        return GLib.SOURCE_CONTINUE;
      }
    );
  }

  _restartTimer() {
    if (this._timerId) {
      GLib.source_remove(this._timerId);
      this._timerId = null;
    }
    this._installTimer();
  }

  destroy() {
    if (this._timerId) {
      GLib.source_remove(this._timerId);
      this._timerId = null;
    }

    for (const signalId of this._settingsSignals) {
      this._settings.disconnect(signalId);
    }
    this._settingsSignals = [];

    this._refreshing = false;
    this._codex?.destroy();
    this._deepseek?.destroy();
    super.destroy();
  }
});

function getProgressColor(percent, showRemaining) {
  if (showRemaining) {
    if (percent <= 10) return '#ed333b';
    if (percent <= 30) return '#f6d32d';
    return '#34c88a';
  }

  if (percent >= 90) return '#ed333b';
  if (percent >= 70) return '#f6d32d';
  return '#34c88a';
}

function formatResetTime(timestamp) {
  const dt = GLib.DateTime.new_from_unix_local(Math.round(timestamp));
  if (!dt) return '';

  const now = GLib.DateTime.new_now_local();
  const sameDay = now &&
    dt.get_year() === now.get_year() &&
    dt.get_month() === now.get_month() &&
    dt.get_day_of_month() === now.get_day_of_month();

  if (sameDay) return `今天 ${dt.format('%H:%M')} 重置`;
  return `${dt.format('%b %d %H:%M')} 重置`;
}

function formatLastUpdatedValue(dt) {
  return dt ? dt.format('%F %R') : '从未';
}

function formatCurrency(value, currency, fractionDigits = 2) {
  const symbol = currency === 'USD' ? '$' : '¥';
  return `${symbol}${Number(value).toFixed(fractionDigits)}`;
}

function formatCodexSummary(provider) {
  const parts = [];

  if (provider.planType) {
    parts.push(formatPlanType(provider.planType));
  }

  if (typeof provider.resetCreditAvailableCount === 'number' &&
      provider.resetCreditAvailableCount > 0) {
    parts.push(`${provider.resetCreditAvailableCount} 次重置可用`);
  }

  if (!parts.length && provider.error) return provider.error;
  return parts.join(' · ');
}

function formatCodexMeta(provider) {
  const parts = [];

  if (typeof provider.resetCreditNextExpiresAt === 'number' &&
      provider.resetCreditNextExpiresAt > 0) {
    parts.push(`下次重置额度过期 ${formatAbsoluteTime(provider.resetCreditNextExpiresAt)}`);
  }

  if (provider.error) {
    parts.push(provider.metrics?.length ? `${provider.error}（缓存数据）` : provider.error);
  }

  return parts.join('  •  ');
}

function formatDeepSeekSummary(provider) {
  const total = provider.metrics?.find(metric => metric.id.endsWith('-total'));
  const parts = [];

  if (total) parts.push(`总余额 ${formatCurrency(total.value, total.currency)}`);
  if (!parts.length && provider.error) return provider.error;
  return parts.join(' · ');
}

function formatDeepSeekMeta(provider) {
  const parts = [];

  if (provider.error) {
    parts.push(provider.metrics?.length ? `${provider.error}（缓存数据）` : provider.error);
  }

  return parts.join('  •  ');
}

function formatPlanType(planType) {
  const normalized = String(planType).trim();
  if (!normalized) return '';

  const knownNames = {
    free: 'Free',
    go: 'Go',
    plus: 'Plus',
    pro: 'Pro',
    team: 'Team',
    enterprise: 'Enterprise',
    edu: 'Edu',
    business: 'Business',
    prolite: 'Pro Lite',
  };

  return knownNames[normalized.toLowerCase()] ??
    normalized
      .replace(/[_-]+/g, ' ')
      .replace(/\b\w/g, char => char.toUpperCase());
}

function formatAbsoluteTime(timestamp) {
  const dt = GLib.DateTime.new_from_unix_local(Math.round(timestamp));
  return dt ? dt.format('%b %d, %Y %H:%M') : '';
}

function openUri(uri) {
  try {
    Gio.AppInfo.launch_default_for_uri(uri, null);
  } catch (error) {
    console.error(`[AI Usage] Failed to open URI ${uri}: ${error}`);
  }
}

export default class AiUsageExtension extends Extension {
  enable() {
    this._indicator = new AiUsageIndicator(this);
    Main.panel.addToStatusArea(this.uuid, this._indicator, 1, 'right');
  }

  disable() {
    this._indicator?.destroy();
    this._indicator = null;
  }
}
