#!/usr/bin/env python3
"""AI Usage Indicator data collector. Derived from Quota Glance by geequlim (https://github.com/geequlim/quota-glance), GPL-3.0-or-later."""

from datetime import datetime
import json
import os
import re
import select
import shutil
import subprocess
import sys
import time
import urllib.error
import urllib.parse
import urllib.request
from decimal import Decimal, InvalidOperation
from pathlib import Path


HOME = Path.home()
USER_AGENT = "ai-usage-indicator/1.0.0"

PROVIDERS = {
    "codex": ("Codex", "读取已登录 Codex CLI 的额度限制"),
    "claude": ("Claude Code", "读取已登录 Claude Code 的订阅额度"),
    "gemini": ("Gemini CLI", "读取已登录 Gemini CLI 的模型配额"),
    "copilot": ("GitHub Copilot", "读取已登录 GitHub CLI 的高级请求额度"),
    "zai": ("Z.ai", "Coding Plan 额度周期"),
    "opencode-go": ("OpenCode Go", "工作区用量限制"),
    "deepseek": ("DeepSeek", "API 账户余额"),
    "kimi": ("Kimi", "Moonshot API 账户余额"),
    "openrouter": ("OpenRouter", "API 点数余额与 Key 限额"),
}

ALLOWED_ENV = {
    "PATH",
    "HTTP_PROXY", "http_proxy",
    "HTTPS_PROXY", "https_proxy",
    "NO_PROXY", "no_proxy",
    "DEEPSEEK_API_KEY",
    "Z_AI_API_KEY",
    "OPENCODE_GO_WORKSPACE_ID",
    "OPENCODE_GO_AUTH_COOKIE",
    "CLAUDE_CODE_OAUTH_TOKEN",
    "MOONSHOT_API_KEY",
    "MOONSHOT_API_BASE",
    "OPENROUTER_API_KEY",
    "GEMINI_OAUTH_CLIENT_ID",
    "GEMINI_OAUTH_CLIENT_SECRET",
    "CODEX_AUTH_PATH",
    "GEMINI_OAUTH_CREDS_PATH",
}
KCONFIG_KEY_MAP = {
    "codexAuthPath": "CODEX_AUTH_PATH",
    "claudeOAuthToken": "CLAUDE_CODE_OAUTH_TOKEN",
    "geminiCredsPath": "GEMINI_OAUTH_CREDS_PATH",
    "geminiClientId": "GEMINI_OAUTH_CLIENT_ID",
    "geminiClientSecret": "GEMINI_OAUTH_CLIENT_SECRET",
    "zaiApiKey": "Z_AI_API_KEY",
    "opencodeWorkspaceId": "OPENCODE_GO_WORKSPACE_ID",
    "opencodeAuthCookie": "OPENCODE_GO_AUTH_COOKIE",
    "deepseekApiKey": "DEEPSEEK_API_KEY",
    "moonshotApiKey": "MOONSHOT_API_KEY",
    "moonshotApiBase": "MOONSHOT_API_BASE",
    "openrouterApiKey": "OPENROUTER_API_KEY",
}
PLUGIN_ID = "io.github.gonwe.aiusageindicator"
ASSIGNMENT = re.compile(r"^(?:export\s+)?([A-Za-z_][A-Za-z0-9_]*)\s*=\s*(.*)$")


def parse_env_file(path: Path, target: dict) -> None:
    try:
        lines = path.read_text(encoding="utf-8").splitlines()
    except (OSError, UnicodeError):
        return
    for source_line in lines:
        line = source_line.strip()
        if not line or line.startswith("#"):
            continue
        match = ASSIGNMENT.match(line)
        if not match or match.group(1) not in ALLOWED_ENV:
            continue
        value = match.group(2).strip()
        if len(value) >= 2 and value[0] == value[-1] and value[0] in "\"'":
            value = value[1:-1]
        target[match.group(1)] = value


def load_environment() -> dict:
    env = {key: value for key, value in os.environ.items() if key in ALLOWED_ENV}
    parse_env_file(Path("/etc/environment"), env)
    env_dir = HOME / ".config/environment.d"
    if env_dir.is_dir():
        for path in sorted(env_dir.glob("*.conf")):
            parse_env_file(path, env)
    parse_env_file(HOME / ".config/quota-glance/env", env)
    parse_env_file(HOME / ".config/ai-usage-indicator/env", env)
    for upper, lower in (("HTTP_PROXY", "http_proxy"), ("HTTPS_PROXY", "https_proxy"), ("NO_PROXY", "no_proxy")):
        value = env.get(upper) or env.get(lower)
        if value:
            env[upper] = value
            env[lower] = value
    return env


def parse_kconfig_sections(path: Path) -> dict:
    try:
        lines = path.read_text(encoding="utf-8").splitlines()
    except (OSError, UnicodeError):
        return {}
    sections = {}
    current = ""
    for raw_line in lines:
        line = raw_line.strip()
        if not line or line.startswith("#") or line.startswith(";"):
            continue
        if line.startswith("[") and line.endswith("]"):
            current = line
            sections.setdefault(current, {})
            continue
        if "=" in line and current:
            key, value = line.split("=", 1)
            sections[current][key.strip()] = value.strip()
    return sections


