import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

Item {
    id: page

    signal configurationChanged

    property alias cfg_showCodex: codexToggle.checked
    property alias cfg_showClaude: claudeToggle.checked
    property alias cfg_showAntigravity: antigravityToggle.checked
    property alias cfg_showCopilot: copilotToggle.checked
    property alias cfg_showZai: zaiToggle.checked
    property alias cfg_showOpenCodeGo: openCodeToggle.checked
    property alias cfg_showDeepSeek: deepSeekToggle.checked
    property alias cfg_showKimi: kimiToggle.checked
    property alias cfg_showOpenRouter: openRouterToggle.checked
    property string cfg_panelDisplayMode: "all"
    property alias cfg_showPanelIcons: panelIconsToggle.checked
    property alias cfg_refreshIntervalMinutes: refreshInterval.value

    readonly property color subtleText: Kirigami.Theme.disabledTextColor

    Kirigami.FormLayout {
        anchors.fill: parent
        anchors.margins: Kirigami.Units.largeSpacing

        Kirigami.Heading {
            Kirigami.FormData.isSection: true
            text: "数据来源"
        }

        QQC2.Label {
            Layout.fillWidth: true
            wrapMode: Text.WordWrap
            text: "选择要显示在面板和额度弹窗中的服务。"
            color: page.subtleText
        }

        RowLayout {
            Kirigami.FormData.label: "Codex"
            Kirigami.Icon {
                source: Qt.resolvedUrl("../../icons/codex-symbolic.svg")
                isMask: true
                Layout.preferredWidth: Kirigami.Units.iconSizes.small
                Layout.preferredHeight: Kirigami.Units.iconSizes.small
            }
            QQC2.CheckBox {
                id: codexToggle
                Layout.fillWidth: true
                text: "Codex CLI 已登录账户的额度"
            }
        }

        RowLayout {
            Kirigami.FormData.label: "Claude Code"
            Kirigami.Icon {
                source: Qt.resolvedUrl("../../icons/claude-symbolic.svg")
                isMask: true
                Layout.preferredWidth: Kirigami.Units.iconSizes.small
                Layout.preferredHeight: Kirigami.Units.iconSizes.small
            }
            QQC2.CheckBox {
                id: claudeToggle
                Layout.fillWidth: true
                text: "Claude Code 已登录账户或 OAuth 额度"
            }
        }

        RowLayout {
            Kirigami.FormData.label: "Antigravity"
            Kirigami.Icon {
                source: Qt.resolvedUrl("../../icons/antigravity-symbolic.svg")
                isMask: true
                Layout.preferredWidth: Kirigami.Units.iconSizes.small
                Layout.preferredHeight: Kirigami.Units.iconSizes.small
            }
            QQC2.CheckBox {
                id: antigravityToggle
                Layout.fillWidth: true
                text: "Antigravity CLI (agy) 模型配额"
            }
        }

        RowLayout {
            Kirigami.FormData.label: "GitHub Copilot"
            Kirigami.Icon {
                source: Qt.resolvedUrl("../../icons/copilot-symbolic.svg")
                isMask: true
                Layout.preferredWidth: Kirigami.Units.iconSizes.small
                Layout.preferredHeight: Kirigami.Units.iconSizes.small
            }
            QQC2.CheckBox {
                id: copilotToggle
                Layout.fillWidth: true
                text: "读取 gh 已登录账户的高级请求额度"
            }
        }

        RowLayout {
            Kirigami.FormData.label: "Z.ai"
            Kirigami.Icon {
                source: Qt.resolvedUrl("../../icons/zai-symbolic.svg")
                isMask: true
                Layout.preferredWidth: Kirigami.Units.iconSizes.small
                Layout.preferredHeight: Kirigami.Units.iconSizes.small
            }
            QQC2.CheckBox {
                id: zaiToggle
                Layout.fillWidth: true
                text: "Coding Plan 周期额度"
            }
        }

        RowLayout {
            Kirigami.FormData.label: "OpenCode Go"
            Kirigami.Icon {
                source: Qt.resolvedUrl("../../icons/opencode-go-symbolic.svg")
                isMask: true
                Layout.preferredWidth: Kirigami.Units.iconSizes.small
                Layout.preferredHeight: Kirigami.Units.iconSizes.small
            }
            QQC2.CheckBox {
                id: openCodeToggle
                Layout.fillWidth: true
                text: "工作区用量周期"
            }
        }

        RowLayout {
            Kirigami.FormData.label: "DeepSeek"
            Kirigami.Icon {
                source: Qt.resolvedUrl("../../icons/deepseek-symbolic.svg")
                isMask: true
                Layout.preferredWidth: Kirigami.Units.iconSizes.small
                Layout.preferredHeight: Kirigami.Units.iconSizes.small
            }
            QQC2.CheckBox {
                id: deepSeekToggle
                Layout.fillWidth: true
                text: "API 账户余额"
            }
        }

        RowLayout {
            Kirigami.FormData.label: "Kimi"
            Kirigami.Icon {
                source: Qt.resolvedUrl("../../icons/kimi-symbolic.svg")
                isMask: true
                Layout.preferredWidth: Kirigami.Units.iconSizes.small
                Layout.preferredHeight: Kirigami.Units.iconSizes.small
            }
            QQC2.CheckBox {
                id: kimiToggle
                Layout.fillWidth: true
                text: "Moonshot API 账户余额"
            }
        }

        RowLayout {
            Kirigami.FormData.label: "OpenRouter"
            Kirigami.Icon {
                source: Qt.resolvedUrl("../../icons/openrouter-symbolic.svg")
                isMask: true
                Layout.preferredWidth: Kirigami.Units.iconSizes.small
                Layout.preferredHeight: Kirigami.Units.iconSizes.small
            }
            QQC2.CheckBox {
                id: openRouterToggle
                Layout.fillWidth: true
                text: "API 点数余额与 Key 限额"
            }
        }

        Kirigami.Heading {
            Kirigami.FormData.isSection: true
            text: "面板显示"
        }

        QQC2.ComboBox {
            id: panelModeCombo
            Kirigami.FormData.label: "显示模式"
            model: [
                { text: "全部窗口（如 62%/88%）", value: "all" },
                { text: "仅主要值", value: "primary" }
            ]
            textRole: "text"
            valueRole: "value"
            currentIndex: page.cfg_panelDisplayMode === "primary" ? 1 : 0
            onActivated: function(index) {
                page.cfg_panelDisplayMode = index === 1 ? "primary" : "all"
                page.configurationChanged()
            }
        }

        QQC2.CheckBox {
            id: panelIconsToggle
            Kirigami.FormData.label: "面板图标"
            text: "在任务栏面板中显示服务图标"
        }

        Kirigami.Heading {
            Kirigami.FormData.isSection: true
            text: "刷新设置"
        }

        QQC2.SpinBox {
            id: refreshInterval
            Kirigami.FormData.label: "自动刷新间隔"
            from: 1
            to: 240
            editable: true
            value: 5
            textFromValue: function(value) {
                return value + " 分钟"
            }
            valueFromText: function(text, locale) {
                const match = text.match(/\d+/)
                const parsed = match ? Number(match[0]) : 5
                return Math.max(1, Math.min(240, parsed))
            }
        }
    }
}
