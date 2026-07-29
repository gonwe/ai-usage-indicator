import Gio from 'gi://Gio';
import GLib from 'gi://GLib';
import Soup from 'gi://Soup';

Gio._promisify(
  Soup.Session.prototype,
  'send_and_read_async',
  'send_and_read_finish'
);

const PROFILE_PATH = GLib.build_filenamev([
  GLib.get_home_dir(),
  '.codex',
  'auth.json',
]);

export class CodexProvider {
  constructor() {
    this._session = new Soup.Session({
      timeout: 15,
      user_agent: 'gnome-shell-ai-usage/1.0',
    });
  }

  async fetchUsage() {
    const token = this._loadAccessToken();
    const [usage, credits] = await Promise.all([
      this._requestJson(
        'https://chatgpt.com/backend-api/wham/usage',
        this._buildHeaders(token, '/backend-api/wham/usage')
      ),
      this._requestJson(
        'https://chatgpt.com/backend-api/wham/rate-limit-reset-credits',
        this._buildHeaders(token, '/backend-api/wham/rate-limit-reset-credits')
      ),
    ]);

    const metrics = [];
    const windows = this._extractWindows(usage?.rate_limit ?? usage);
    for (const window of windows) {
      metrics.push({
        id: window.id,
        label: window.label,
        type: 'quota',
        usedPercent: window.usedPercent,
        remainingPercent: window.remainingPercent,
        resetsAt: window.resetsAt,
      });
    }

    const availableCredit = this._findAvailableCredit(credits);

    return {
      id: 'codex',
      name: 'Codex',
      email: usage?.email ?? usage?.account?.email ?? '',
      planType: usage?.plan_type ?? usage?.account?.plan_type ?? '',
      resetCreditAvailableCount: Number(
        credits?.available_count ??
        credits?.data?.available_count ??
        usage?.rate_limit_reset_credits?.available_count ??
        0
      ),
      resetCreditNextExpiresAt: availableCredit?.expires_at
        ? Math.floor(Date.parse(availableCredit.expires_at) / 1000)
        : 0,
      available: true,
      metrics,
    };
  }

  destroy() {
    this._session.abort();
  }

  _loadAccessToken() {
    const file = Gio.File.new_for_path(PROFILE_PATH);
    if (!file.query_exists(null))
      throw new Error(`未找到 Codex 登录文件：${PROFILE_PATH}`);

    const [, bytes] = file.load_contents(null);
    const raw = new TextDecoder().decode(bytes);
    const auth = JSON.parse(raw);
    const token = auth?.tokens?.access_token ??
      auth?.access_token ??
      auth?.id_token;

    if (!token)
      throw new Error('Codex 登录信息缺少 access_token');

    return String(token).replace(/^Bearer\s+/i, '').trim();
  }

  async _requestJson(url, headers = {}) {
    const message = Soup.Message.new('GET', url);
    for (const [key, value] of Object.entries(headers))
      message.request_headers.append(key, value);

    const bytes = await this._session.send_and_read_async(
      message,
      GLib.PRIORITY_DEFAULT,
      null
    );
    const status = message.get_status();
    const body = new TextDecoder().decode(bytes.get_data());

    if (status < 200 || status >= 300) {
      if (status === 401 || status === 403) {
        throw new Error('Codex 认证失败，请重新运行 codex login');
      }
      throw new Error(`Codex API 返回 ${status}: ${body}`);
    }

    return JSON.parse(body);
  }

  _buildHeaders(token, path) {
    return {
      Accept: '*/*',
      Authorization: `Bearer ${token}`,
      'Cache-Control': 'no-cache',
      Pragma: 'no-cache',
      Referer: 'https://chatgpt.com/codex/cloud/settings/analytics',
      'oai-language': 'en-US',
      'x-openai-target-path': path,
      'x-openai-target-route': path,
    };
  }

  _extractWindows(obj) {
    if (!obj || typeof obj !== 'object') return [];

    const windows = [];
    const knownEntries = [
      ['primary_window', obj?.primary_window],
      ['secondary_window', obj?.secondary_window],
    ];

    for (const [name, window] of knownEntries) {
      if (!window || typeof window !== 'object') continue;

      const usedPercent = toFiniteNumber(window.used_percent);
      if (usedPercent === null) continue;

      const duration = toFiniteNumber(window.limit_window_seconds) ?? 0;
      const resetsAt = toFiniteNumber(window.reset_at) ??
        (toFiniteNumber(window.reset_after_seconds) !== null
          ? Math.floor(Date.now() / 1000) + toFiniteNumber(window.reset_after_seconds)
          : 0);

      windows.push({
        id: name,
        label: this._formatWindowLabel(duration, name),
        usedPercent: Math.min(100, Math.max(0, Math.round(usedPercent))),
        remainingPercent: Math.max(0, 100 - Math.round(usedPercent)),
        resetsAt,
        duration,
      });
    }

    return windows.sort((a, b) => a.duration - b.duration);
  }

  _formatWindowLabel(durationSeconds, fallbackId) {
    if (durationSeconds >= 604800) return 'Weekly usage limit';
    if (durationSeconds >= 18000 && durationSeconds <= 21600) return '5 hour usage limit';
    if (durationSeconds >= 86400) return 'Daily usage limit';
    return fallbackId === 'primary_window' ? 'Primary usage limit' : 'Secondary usage limit';
  }

  _findAvailableCredit(credits) {
    const list = [
      ...(credits?.credits ?? []),
      ...(credits?.data?.credits ?? []),
    ];
    return list.find(credit => credit?.status === 'available') ?? null;
  }
}

function toFiniteNumber(value) {
  if (value === null || value === undefined || value === '')
    return null;

  const number = Number(value);
  return Number.isFinite(number) ? number : null;
}