def load_kconfig_credentials(applet_id=None, paths=None) -> dict:
    if paths is None:
        paths = [
            HOME / ".config/plasma-org.kde.plasma.desktop-appletsrc",
            HOME / ".config/plasmawindowedrc",
        ]
    target_suffix = f"[Applets][{applet_id}]" if applet_id else None
    fallback_creds = None
    for path in paths:
        sections = parse_kconfig_sections(path)
        if not sections:
            continue
        prefixes = [sec for sec, entries in sections.items() if entries.get("plugin") == PLUGIN_ID]
        if not prefixes:
            continue
        ordered = []
        if target_suffix:
            ordered.extend([p for p in prefixes if p.endswith(target_suffix)])
        ordered.extend([p for p in prefixes if p not in ordered])
        for prefix in ordered:
            general = sections.get(f"{prefix}[Configuration][General]", {})
            creds = {}
            for kconfig_key, env_key in KCONFIG_KEY_MAP.items():
                val = general.get(kconfig_key, "").strip()
                if val:
                    creds[env_key] = val
            if target_suffix and prefix.endswith(target_suffix):
                return creds
            if fallback_creds is None:
                fallback_creds = creds
    return fallback_creds or {}


def record(value) -> dict:
    return value if isinstance(value, dict) else {}


def number(value):
    if isinstance(value, bool):
        return None
    try:
        result = float(value)
        return result if result == result and abs(result) != float("inf") else None
    except (TypeError, ValueError):
        return None


def epoch_ms(value):
    if isinstance(value, str):
        stripped = value.strip()
        if not stripped:
            return None
        try:
            value = float(stripped)
        except ValueError:
            try:
                iso = stripped[:-1] + "+00:00" if stripped.endswith("Z") else stripped
                return int(datetime.fromisoformat(iso).timestamp() * 1000)
            except ValueError:
                return None
    result = number(value)
    if result is None:
        return None
    return int(result * 1000 if result < 10_000_000_000 else result)


def metric(label, value, remaining=None, detail="", reset_at=None, used=None, kind="percent", short="", progress=None):
    rem_pct = number(remaining)
    used_pct = number(used)
    if rem_pct is not None:
        rem_pct = max(0.0, min(100.0, rem_pct))
        if used_pct is None and kind == "percent":
            used_pct = max(0.0, min(100.0, 100.0 - rem_pct))
    elif used_pct is not None and kind == "percent":
        used_pct = max(0.0, min(100.0, used_pct))
        rem_pct = max(0.0, min(100.0, 100.0 - used_pct))

    prog = number(progress)
    if prog is None and rem_pct is not None:
        prog = max(0.0, min(1.0, rem_pct / 100.0))
    elif prog is not None:
        prog = max(0.0, min(1.0, prog))

    return {
        "label": label,
        "short": short,
        "kind": kind,
        "value": value,
        "remaining": round(rem_pct, 1) if rem_pct is not None else None,
        "used": round(used_pct, 1) if used_pct is not None else None,
        "progress": prog,
        "detail": detail,
        "resetAt": epoch_ms(reset_at),
    }


def provider_result(provider_id, ok=False, error="", subtitle="", badge="", metrics=None, details=None, panel_value="", panel_values=None):
    name, description = PROVIDERS[provider_id]
    if panel_values is None:
        panel_values = [panel_value] if panel_value else []
    return {
        "id": provider_id,
        "name": name,
        "description": description,
        "ok": ok,
        "error": error,
        "subtitle": subtitle,
        "badge": badge,
        "panelValue": panel_value,
        "panelValues": panel_values,
        "metrics": metrics or [],
        "details": details or [],
    }


def format_local_mmdd_hhmm(ts_ms):
    if not ts_ms:
        return ""
    try:
        dt = datetime.fromtimestamp(ts_ms / 1000.0)
        return dt.strftime("%m-%d %H:%M")
    except (OSError, OverflowError, ValueError):
        return ""


def get_url(url, headers, env=None, timeout=12, max_bytes=2 * 1024 * 1024):
    request = urllib.request.Request(url, headers=headers)
    with urllib.request.urlopen(request, timeout=timeout) as response:
        return response.read(max_bytes)


def post_url(url, data_bytes, headers, timeout=12, max_bytes=2 * 1024 * 1024):
    request = urllib.request.Request(url, data=data_bytes, headers=headers, method="POST")
    with urllib.request.urlopen(request, timeout=timeout) as response:
        return response.read(max_bytes)


def format_plan(value):
    return " ".join(part.capitalize() for part in re.split(r"[_-]+", str(value or "").lower()) if part)


def format_balance(currency, amount):
    try:
        value = Decimal(str(amount))
    except (InvalidOperation, ValueError):
        value = Decimal("0")
    if not value.is_finite():
        value = Decimal("0")
    symbol = {"CNY": "¥", "USD": "$"}.get(currency, f"{currency} ")
    return f"{symbol}{value:,.2f}"


def read_rpc_response(process, request_id, timeout=18.0):
    if process.stdout is None:
        raise RuntimeError("Codex app-server stdout unavailable")
    deadline = time.monotonic() + timeout
    while time.monotonic() < deadline:
        ready, _, _ = select.select([process.stdout], [], [], max(0.0, deadline - time.monotonic()))
        if not ready:
            break
        raw = process.stdout.readline(1024 * 1024)
        if not raw:
            break
        try:
            message = json.loads(raw.decode("utf-8"))
        except (UnicodeError, json.JSONDecodeError):
            continue
        if message.get("id") != request_id:
            continue
        if "error" in message:
            raise RuntimeError("Codex app-server request failed")
        result = message.get("result")
        return result if isinstance(result, dict) else {}
    raise TimeoutError("Codex app-server did not reply")


