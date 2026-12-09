import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

Item {
    id: page

    signal configurationChanged

    property alias cfg_codexAuthPath: codexAuthPathField.text
    property alias cfg_claudeOAuthToken: claudeTokenField.text
    property alias cfg_geminiCredsPath: geminiCredsPathField.text
    property alias cfg_geminiClientId: geminiClientIdField.text
    property alias cfg_geminiClientSecret: geminiClientSecretField.text
    property alias cfg_zaiApiKey: zaiApiKeyField.text
    property alias cfg_opencodeWorkspaceId: opencodeWorkspaceField.text
    property alias cfg_opencodeAuthCookie: opencodeCookieField.text
    property alias cfg_deepseekApiKey: deepseekApiKeyField.text
    property alias cfg_moonshotApiKey: moonshotApiKeyField.text
    property alias cfg_moonshotApiBase: moonshotApiBaseField.text
    property alias cfg_openrouterApiKey: openrouterApiKeyField.text

    readonly property color subtleText: Kirigami.Theme.disabledTextColor

    QQC2.ScrollView {
        anchors.fill: parent
        clip: true
        contentWidth: availableWidth

        Kirigami.FormLayout {
            width: parent.width
            anchors.margins: Kirigami.Units.largeSpacing

            QQC2.Label {
                Layout.fillWidth: true
                wrapMode: Text.WordWrap
                text: "留空时将自动读取环境变量、~/.config/ai-usage-indicator/env 或对应 CLI 的默认登录凭据；填写后会优先使用此处的值。"
                color: page.subtleText
            }

            Kirigami.Heading {
                Kirigami.FormData.isSection: true
                text: "Codex"
            }

            QQC2.TextField {
                id: codexAuthPathField
                Kirigami.FormData.label: "Auth 文件路径:"
                Layout.fillWidth: true
                placeholderText: "留空默认 ~/.codex/auth.json"
            }

            Kirigami.Heading {
                Kirigami.FormData.isSection: true
                text: "Claude Code"
            }

            Kirigami.PasswordField {
                id: claudeTokenField
                Kirigami.FormData.label: "OAuth Token:"
                Layout.fillWidth: true
                placeholderText: "留空默认读取 CLAUDE_CODE_OAUTH_TOKEN 或 ~/.claude/.credentials.json"
            }

            Kirigami.Heading {
                Kirigami.FormData.isSection: true
                text: "Gemini CLI"
            }

            QQC2.TextField {
                id: geminiCredsPathField
                Kirigami.FormData.label: "凭据文件路径:"
                Layout.fillWidth: true
                placeholderText: "留空默认 ~/.gemini/oauth_creds.json"
            }

            QQC2.TextField {
                id: geminiClientIdField
                Kirigami.FormData.label: "OAuth Client ID:"
                Layout.fillWidth: true
                placeholderText: "可选，留空默认读取 GEMINI_OAUTH_CLIENT_ID"
            }

            Kirigami.PasswordField {
                id: geminiClientSecretField
                Kirigami.FormData.label: "OAuth Client Secret:"
                Layout.fillWidth: true
                placeholderText: "可选，留空默认读取 GEMINI_OAUTH_CLIENT_SECRET"
            }

            Kirigami.Heading {
                Kirigami.FormData.isSection: true
                text: "Z.ai"
            }

            Kirigami.PasswordField {
                id: zaiApiKeyField
                Kirigami.FormData.label: "API Key:"
                Layout.fillWidth: true
                placeholderText: "留空默认读取 Z_AI_API_KEY"
            }

            Kirigami.Heading {
                Kirigami.FormData.isSection: true
                text: "OpenCode Go"
            }

            QQC2.TextField {
                id: opencodeWorkspaceField
                Kirigami.FormData.label: "Workspace ID:"
                Layout.fillWidth: true
                placeholderText: "留空默认读取 OPENCODE_GO_WORKSPACE_ID"
            }

            Kirigami.PasswordField {
                id: opencodeCookieField
                Kirigami.FormData.label: "Auth Cookie:"
                Layout.fillWidth: true
                placeholderText: "留空默认读取 OPENCODE_GO_AUTH_COOKIE"
            }

            Kirigami.Heading {
                Kirigami.FormData.isSection: true
                text: "DeepSeek"
            }

            Kirigami.PasswordField {
                id: deepseekApiKeyField
                Kirigami.FormData.label: "API Key:"
                Layout.fillWidth: true
                placeholderText: "留空默认读取 DEEPSEEK_API_KEY"
            }

            Kirigami.Heading {
                Kirigami.FormData.isSection: true
                text: "Kimi (Moonshot)"
            }

            Kirigami.PasswordField {
                id: moonshotApiKeyField
                Kirigami.FormData.label: "API Key:"
                Layout.fillWidth: true
                placeholderText: "留空默认读取 MOONSHOT_API_KEY"
            }

            QQC2.TextField {
                id: moonshotApiBaseField
                Kirigami.FormData.label: "API Base URL:"
                Layout.fillWidth: true
                placeholderText: "留空默认 https://api.moonshot.cn（或 MOONSHOT_API_BASE）"
            }

            Kirigami.Heading {
                Kirigami.FormData.isSection: true
                text: "OpenRouter"
            }

            Kirigami.PasswordField {
                id: openrouterApiKeyField
                Kirigami.FormData.label: "API Key:"
                Layout.fillWidth: true
                placeholderText: "留空默认读取 OPENROUTER_API_KEY"
            }

            Kirigami.Heading {
                Kirigami.FormData.isSection: true
                text: "GitHub Copilot"
            }

            QQC2.Label {
                Layout.fillWidth: true
                wrapMode: Text.WordWrap
                text: "GitHub Copilot 直接复用 gh CLI 的登录状态（请通过 gh auth login 登录）。"
                color: page.subtleText
            }
        }
    }
}
