import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

Item {
    id: page

    signal configurationChanged

    property alias cfg_showCodex: codexSwitch.checked
    property alias cfg_showClaude: claudeSwitch.checked
    property alias cfg_showAntigravity: antigravitySwitch.checked
    property alias cfg_showCopilot: copilotSwitch.checked
    property alias cfg_showZai: zaiSwitch.checked
    property alias cfg_showOpenCodeGo: openCodeSwitch.checked
    property alias cfg_showDeepSeek: deepSeekSwitch.checked
    property alias cfg_showKimi: kimiSwitch.checked
    property alias cfg_showOpenRouter: openRouterSwitch.checked

    property string cfg_panelDisplayMode: "dual"
    property string cfg_panelLayoutStyle: "stacked"
    property string cfg_antigravityPanelGroup: "gemini"
    property string cfg_popupColumns: "auto"
    property alias cfg_showPanelIcons: panelIconsSwitch.checked
    property alias cfg_refreshIntervalMinutes: refreshInterval.value

    readonly property color subtleText: Kirigami.Theme.disabledTextColor
    readonly property color vivoBlue: "#415FFF"
    readonly property color vivoBlueSoft: Qt.rgba(0.255, 0.373, 1.0, 0.12)
    readonly property color cardBg: Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.045)
    readonly property color subCardBg: Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.04)

    QQC2.ScrollView {
        id: scroll
        anchors.fill: parent
        clip: true
        contentWidth: availableWidth

        ColumnLayout {
            width: scroll.availableWidth
            spacing: Kirigami.Units.largeSpacing

            Item { Layout.preferredHeight: 2 }

            // Card 1: Data Sources
            Rectangle {
                Layout.fillWidth: true
                Layout.leftMargin: Kirigami.Units.largeSpacing
                Layout.rightMargin: Kirigami.Units.largeSpacing
                implicitHeight: sourcesCol.implicitHeight + Kirigami.Units.largeSpacing * 2
                radius: 16
                color: page.cardBg

                ColumnLayout {
                    id: sourcesCol
                    anchors.fill: parent
                    anchors.margins: Kirigami.Units.largeSpacing
                    spacing: Kirigami.Units.mediumSpacing

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Kirigami.Units.smallSpacing

                        Rectangle {
                            Layout.preferredWidth: 4
                            Layout.preferredHeight: 16
                            radius: 2
                            color: page.vivoBlue
                        }

                        QQC2.Label {
                            text: "数据来源"
                            font.pointSize: Kirigami.Theme.defaultFont.pointSize + 1
                            font.weight: Font.DemiBold
                        }

                        QQC2.Label {
                            Layout.fillWidth: true
                            text: "选择在状态栏与弹窗中显示的服务"
                            color: page.subtleText
                            font.pointSize: Kirigami.Theme.smallFont.pointSize
                            elide: Text.ElideRight
                        }
                    }

                    GridLayout {
                        id: sourcesGrid
                        Layout.fillWidth: true
                        columns: width >= 460 ? 2 : 1
                        columnSpacing: Kirigami.Units.smallSpacing
                        rowSpacing: Kirigami.Units.smallSpacing

                        // Codex
                        Rectangle {
                            Layout.fillWidth: true
                            implicitHeight: 54
                            radius: 12
                            color: page.subCardBg
                            RowLayout {
                                anchors.fill: parent
                                anchors.margins: Kirigami.Units.smallSpacing * 1.5
                                spacing: Kirigami.Units.smallSpacing * 1.5
                                Rectangle {
                                    Layout.preferredWidth: 32
                                    Layout.preferredHeight: 32
                                    radius: 9
                                    color: page.vivoBlueSoft
                                    Kirigami.Icon {
                                        anchors.centerIn: parent
                                        width: 18; height: 18
                                        source: Qt.resolvedUrl("../../icons/codex-symbolic.svg")
                                        isMask: true; color: page.vivoBlue
                                    }
                                }
                                ColumnLayout {
                                    Layout.fillWidth: true; spacing: 0
                                    QQC2.Label { text: "Codex"; font.weight: Font.DemiBold; elide: Text.ElideRight; Layout.fillWidth: true }
                                    QQC2.Label { text: "Codex CLI 5h / 7天额度"; color: page.subtleText; font.pointSize: Kirigami.Theme.smallFont.pointSize; elide: Text.ElideRight; Layout.fillWidth: true }
                                }
                                QQC2.Switch { id: codexSwitch }
                            }
                        }

                        // Antigravity
                        Rectangle {
                            Layout.fillWidth: true
                            implicitHeight: 54
                            radius: 12
                            color: page.subCardBg
                            RowLayout {
                                anchors.fill: parent
                                anchors.margins: Kirigami.Units.smallSpacing * 1.5
                                spacing: Kirigami.Units.smallSpacing * 1.5
                                Rectangle {
                                    Layout.preferredWidth: 32
                                    Layout.preferredHeight: 32
                                    radius: 9
                                    color: page.vivoBlueSoft
                                    Kirigami.Icon {
                                        anchors.centerIn: parent
                                        width: 18; height: 18
                                        source: Qt.resolvedUrl("../../icons/antigravity-symbolic.svg")
                                        isMask: true; color: page.vivoBlue
                                    }
                                }
                                ColumnLayout {
                                    Layout.fillWidth: true; spacing: 0
                                    QQC2.Label { text: "Antigravity"; font.weight: Font.DemiBold; elide: Text.ElideRight; Layout.fillWidth: true }
                                    QQC2.Label { text: "agy 模型组配额 (Gemini/Claude)"; color: page.subtleText; font.pointSize: Kirigami.Theme.smallFont.pointSize; elide: Text.ElideRight; Layout.fillWidth: true }
                                }
                                QQC2.Switch { id: antigravitySwitch }
                            }
                        }

                        // Claude Code
                        Rectangle {
                            Layout.fillWidth: true
                            implicitHeight: 54
                            radius: 12
                            color: page.subCardBg
                            RowLayout {
                                anchors.fill: parent
                                anchors.margins: Kirigami.Units.smallSpacing * 1.5
                                spacing: Kirigami.Units.smallSpacing * 1.5
                                Rectangle {
                                    Layout.preferredWidth: 32
                                    Layout.preferredHeight: 32
                                    radius: 9
                                    color: page.vivoBlueSoft
                                    Kirigami.Icon {
                                        anchors.centerIn: parent
                                        width: 18; height: 18
                                        source: Qt.resolvedUrl("../../icons/claude-symbolic.svg")
                                        isMask: true; color: page.vivoBlue
                                    }
                                }
                                ColumnLayout {
                                    Layout.fillWidth: true; spacing: 0
                                    QQC2.Label { text: "Claude Code"; font.weight: Font.DemiBold; elide: Text.ElideRight; Layout.fillWidth: true }
                                    QQC2.Label { text: "订阅 5h / 7天 / Opus"; color: page.subtleText; font.pointSize: Kirigami.Theme.smallFont.pointSize; elide: Text.ElideRight; Layout.fillWidth: true }
                                }
                                QQC2.Switch { id: claudeSwitch }
                            }
                        }

                        // GitHub Copilot
                        Rectangle {
                            Layout.fillWidth: true
                            implicitHeight: 54
                            radius: 12
                            color: page.subCardBg
                            RowLayout {
                                anchors.fill: parent
                                anchors.margins: Kirigami.Units.smallSpacing * 1.5
                                spacing: Kirigami.Units.smallSpacing * 1.5
                                Rectangle {
                                    Layout.preferredWidth: 32
                                    Layout.preferredHeight: 32
                                    radius: 9
                                    color: page.vivoBlueSoft
                                    Kirigami.Icon {
                                        anchors.centerIn: parent
                                        width: 18; height: 18
                                        source: Qt.resolvedUrl("../../icons/copilot-symbolic.svg")
                                        isMask: true; color: page.vivoBlue
                                    }
                                }
                                ColumnLayout {
                                    Layout.fillWidth: true; spacing: 0
                                    QQC2.Label { text: "GitHub Copilot"; font.weight: Font.DemiBold; elide: Text.ElideRight; Layout.fillWidth: true }
                                    QQC2.Label { text: "gh CLI 高级请求额度"; color: page.subtleText; font.pointSize: Kirigami.Theme.smallFont.pointSize; elide: Text.ElideRight; Layout.fillWidth: true }
                                }
                                QQC2.Switch { id: copilotSwitch }
                            }
                        }

                        // Z.ai
                        Rectangle {
                            Layout.fillWidth: true
                            implicitHeight: 54
                            radius: 12
                            color: page.subCardBg
                            RowLayout {
                                anchors.fill: parent
                                anchors.margins: Kirigami.Units.smallSpacing * 1.5
                                spacing: Kirigami.Units.smallSpacing * 1.5
                                Rectangle {
                                    Layout.preferredWidth: 32
                                    Layout.preferredHeight: 32
                                    radius: 9
                                    color: page.vivoBlueSoft
                                    Kirigami.Icon {
                                        anchors.centerIn: parent
                                        width: 18; height: 18
                                        source: Qt.resolvedUrl("../../icons/zai-symbolic.svg")
                                        isMask: true; color: page.vivoBlue
                                    }
                                }
                                ColumnLayout {
                                    Layout.fillWidth: true; spacing: 0
                                    QQC2.Label { text: "Z.ai"; font.weight: Font.DemiBold; elide: Text.ElideRight; Layout.fillWidth: true }
                                    QQC2.Label { text: "Coding Plan 周期额度"; color: page.subtleText; font.pointSize: Kirigami.Theme.smallFont.pointSize; elide: Text.ElideRight; Layout.fillWidth: true }
                                }
                                QQC2.Switch { id: zaiSwitch }
                            }
                        }

                        // OpenCode Go
                        Rectangle {
                            Layout.fillWidth: true
                            implicitHeight: 54
                            radius: 12
                            color: page.subCardBg
                            RowLayout {
                                anchors.fill: parent
                                anchors.margins: Kirigami.Units.smallSpacing * 1.5
                                spacing: Kirigami.Units.smallSpacing * 1.5
                                Rectangle {
                                    Layout.preferredWidth: 32
                                    Layout.preferredHeight: 32
                                    radius: 9
                                    color: page.vivoBlueSoft
                                    Kirigami.Icon {
                                        anchors.centerIn: parent
                                        width: 18; height: 18
                                        source: Qt.resolvedUrl("../../icons/opencode-go-symbolic.svg")
                                        isMask: true; color: page.vivoBlue
                                    }
                                }
                                ColumnLayout {
                                    Layout.fillWidth: true; spacing: 0
                                    QQC2.Label { text: "OpenCode Go"; font.weight: Font.DemiBold; elide: Text.ElideRight; Layout.fillWidth: true }
                                    QQC2.Label { text: "工作区用量周期"; color: page.subtleText; font.pointSize: Kirigami.Theme.smallFont.pointSize; elide: Text.ElideRight; Layout.fillWidth: true }
                                }
                                QQC2.Switch { id: openCodeSwitch }
                            }
                        }

                        // DeepSeek
                        Rectangle {
                            Layout.fillWidth: true
                            implicitHeight: 54
                            radius: 12
                            color: page.subCardBg
                            RowLayout {
                                anchors.fill: parent
                                anchors.margins: Kirigami.Units.smallSpacing * 1.5
                                spacing: Kirigami.Units.smallSpacing * 1.5
                                Rectangle {
                                    Layout.preferredWidth: 32
                                    Layout.preferredHeight: 32
                                    radius: 9
                                    color: page.vivoBlueSoft
                                    Kirigami.Icon {
                                        anchors.centerIn: parent
                                        width: 18; height: 18
                                        source: Qt.resolvedUrl("../../icons/deepseek-symbolic.svg")
                                        isMask: true; color: page.vivoBlue
                                    }
                                }
                                ColumnLayout {
                                    Layout.fillWidth: true; spacing: 0
                                    QQC2.Label { text: "DeepSeek"; font.weight: Font.DemiBold; elide: Text.ElideRight; Layout.fillWidth: true }
                                    QQC2.Label { text: "API 账户总/赠送/充值余额"; color: page.subtleText; font.pointSize: Kirigami.Theme.smallFont.pointSize; elide: Text.ElideRight; Layout.fillWidth: true }
                                }
                                QQC2.Switch { id: deepSeekSwitch }
                            }
                        }

                        // Kimi
                        Rectangle {
                            Layout.fillWidth: true
                            implicitHeight: 54
                            radius: 12
                            color: page.subCardBg
                            RowLayout {
                                anchors.fill: parent
                                anchors.margins: Kirigami.Units.smallSpacing * 1.5
                                spacing: Kirigami.Units.smallSpacing * 1.5
                                Rectangle {
                                    Layout.preferredWidth: 32
                                    Layout.preferredHeight: 32
                                    radius: 9
                                    color: page.vivoBlueSoft
                                    Kirigami.Icon {
                                        anchors.centerIn: parent
                                        width: 18; height: 18
                                        source: Qt.resolvedUrl("../../icons/kimi-symbolic.svg")
                                        isMask: true; color: page.vivoBlue
                                    }
                                }
                                ColumnLayout {
                                    Layout.fillWidth: true; spacing: 0
                                    QQC2.Label { text: "Kimi"; font.weight: Font.DemiBold; elide: Text.ElideRight; Layout.fillWidth: true }
                                    QQC2.Label { text: "Moonshot API 账户余额"; color: page.subtleText; font.pointSize: Kirigami.Theme.smallFont.pointSize; elide: Text.ElideRight; Layout.fillWidth: true }
                                }
                                QQC2.Switch { id: kimiSwitch }
                            }
                        }

                        // OpenRouter
                        Rectangle {
                            Layout.fillWidth: true
                            implicitHeight: 54
                            radius: 12
                            color: page.subCardBg
                            RowLayout {
                                anchors.fill: parent
                                anchors.margins: Kirigami.Units.smallSpacing * 1.5
                                spacing: Kirigami.Units.smallSpacing * 1.5
                                Rectangle {
                                    Layout.preferredWidth: 32
                                    Layout.preferredHeight: 32
                                    radius: 9
                                    color: page.vivoBlueSoft
                                    Kirigami.Icon {
                                        anchors.centerIn: parent
                                        width: 18; height: 18
                                        source: Qt.resolvedUrl("../../icons/openrouter-symbolic.svg")
                                        isMask: true; color: page.vivoBlue
                                    }
                                }
                                ColumnLayout {
                                    Layout.fillWidth: true; spacing: 0
                                    QQC2.Label { text: "OpenRouter"; font.weight: Font.DemiBold; elide: Text.ElideRight; Layout.fillWidth: true }
                                    QQC2.Label { text: "API 点数余额与 Key 限额"; color: page.subtleText; font.pointSize: Kirigami.Theme.smallFont.pointSize; elide: Text.ElideRight; Layout.fillWidth: true }
                                }
                                QQC2.Switch { id: openRouterSwitch }
                            }
                        }
                    }
                }
            }

            // Card 2: Panel Layout
            Rectangle {
                Layout.fillWidth: true
                Layout.leftMargin: Kirigami.Units.largeSpacing
                Layout.rightMargin: Kirigami.Units.largeSpacing
                implicitHeight: panelCol.implicitHeight + Kirigami.Units.largeSpacing * 2
                radius: 16
                color: page.cardBg

                ColumnLayout {
                    id: panelCol
                    anchors.fill: parent
                    anchors.margins: Kirigami.Units.largeSpacing
                    spacing: Kirigami.Units.mediumSpacing

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Kirigami.Units.smallSpacing
                        Rectangle { Layout.preferredWidth: 4; Layout.preferredHeight: 16; radius: 2; color: page.vivoBlue }
                        QQC2.Label {
                            text: "状态栏布局"
                            font.pointSize: Kirigami.Theme.defaultFont.pointSize + 1
                            font.weight: Font.DemiBold
                        }
                    }

                    Kirigami.FormLayout {
                        Layout.fillWidth: true

                        QQC2.ComboBox {
                            id: displayModeCombo
                            Kirigami.FormData.label: "窗口显示模式:"
                            Layout.fillWidth: true
                            model: [
                                { text: "5小时与周额度分开显示", value: "dual" },
                                { text: "仅显示 5小时额度", value: "5h" },
                                { text: "仅显示周额度 (7天)", value: "7d" },
                                { text: "仅显示单一主要值", value: "primary" }
                            ]
                            textRole: "text"
                            valueRole: "value"
                            currentIndex: {
                                const m = page.cfg_panelDisplayMode
                                if (m === "5h") return 1
                                if (m === "7d") return 2
                                if (m === "primary") return 3
                                return 0
                            }
                            onActivated: function(index) {
                                const values = ["dual", "5h", "7d", "primary"]
                                page.cfg_panelDisplayMode = values[index] || "dual"
                                page.configurationChanged()
                            }
                        }

                        QQC2.ComboBox {
                            id: layoutStyleCombo
                            Kirigami.FormData.label: "状态栏排版样式:"
                            Layout.fillWidth: true
                            model: [
                                { text: "双行堆叠（上 5h / 下 7d，省空间）", value: "stacked" },
                                { text: "单行分开（5h 100% · 7d 46%）", value: "inline" },
                                { text: "极简斜杠（100%/46%）", value: "compact" }
                            ]
                            textRole: "text"
                            valueRole: "value"
                            currentIndex: {
                                const s = page.cfg_panelLayoutStyle
                                if (s === "inline") return 1
                                if (s === "compact") return 2
                                return 0
                            }
                            onActivated: function(index) {
                                const values = ["stacked", "inline", "compact"]
                                page.cfg_panelLayoutStyle = values[index] || "stacked"
                                page.configurationChanged()
                            }
                        }

                        QQC2.ComboBox {
                            id: agyGroupCombo
                            Kirigami.FormData.label: "Antigravity 核心模型:"
                            Layout.fillWidth: true
                            model: [
                                { text: "Gemini 模型组（5h / 7天）", value: "gemini" },
                                { text: "Claude / GPT 模型组（5h / 7天）", value: "claude" },
                                { text: "两组概览（G 最低 · C 最低）", value: "both" }
                            ]
                            textRole: "text"
                            valueRole: "value"
                            currentIndex: {
                                const g = page.cfg_antigravityPanelGroup
                                if (g === "claude") return 1
                                if (g === "both") return 2
                                return 0
                            }
                            onActivated: function(index) {
                                const values = ["gemini", "claude", "both"]
                                page.cfg_antigravityPanelGroup = values[index] || "gemini"
                                page.configurationChanged()
                            }
                        }

                        QQC2.Switch {
                            id: panelIconsSwitch
                            Kirigami.FormData.label: "显示服务图标:"
                            text: "在状态栏中显示各服务图标"
                        }
                    }
                }
            }

            // Card 3: Popup & Refresh
            Rectangle {
                Layout.fillWidth: true
                Layout.leftMargin: Kirigami.Units.largeSpacing
                Layout.rightMargin: Kirigami.Units.largeSpacing
                implicitHeight: popupCol.implicitHeight + Kirigami.Units.largeSpacing * 2
                radius: 16
                color: page.cardBg

                ColumnLayout {
                    id: popupCol
                    anchors.fill: parent
                    anchors.margins: Kirigami.Units.largeSpacing
                    spacing: Kirigami.Units.mediumSpacing

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Kirigami.Units.smallSpacing
                        Rectangle { Layout.preferredWidth: 4; Layout.preferredHeight: 16; radius: 2; color: page.vivoBlue }
                        QQC2.Label {
                            text: "弹窗与刷新"
                            font.pointSize: Kirigami.Theme.defaultFont.pointSize + 1
                            font.weight: Font.DemiBold
                        }
                    }

                    Kirigami.FormLayout {
                        Layout.fillWidth: true

                        QQC2.ComboBox {
                            id: popupColsCombo
                            Kirigami.FormData.label: "弹窗卡片列数:"
                            Layout.fillWidth: true
                            model: [
                                { text: "自动（宽屏双列，窄屏单列）", value: "auto" },
                                { text: "固定双列", value: "2" },
                                { text: "固定单列", value: "1" }
                            ]
                            textRole: "text"
                            valueRole: "value"
                            currentIndex: {
                                const c = page.cfg_popupColumns
                                if (c === "2") return 1
                                if (c === "1") return 2
                                return 0
                            }
                            onActivated: function(index) {
                                const values = ["auto", "2", "1"]
                                page.cfg_popupColumns = values[index] || "auto"
                                page.configurationChanged()
                            }
                        }

                        QQC2.SpinBox {
                            id: refreshInterval
                            Kirigami.FormData.label: "自动刷新间隔:"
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
            }

            Item { Layout.preferredHeight: Kirigami.Units.largeSpacing }
        }
    }
}