def send_rpc(process, payload):
    if process.stdin is None:
        raise RuntimeError("Codex app-server stdin unavailable")
    process.stdin.write((json.dumps(payload, separators=(",", ":")) + "\n").encode("utf-8"))
    process.stdin.flush()


def codex_window(value, fallback_label, short_label):
    value = record(value)
    used = number(value.get("usedPercent"))
    if used is None:
        return None
    used = max(0.0, min(100.0, used))
    remaining = max(0.0, min(100.0, 100.0 - used))
    duration = number(value.get("windowDurationMins"))
    if duration is None:
        duration = 300 if fallback_label == "5小时" else 10080
    reset_at = epoch_ms(value.get("resetsAt"))
    return metric(fallback_label, f"{remaining:.0f}%", remaining, "", reset_at, used=used, kind="percent", short=short_label), duration


def fetch_codex_reset_credits_http(env=None):
    custom_path = (env or {}).get("CODEX_AUTH_PATH", "").strip()
    auth_path = Path(custom_path).expanduser() if custom_path else (HOME / ".codex" / "auth.json")
    if not auth_path.is_file():
        return None
    try:
        auth = json.loads(auth_path.read_text(encoding="utf-8"))
        token = record(auth.get("tokens")).get("access_token") or auth.get("access_token") or auth.get("id_token")
        if not token:
            return None
        token = re.sub(r"^Bearer\s+", "", str(token), flags=re.IGNORECASE).strip()
        path = "/backend-api/wham/rate-limit-reset-credits"
        headers = {
            "Accept": "*/*",
            "Authorization": f"Bearer {token}",
            "Cache-Control": "no-cache",
            "Pragma": "no-cache",
            "Referer": "https://chatgpt.com/codex/cloud/settings/analytics",
            "oai-language": "en-US",
            "x-openai-target-path": path,
            "x-openai-target-route": path,
            "User-Agent": USER_AGENT,
        }
        raw = get_url(f"https://chatgpt.com{path}", headers, timeout=10)
        return json.loads(raw.decode("utf-8"))
    except Exception:
        return None


def parse_codex_reset_credits(reset_credits_obj):
    data = record(reset_credits_obj)
    if not data:
        return None
    count = number(data.get("availableCount"))
    if count is None:
        count = number(data.get("available_count"))
    if count is None:
        count = number(record(data.get("data")).get("available_count"))
    credits_list = data.get("credits")
    if not isinstance(credits_list, list):
        credits_list = record(data.get("data")).get("credits")
    if not isinstance(credits_list, list):
        credits_list = []

    available_expiries = []
    for item in credits_list:
        c = record(item)
        if c.get("status") == "available":
            exp = epoch_ms(c.get("expiresAt") or c.get("expires_at"))
            if exp is not None:
                available_expiries.append(exp)

    if count is None and not available_expiries:
        return None

    count_int = int(count) if count is not None else len(available_expiries)
    if available_expiries:
        nearest = min(available_expiries)
        expiry_str = format_local_mmdd_hhmm(nearest)
        if expiry_str:
            return f"重置次数 {count_int} · 最近到期 {expiry_str}"
    return f"重置次数 {count_int}"


def collect_codex(env):
    executable = shutil.which("codex", path=env.get("PATH")) or "/usr/bin/codex"
    if not Path(executable).is_file():
        return provider_result("codex", error="未找到 Codex CLI")
    child_env = os.environ.copy()
    child_env.update(env)
    try:
        process = subprocess.Popen(
            [executable, "app-server", "--listen", "stdio://"],
            stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL,
            env=child_env, bufsize=0,
        )
    except OSError:
        return provider_result("codex", error="无法启动 Codex CLI")
    try:
        send_rpc(process, {
            "id": 1,
            "method": "initialize",
            "params": {"clientInfo": {"name": "ai-usage-indicator", "version": "1.0.0"}, "capabilities": {"experimentalApi": True}},
        })
        read_rpc_response(process, 1)
        send_rpc(process, {"method": "initialized"})
        send_rpc(process, {"id": 2, "method": "account/read", "params": {}})
        account_result = read_rpc_response(process, 2)
        send_rpc(process, {"id": 3, "method": "account/rateLimits/read", "params": None})
        rate_result = read_rpc_response(process, 3)
        buckets = record(rate_result.get("rateLimitsByLimitId"))
        limits = record(buckets.get("codex") or rate_result.get("rateLimits") or rate_result)
        account = record(record(account_result).get("account"))
        metrics = []
        for key, fallback, short_lbl in (("primary", "5小时", "5h"), ("secondary", "7天", "7d")):
            parsed = codex_window(limits.get(key), fallback, short_lbl)
            if parsed:
                metrics.append(parsed[0])
        if not metrics:
            return provider_result("codex", error="Codex 暂无额度数据")
        plan = str(limits.get("planType") or account.get("planType") or "").replace("_", " ").title()
        credits = record(limits.get("credits"))
        balance = credits.get("balance")
        details = []
        if balance is not None:
            details.append(f"点数：{balance}")
        if credits.get("unlimited") is True:
            details.append("点数无限")

        reset_credits_obj = rate_result.get("rateLimitResetCredits")
        reset_detail = parse_codex_reset_credits(reset_credits_obj)
        if not reset_detail:
            reset_detail = parse_codex_reset_credits(fetch_codex_reset_credits_http(env))
        if reset_detail:
            details.append(reset_detail)

        panel_value = next((item["value"] for item in metrics if item["label"] == "7天"), metrics[0]["value"])
        panel_values = [item["value"] for item in metrics]
        return provider_result(
            "codex", True, subtitle=str(account.get("email") or "Codex 账户"),
            badge=plan, metrics=metrics, details=details,
            panel_value=panel_value, panel_values=panel_values,
        )
    except Exception:
        return provider_result("codex", error="Codex 数据暂不可用")
    finally:
        try:
            process.kill()
        except OSError:
            pass
        try:
            process.wait(timeout=2)
        except (OSError, subprocess.TimeoutExpired):
            pass


