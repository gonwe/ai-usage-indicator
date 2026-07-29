import Gio from 'gi://Gio';
import GLib from 'gi://GLib';
import Soup from 'gi://Soup';

Gio._promisify(
  Soup.Session.prototype,
  'send_and_read_async',
  'send_and_read_finish'
);

const API_KEY_PATH = GLib.build_filenamev([
  GLib.get_home_dir(),
  '.config',
  'deepseek',
  'api_key',
]);

export class DeepSeekProvider {
  constructor(settings = null) {
    this._settings = settings;
    this._session = new Soup.Session({
      timeout: 15,
      user_agent: 'gnome-shell-ai-usage/1.0',
    });
  }

  async fetchUsage() {
    const apiKey = this._loadApiKey();
    const balance = await this._requestJson(
      'https://api.deepseek.com/user/balance',
      {
        Authorization: `Bearer ${apiKey}`,
        Accept: 'application/json',
      }
    );

    const info = Array.isArray(balance?.balance_infos) ? balance.balance_infos : [];
    const metrics = [];

    for (const bucket of info) {
      const currency = bucket.currency || 'CNY';

      if (bucket.total_balance !== undefined) {
        metrics.push({
          id: `${currency}-total`,
          label: `${currency} 总余额`,
          type: 'currency',
          value: Number(bucket.total_balance),
          currency,
        });
      }

      if (bucket.granted_balance !== undefined) {
        metrics.push({
          id: `${currency}-granted`,
          label: `${currency} 赠送余额`,
          type: 'currency',
          value: Number(bucket.granted_balance),
          currency,
        });
      }

      if (bucket.topped_up_balance !== undefined) {
        metrics.push({
          id: `${currency}-topped-up`,
          label: `${currency} 充值余额`,
          type: 'currency',
          value: Number(bucket.topped_up_balance),
          currency,
        });
      }
    }

    return {
      id: 'deepseek',
      name: 'DeepSeek API',
      available: true,
      metrics,
    };
  }

  destroy() {
    this._session.abort();
  }

  _loadApiKey() {
    const configuredKey = this._settings?.get_string('deepseek-api-key')?.trim();
    if (configuredKey) {
      if (!configuredKey.startsWith('sk-')) {
        throw new Error('设置中的 DeepSeek API Key 格式错误，应以 sk- 开头');
      }
      return configuredKey;
    }

    const file = Gio.File.new_for_path(API_KEY_PATH);
    if (!file.query_exists(null))
      throw new Error(`未找到 DeepSeek API Key 文件：${API_KEY_PATH}`);

    const [, bytes] = file.load_contents(null);
    const raw = new TextDecoder().decode(bytes).trim();

    if (!raw)
      throw new Error('DeepSeek API Key 文件为空');

    if (!raw.startsWith('sk-')) {
      throw new Error('DeepSeek API Key 格式错误，应以 sk- 开头');
    }

    return raw;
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

    if (status === 401) {
      throw new Error('DeepSeek API Key 无效，请检查 Key 是否正确');
    }

    if (status < 200 || status >= 300) {
      throw new Error(`DeepSeek API 返回 ${status}: ${body}`);
    }

    return JSON.parse(body);
  }
}