def collect_claude(env):
    token = env.get("CLAUDE_CODE_OAUTH_TOKEN", "").strip()
    sub_type = ""
    if not token:
        cred_path = HOME / ".claude" / ".credentials.json"
        if not cred_path.is_file():
            return provider_result("claude", error="请先登录 Claude Code 或设置 CLAUDE_CODE_OAUTH_TOKEN")
        try:
            creds = json.loads(cred_path.read_text(encoding="utf-8"))
        except (OSError, UnicodeError, json.JSONDecodeError):
            return provider_result("claude", error="无法读取 Claude Code 凭据文件")
        oauth = record(creds.get("claudeAiOauth"))
        token = str(oauth.get("accessToken") or "").strip()
        sub_type = str(oauth.get("subscriptionType") or "").strip()
        expires_at = epoch_ms(oauth.get("expiresAt"))
        if expires_at is not None and int(time.time() * 1000) >= expires_at:
            return provider_result("claude", error="Claude 登录已过期，请运行 claude 重新登录")
    if not token:
        return provider_result("claude", error="Claude Code 凭据缺少 accessToken")

    try:
        raw = get_url(
            "https://api.anthropic.com/api/oauth/usage",
            {
                "Authorization": f"Bearer {token}",
                "anthropic-beta": "oauth-2025-04-20",
                "Accept": "application/json",
                "User-Agent": USER_AGENT,
            },
            env,
        )
        payload = json.loads(raw.decode("utf-8"))
    except urllib.error.HTTPError as exc:
        if exc.code in (401, 403):
            return provider_result("claude", error="Claude 登录已过期，请运行 claude 重新登录")
        return provider_result("claude", error="Claude Code 额度暂不可用")
    except (OSError, urllib.error.URLError, UnicodeError, json.JSONDecodeError):
        return provider_result("claude", error="Claude Code 额度暂不可用")

    data = record(payload)
    window_defs = [
        ("five_hour", "5小时", "5h"),
        ("seven_day", "7天", "7d"),
        ("seven_day_opus", "7天 Opus", "Opus"),
        ("seven_day_sonnet", "7天 Sonnet", "Sonnet"),
    ]
    metrics = []
    for key, label, short_lbl in window_defs:
        win = record(data.get(key))
        if not win:
            continue
        used = number(win.get("utilization"))
        if used is None:
            continue
        used = max(0.0, min(100.0, used))
        remaining = max(0.0, min(100.0, 100.0 - used))
        metrics.append(metric(label, f"{remaining:.0f}%", remaining, "", win.get("resets_at"), used=used, kind="percent", short=short_lbl))

    if not metrics:
        return provider_result("claude", error="Claude Code 暂无额度数据")

    details = []
    extra = record(data.get("extra_usage"))
    if extra.get("is_enabled") is True:
        used_credits = number(extra.get("used_credits"))
        monthly_limit = number(extra.get("monthly_limit"))
        if used_credits is not None and monthly_limit is not None:
            details.append(f"额外用量 已用 {used_credits:g}/{monthly_limit:g}")

    panel_values = [item["value"] for item in metrics if item["short"] in ("5h", "7d")]
    if not panel_values:
        panel_values = [metrics[0]["value"]]
    panel_value = next((item["value"] for item in metrics if item["short"] == "5h"), metrics[0]["value"])
    return provider_result(
        "claude", True, badge=format_plan(sub_type),
        metrics=metrics, details=details,
        panel_value=panel_value, panel_values=panel_values,
    )


def collect_gemini(env):
    custom_path = env.get("GEMINI_OAUTH_CREDS_PATH", "").strip()
    cred_path = Path(custom_path).expanduser() if custom_path else (HOME / ".gemini" / "oauth_creds.json")
    if not cred_path.is_file():
        return provider_result("gemini", error="未找到 Gemini CLI 凭据，请运行 gemini 登录")
    try:
        creds = json.loads(cred_path.read_text(encoding="utf-8"))
    except (OSError, UnicodeError, json.JSONDecodeError):
        return provider_result("gemini", error="无法读取 Gemini CLI 凭据文件")

    access_token = str(creds.get("access_token") or "").strip()
    refresh_token = str(creds.get("refresh_token") or "").strip()
    expiry_ms = epoch_ms(creds.get("expiry_date"))
    now_ms = int(time.time() * 1000)

    if not access_token or (expiry_ms is not None and now_ms >= expiry_ms - 60_000):
        client_id = env.get("GEMINI_OAUTH_CLIENT_ID", "").strip()
        client_secret = env.get("GEMINI_OAUTH_CLIENT_SECRET", "").strip()
        if not refresh_token or not client_id or not client_secret:
            return provider_result("gemini", error="Gemini 登录已过期，请运行 gemini 刷新登录")
        try:
            form = urllib.parse.urlencode({
                "grant_type": "refresh_token",
                "refresh_token": refresh_token,
                "client_id": client_id,
                "client_secret": client_secret,
            }).encode("utf-8")
            raw = post_url(
                "https://oauth2.googleapis.com/token",
                form,
                {"Content-Type": "application/x-www-form-urlencoded", "Accept": "application/json", "User-Agent": USER_AGENT},
            )
            refreshed = json.loads(raw.decode("utf-8"))
            access_token = str(refreshed.get("access_token") or "").strip()
        except Exception:
            return provider_result("gemini", error="Gemini 登录已过期，请运行 gemini 重新登录")

    if not access_token:
        return provider_result("gemini", error="Gemini CLI 凭据无效，请运行 gemini 重新登录")

    headers = {
        "Authorization": f"Bearer {access_token}",
        "Content-Type": "application/json",
        "Accept": "application/json",
        "User-Agent": USER_AGENT,
    }
    try:
        load_body = json.dumps({
            "metadata": {"ideType": "IDE_UNSPECIFIED", "platform": "PLATFORM_UNSPECIFIED", "pluginType": "GEMINI"}
        }).encode("utf-8")
        load_raw = post_url("https://cloudcode-pa.googleapis.com/v1internal:loadCodeAssist", load_body, headers)
        load_data = record(json.loads(load_raw.decode("utf-8")))
    except urllib.error.HTTPError as exc:
        if exc.code in (401, 403):
            return provider_result("gemini", error="Gemini 登录已过期，请运行 gemini 重新登录")
        return provider_result("gemini", error="Gemini CLI 配额暂不可用")
    except Exception:
        return provider_result("gemini", error="Gemini CLI 配额暂不可用")

    proj_field = load_data.get("cloudaicompanionProject")
    if isinstance(proj_field, dict):
        project_id = str(proj_field.get("id") or "").strip()
    else:
        project_id = str(proj_field or "").strip()
    tier_name = str(record(load_data.get("currentTier")).get("name") or "").strip()

    try:
        quota_body = json.dumps({"project": project_id} if project_id else {}).encode("utf-8")
        quota_raw = post_url("https://cloudcode-pa.googleapis.com/v1internal:retrieveUserQuota", quota_body, headers)
        quota_data = record(json.loads(quota_raw.decode("utf-8")))
    except Exception:
        return provider_result("gemini", error="Gemini CLI 配额获取失败")

    buckets = quota_data.get("buckets")
    if not isinstance(buckets, list) or not buckets:
        return provider_result("gemini", error="Gemini CLI 暂无配额数据")

    by_model = {}
    for item in buckets:
        b = record(item)
        model_id = str(b.get("modelId") or "").strip()
        frac = number(b.get("remainingFraction"))
        if not model_id or frac is None:
            continue
        if model_id not in by_model or frac < by_model[model_id]["frac"]:
            by_model[model_id] = {
                "frac": frac,
                "resetTime": b.get("resetTime"),
                "tokenType": str(b.get("tokenType") or "").strip(),
            }

    if not by_model:
        return provider_result("gemini", error="Gemini CLI 返回了空配额")

    metrics = []
    min_rem = None
    min_val = ""
    for model_id, info in by_model.items():
        rem = max(0.0, min(100.0, info["frac"] * 100.0))
        used = max(0.0, min(100.0, 100.0 - rem))
        val_str = f"{rem:.0f}%"
        detail = info["tokenType"]
        metrics.append(metric(model_id, val_str, rem, detail, info["resetTime"], used=used, kind="percent", short=model_id))
        if min_rem is None or rem < min_rem:
            min_rem = rem
            min_val = val_str

    return provider_result(
        "gemini", True, badge=tier_name,
        metrics=metrics, panel_value=min_val, panel_values=[min_val] if min_val else [],
    )


def collect_copilot(env):
    executable = shutil.which("gh", path=env.get("PATH"))
    if not executable:
        return provider_result("copilot", error="请安装 GitHub CLI（gh）以使用 Copilot")
    argv = [
        executable, "api",
        "-H", "Accept: application/json",
        "-H", "Editor-Version: vscode/1.96.2",
        "-H", "X-Github-Api-Version: 2025-04-01",
        "/copilot_internal/user",
    ]
    child_env = os.environ.copy()
    child_env.update(env)
    try:
        completed = subprocess.run(argv, capture_output=True, text=True, timeout=18, env=child_env, check=True)
        payload = json.loads(completed.stdout)
    except FileNotFoundError:
        return provider_result("copilot", error="请先安装并登录 GitHub CLI（gh）")
    except subprocess.TimeoutExpired:
        return provider_result("copilot", error="GitHub Copilot 请求超时")
    except (OSError, subprocess.CalledProcessError, UnicodeError, json.JSONDecodeError):
        return provider_result("copilot", error="GitHub Copilot 数据暂不可用，请检查 gh 登录状态")
    snapshots = record(record(payload).get("quota_snapshots"))
    if not snapshots:
        return provider_result("copilot", error="GitHub Copilot 暂无额度数据")
    reset_fallback = record(payload).get("quota_reset_date_utc") or record(payload).get("quota_reset_date")
    names = {
        "premium_interactions": ("高级请求", "高级"),
        "chat": ("对话", "对话"),
        "completions": ("代码补全", "补全"),
    }
    metrics = []
    for quota_id, (label, short_lbl) in names.items():
        quota = record(snapshots.get(quota_id))
        if not quota:
            continue
        unlimited = quota.get("unlimited") is True
        remaining = number(quota.get("remaining"))
        entitlement = number(quota.get("entitlement"))
        percent = number(quota.get("percent_remaining"))
        if percent is None and remaining is not None and entitlement:
            percent = remaining / entitlement * 100
        reset = quota.get("timestamp_utc") or reset_fallback
        detail = "无限额度" if unlimited else ""
        if not unlimited and remaining is not None and entitlement is not None:
            detail = f"剩余 {remaining:,.0f} / {entitlement:,.0f}"
        value = "无限" if unlimited else ("--" if percent is None else f"{percent:.0f}%")
        rem_val = 100.0 if unlimited else percent
        metrics.append(metric(label, value, rem_val, detail, reset, kind="percent", short=short_lbl))
    if not metrics:
        return provider_result("copilot", error="GitHub Copilot 返回了空额度")
    plan = str(record(payload).get("copilot_plan") or "").replace("_", " ").title()
    premium = next((item["value"] for item in metrics if item["label"] == "高级请求"), metrics[0]["value"])
    return provider_result(
        "copilot", True, subtitle=str(record(payload).get("login") or ""),
        badge=plan, metrics=metrics, panel_value=premium, panel_values=[premium],
    )


def zai_window_kind(limit, now_ms):
    kind = str(limit.get("type") or "").upper()
    unit = number(limit.get("unit"))
    count = number(limit.get("number"))
    if kind == "TOKENS_LIMIT" and unit == 3 and count == 5:
        return "5h"
    if kind == "TOKENS_LIMIT" and unit == 6 and count == 1:
        return "7d"
    if "WEEK" in kind or "7D" in kind:
        return "7d"
    if kind == "TOKENS_LIMIT":
        return "5h"
    reset = epoch_ms(limit.get("nextResetTime"))
    if reset:
        hours = (reset - now_ms) / 3_600_000
        if 0 < hours <= 12:
            return "5h"
        if hours >= 72:
            return "7d"
    return None


def collect_zai(env):
    api_key = env.get("Z_AI_API_KEY", "").strip()
    if not api_key:
        return provider_result("zai", error="请设置 Z_AI_API_KEY 以启用 Z.ai")
    try:
        raw = get_url(
            "https://api.z.ai/api/monitor/usage/quota/limit",
            {"Accept": "application/json", "Authorization": api_key, "User-Agent": USER_AGENT},
            env,
        )
        payload = json.loads(raw.decode("utf-8"))
    except (OSError, urllib.error.URLError, UnicodeError, json.JSONDecodeError):
        return provider_result("zai", error="Z.ai 额度暂不可用")
    data = record(record(payload).get("data"))
    limits = [record(item) for item in data.get("limits", []) if isinstance(item, dict)]
    if not limits:
        return provider_result("zai", error="Z.ai 暂无额度数据")
    selected = {}
    for limit in limits:
        kind = zai_window_kind(limit, int(time.time() * 1000))
        if kind and kind not in selected:
            selected[kind] = limit
    entries = list(selected.items()) if selected else [(f"limit-{i}", item) for i, item in enumerate(limits)]
    metrics = []
    for kind, limit in entries:
        raw_used = number(limit.get("percentage"))
        remaining = None if raw_used is None else max(0.0, min(100.0, 100.0 - round(raw_used)))
        label = {"5h": "5小时", "7d": "7天"}.get(kind, str(limit.get("type") or "额度").replace("_", " ").lower())
        short_lbl = kind if kind in ("5h", "7d") else label
        current = number(limit.get("currentValue"))
        total = number(limit.get("number"))
        detail = ""
        if current is not None and total is not None:
            detail = f"已使用 {current:,.0f} / {total:,.0f}"
        metrics.append(metric(
            label, "--" if remaining is None else f"{remaining:.0f}%",
            remaining, detail, limit.get("nextResetTime"),
            used=raw_used, kind="percent", short=short_lbl,
        ))
    success = record(payload).get("success") is not False
    if not success:
        return provider_result("zai", error=str(record(payload).get("msg") or "Z.ai 请求未成功"))
    summary = next((item["value"] for item in metrics if item["label"] == "7天"), metrics[0]["value"])
    panel_values = [item["value"] for item in metrics]
    return provider_result(
        "zai", True, badge=format_plan(data.get("level")),
        metrics=metrics, panel_value=summary, panel_values=panel_values,
    )


def build_opencode_cookie(value):
    trimmed = value.strip()
    if not trimmed:
        return ""
    return trimmed if "auth=" in trimmed or ";" in trimmed else f"auth={trimmed}"


def parse_opencode_window(html, field, now_ms):
    prefix = re.escape(field) + r":\$R\[\d+\]=\{([^}]*)\}"
    for match in re.finditer(prefix, html):
        body = match.group(1)
        usage_match = re.search(r"usagePercent:\s*(-?\d+(?:\.\d+)?)", body)
        reset_match = re.search(r"resetInSec:\s*(-?\d+(?:\.\d+)?)", body)
        if not usage_match or not reset_match:
            continue
        usage = max(0.0, float(usage_match.group(1)))
        reset_seconds = max(0.0, float(reset_match.group(1)))
        return {
            "used": min(100.0, usage),
            "remaining": max(0.0, min(100.0, 100.0 - usage)),
            "resetAt": int(now_ms + reset_seconds * 1000),
        }
    return None


def collect_opencode(env):
    workspace_id = env.get("OPENCODE_GO_WORKSPACE_ID", "").strip()
    cookie = env.get("OPENCODE_GO_AUTH_COOKIE", "").strip()
    if not workspace_id:
        return provider_result("opencode-go", error="请设置 OPENCODE_GO_WORKSPACE_ID 以启用 OpenCode Go")
    if not cookie:
        return provider_result("opencode-go", error="请设置 OPENCODE_GO_AUTH_COOKIE 以启用 OpenCode Go")
    url = "https://opencode.ai/workspace/" + urllib.parse.quote(workspace_id, safe="") + "/go"
    try:
        raw = get_url(
            url,
            {"Accept": "text/html", "Cookie": build_opencode_cookie(cookie), "User-Agent": f"Mozilla/5.0 {USER_AGENT}"},
            env,
            timeout=15,
        )
        html = raw.decode("utf-8", errors="replace")
    except (OSError, urllib.error.URLError, UnicodeError):
        return provider_result("opencode-go", error="OpenCode Go 页面暂不可用")
    now_ms = int(time.time() * 1000)
    labels = [("rolling", "5小时", "5h"), ("weekly", "7天", "7d"), ("monthly", "月度", "月")]
    metrics = []
    for key, label, short_lbl in labels:
        window = parse_opencode_window(html, key + "Usage", now_ms)
        if window:
            remain = window["remaining"]
            metrics.append(metric(
                label, f"{remain:.0f}%", remain, "", window["resetAt"],
                used=window["used"], kind="percent", short=short_lbl,
            ))
    if not metrics:
        return provider_result("opencode-go", error="无法读取 OpenCode Go 额度；请检查工作区和登录 Cookie")
    long_term = [item["progress"] for item in metrics if item["label"] in ("7天", "月度") and item["progress"] is not None]
    panel_value = f"{min(long_term) * 100:.0f}%" if long_term else metrics[0]["value"]
    panel_values = [item["value"] for item in metrics]
    return provider_result("opencode-go", True, metrics=metrics, panel_value=panel_value, panel_values=panel_values)


def collect_deepseek(env):
    api_key = env.get("DEEPSEEK_API_KEY", "").strip()
    if not api_key:
        return provider_result("deepseek", error="请设置 DEEPSEEK_API_KEY 以启用 DeepSeek")
    try:
        raw = get_url(
            "https://api.deepseek.com/user/balance",
            {"Accept": "application/json", "Authorization": f"Bearer {api_key}", "User-Agent": USER_AGENT},
            env,
        )
        payload = json.loads(raw.decode("utf-8"))
    except (OSError, urllib.error.URLError, UnicodeError, json.JSONDecodeError):
        return provider_result("deepseek", error="DeepSeek 余额暂不可用")
    balances = [record(item) for item in record(payload).get("balance_infos", []) if isinstance(item, dict)]
    if not balances:
        return provider_result("deepseek", error="DeepSeek 暂无余额数据")
    selected = next((item for item in balances if Decimal(str(item.get("total_balance", 0) or 0)) > 0), balances[0])
    metrics = []
    for item in balances:
        currency = str(item.get("currency") or "--")
        total = item.get("total_balance", "0")
        granted = item.get("granted_balance", "0")
        topped_up = item.get("topped_up_balance", "0")
        metrics.append(metric(f"{currency} 总余额", format_balance(currency, total), kind="currency", short=currency))
        metrics.append(metric(f"{currency} 赠送余额", format_balance(currency, granted), kind="currency", short="赠送"))
        metrics.append(metric(f"{currency} 充值余额", format_balance(currency, topped_up), kind="currency", short="充值"))
    subtitle = "账户可用" if record(payload).get("is_available") else "账户不可用"
    panel_value = format_balance(str(selected.get("currency") or "--"), selected.get("total_balance", "0"))
    return provider_result(
        "deepseek", True, subtitle=subtitle,
        metrics=metrics, details=[], panel_value=panel_value, panel_values=[panel_value],
    )


def collect_kimi(env):
    api_key = env.get("MOONSHOT_API_KEY", "").strip()
    if not api_key:
        return provider_result("kimi", error="请设置 MOONSHOT_API_KEY 以启用 Kimi")
    base = env.get("MOONSHOT_API_BASE", "").strip().rstrip("/") or "https://api.moonshot.cn"
    currency = "USD" if ".ai" in base.lower() else "CNY"
    try:
        raw = get_url(
            f"{base}/v1/users/me/balance",
            {"Accept": "application/json", "Authorization": f"Bearer {api_key}", "User-Agent": USER_AGENT},
            env,
        )
        payload = json.loads(raw.decode("utf-8"))
    except urllib.error.HTTPError as exc:
        if exc.code in (401, 403):
            return provider_result("kimi", error="MOONSHOT_API_KEY 无效或已过期")
        return provider_result("kimi", error="Kimi 余额暂不可用")
    except (OSError, urllib.error.URLError, UnicodeError, json.JSONDecodeError):
        return provider_result("kimi", error="Kimi 余额暂不可用")

    data = record(record(payload).get("data"))
    if not data or "available_balance" not in data:
        return provider_result("kimi", error="Kimi 暂无余额数据")

    avail = data.get("available_balance", 0)
    voucher = data.get("voucher_balance", 0)
    cash = data.get("cash_balance", 0)
    avail_str = format_balance(currency, avail)
    metrics = [
        metric("可用余额", avail_str, kind="currency", short="可用"),
        metric("代金券余额", format_balance(currency, voucher), kind="currency", short="代金券"),
        metric("现金余额", format_balance(currency, cash), kind="currency", short="现金"),
    ]
    return provider_result(
        "kimi", True, metrics=metrics,
        panel_value=avail_str, panel_values=[avail_str],
    )


def collect_openrouter(env):
    api_key = env.get("OPENROUTER_API_KEY", "").strip()
    if not api_key:
        return provider_result("openrouter", error="请设置 OPENROUTER_API_KEY 以启用 OpenRouter")

    headers = {
        "Accept": "application/json",
        "Authorization": f"Bearer {api_key}",
        "User-Agent": USER_AGENT,
    }

    credits_data = None
    key_data = None
    try:
        raw_credits = get_url("https://openrouter.ai/api/v1/credits", headers, env)
        credits_data = record(json.loads(raw_credits.decode("utf-8")).get("data"))
    except Exception:
        credits_data = None

    try:
        raw_key = get_url("https://openrouter.ai/api/v1/key", headers, env)
        key_data = record(json.loads(raw_key.decode("utf-8")).get("data"))
    except Exception:
        key_data = None

    if not credits_data and not key_data:
        return provider_result("openrouter", error="OpenRouter 数据暂不可用，请检查 OPENROUTER_API_KEY")

    metrics = []
    details = []
    subtitle = ""
    badge = ""
    panel_values = []
    panel_value = ""

    if credits_data:
        total_credits = number(credits_data.get("total_credits"))
        total_usage = number(credits_data.get("total_usage"))
        if total_credits is not None and total_usage is not None:
            rem_credits = max(0.0, total_credits - total_usage)
            rem_str = format_balance("USD", rem_credits)
            prog = (rem_credits / total_credits) if total_credits > 0 else None
            detail = f"已用 {format_balance('USD', total_usage)} / 总计 {format_balance('USD', total_credits)}"
            metrics.append(metric("剩余点数", rem_str, detail=detail, kind="currency", short="点数", progress=prog))
            panel_value = rem_str
            panel_values.append(rem_str)

    if key_data:
        subtitle = str(key_data.get("label") or "").strip()
        if key_data.get("is_free_tier") is True:
            badge = "Free Tier"
        limit = number(key_data.get("limit"))
        limit_rem = number(key_data.get("limit_remaining"))
        if limit is not None and limit > 0 and limit_rem is not None:
            rem_pct = max(0.0, min(100.0, (limit_rem / limit) * 100.0))
            used_pct = max(0.0, min(100.0, 100.0 - rem_pct))
            pct_str = f"{rem_pct:.0f}%"
            detail = f"剩余 {format_balance('USD', limit_rem)} / {format_balance('USD', limit)}"
            metrics.append(metric("Key 限额", pct_str, rem_pct, detail, used=used_pct, kind="percent", short="限额"))
            if not panel_value:
                panel_value = pct_str
            panel_values.append(pct_str)

        u_day = number(key_data.get("usage_daily"))
        u_week = number(key_data.get("usage_weekly"))
        u_month = number(key_data.get("usage_monthly"))
        if u_day is not None or u_week is not None or u_month is not None:
            def fmt_u(v):
                if v is None:
                    return "--"
                return f"${v:.2f}" if v >= 0.01 or v == 0 else f"${v:.4f}"
            details.append(f"今日 {fmt_u(u_day)} · 本周 {fmt_u(u_week)} · 本月 {fmt_u(u_month)}")

    if not metrics and not details:
        return provider_result("openrouter", error="OpenRouter 返回了空数据")

    return provider_result(
        "openrouter", True, subtitle=subtitle, badge=badge,
        metrics=metrics, details=details,
        panel_value=panel_value or "--", panel_values=panel_values or ([panel_value] if panel_value else []),
    )


COLLECTORS = {
    "codex": collect_codex,
    "claude": collect_claude,
    "gemini": collect_gemini,
    "copilot": collect_copilot,
    "zai": collect_zai,
    "opencode-go": collect_opencode,
    "deepseek": collect_deepseek,
    "kimi": collect_kimi,
    "openrouter": collect_openrouter,
}


def main():
    env = load_environment()
    applet_id = next((arg.split("=", 1)[1].strip() for arg in sys.argv[1:] if arg.startswith("--applet-id=")), "")
    kconfig_creds = load_kconfig_credentials(applet_id or None)
    env.update(kconfig_creds)
    for key in ALLOWED_ENV:
        if key in env:
            os.environ[key] = env[key]
    requested = next((arg.split("=", 1)[1] for arg in sys.argv[1:] if arg.startswith("--providers=")), "")
    selected = [item for item in requested.split(",") if item in COLLECTORS]
    results = []
    for provider_id in PROVIDERS:
        if provider_id in selected:
            try:
                results.append(COLLECTORS[provider_id](env))
            except Exception:
                results.append(provider_result(provider_id, error=f"{PROVIDERS[provider_id][0]} 数据暂不可用"))
    sys.stdout.write(json.dumps({"providers": results, "updatedAt": int(time.time() * 1000)}, ensure_ascii=False, separators=(",", ":")) + "\n")


if __name__ == "__main__":
    main()
