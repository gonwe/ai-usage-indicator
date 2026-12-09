import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

Item {
    id: page

    signal configurationChanged

    property alias cfg_codexAuthPath: codexAuthPathField.text
    property alias cfg_claudeOAuthToken: claudeTokenField.text
    property alias cfg_antigravityCliPath: antigravityCliPathField.text
    property alias cfg_zaiApiKey: zaiApiKeyField.text
    property alias cfg_opencodeWorkspaceId: opencodeWorkspaceField.text
    property alias cfg_opencodeAuthCookie: opencodeCookieField.text
    property alias cfg_deepseekApiKey: deepseekApiKeyField.text
    property alias cfg_moonshotApiKey: moonshotApiKeyField.text
    property alias cfg_moonshotApiBase: moonshotApiBaseField.text
    property alias cfg_openrouterApiKey: openrouterApiKeyField.text

    readonly property color subtleText: Kirigami.Theme.disabledTextColor
    readonly property color vivoBlue: "#415FFF"
    readonly property color vivoBlueSoft: Qt.rgba(0.255, 0.373, 1.0, 0.12)
    readonly property color cardBg: Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.045)

    QQC2.ScrollView {
        id: scroll
        anchors.fill: parent
        clip: true
        contentWidth: availableWidth

        ColumnLayout {
            width: scroll.availableWidth
            spacing: Kirigami.Units.mediumSpacing

            Item { Layout.preferredHeight: 2 }

            // Info Banner
            Rectangle {
                Layout.fillWidth: true
                Layout.leftMargin: Kirigami.Units.largeSpacing
                Layout.rightMargin: Kirigami.Units.largeSpacing
                implicitHeight: infoLabel.implicitHeight + Kirigami.Units.mediumSpacing * 2
                radius: 12
                color: page.vivoBlueSoft

                QQC2.Label {
                    id: infoLabel
                    anchors.fill: parent
                    anchors.margins: Kirigami.Units.mediumSpacing
                    wrapMode: Text.WordWrap
                    text: "留空时将自动读取环境变量、~/.config/ai-usage-indicator/env 或对应 CLI 的默认登录凭据；填写后会优先使用此处的值。"
                    color: page.vivoBlue
                    font.pointSize: Kirigami.Theme.smallFont.pointSize
                }
            }

            // Codex
            Rectangle {
                Layout.fillWidth: true
                Layout.leftMargin: Kirigami.Units.largeSpacing
                Layout.rightMargin: Kirigami.Units.largeSpacing
                implicitHeight: codexCol.implicitHeight + Kirigami.Units.largeSpacing * 2
                radius: 14
                color: page.cardBg

                ColumnLayout {
                    id: codexCol
                    anchors.fill: parent
                    anchors.margins: Kirigami.Units.largeSpacing
                    spacing: Kirigami.Units.smallSpacing

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Kirigami.Units.smallSpacing
                        Rectangle {
                            Layout.preferredWidth: 28; Layout.preferredHeight: 28; radius: 8; color: page.vivoBlueSoft
                            Kirigami.Icon { anchors.centerIn: parent; width: 16; height: 16; source: Qt.resolvedUrl("../../icons/codex-symbolic.svg"); isMask: true; color: page.vivoBlue }
                        }
                        QQC2.Label { Layout.fillWidth: true; text: "Codex"; font.weight: Font.DemiBold }
                        Rectangle {
                            implicitWidth: codexHint.implicitWidth + 12; implicitHeight: codexHint.implicitHeight + 4; radius: height / 2; color: page.vivoBlueSoft
                            QQC2.Label { id: codexHint; anchors.centerIn: parent; text: "留空默认读取"; color: page.vivoBlue; font.pointSize: Kirigami.Theme.smallFont.pointSize }
                        }
                    }

                    Kirigami.FormLayout {
                        Layout.fillWidth: true
                        QQC2.TextField {
                            id: codexAuthPathField
                            Kirigami.FormData.label: "Auth 文件路径:"
                            Layout.fillWidth: true
                            placeholderText: "留空默认 ~/.codex/auth.json"
                        }
                    }
                }
            }

            // Antigravity
            Rectangle {
                Layout.fillWidth: true
                Layout.leftMargin: Kirigami.Units.largeSpacing
                Layout.rightMargin: Kirigami.Units.largeSpacing
                implicitHeight: agyCol.implicitHeight + Kirigami.Units.largeSpacing * 2
                radius: 14
                color: page.cardBg

                ColumnLayout {
                    id: agyCol
                    anchors.fill: parent
                    anchors.margins: Kirigami.Units.largeSpacing
                    spacing: Kirigami.Units.smallSpacing

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Kirigami.Units.smallSpacing
                        Rectangle {
                            Layout.preferredWidth: 28; Layout.preferredHeight: 28; radius: 8; color: page.vivoBlueSoft
                            Kirigami.Icon { anchors.centerIn: parent; width: 16; height: 16; source: Qt.resolvedUrl("../../icons/antigravity-symbolic.svg"); isMask: true; color: page.vivoBlue }
                        }
                        QQC2.Label { Layout.fillWidth: true; text: "Antigravity"; font.weight: Font.DemiBold }
                        Rectangle {
                            implicitWidth: agyHint.implicitWidth + 12; implicitHeight: agyHint.implicitHeight + 4; radius: height / 2; color: page.vivoBlueSoft
                            QQC2.Label { id: agyHint; anchors.centerIn: parent; text: "留空默认读取"; color: page.vivoBlue; font.pointSize: Kirigami.Theme.smallFont.pointSize }
                        }
                    }

                    Kirigami.FormLayout {
                        Layout.fillWidth: true
                        QQC2.TextField {
                            id: antigravityCliPathField
                            Kirigami.FormData.label: "agy 路径:"
                            Layout.fillWidth: true
                            placeholderText: "留空默认自动查找 agy（需先运行 agy 登录）"
                        }
                    }
                }
            }

            // Claude Code
            Rectangle {
                Layout.fillWidth: true
                Layout.leftMargin: Kirigami.Units.largeSpacing
                Layout.rightMargin: Kirigami.Units.largeSpacing
                implicitHeight: claudeCol.implicitHeight + Kirigami.Units.largeSpacing * 2
                radius: 14
                color: page.cardBg

                ColumnLayout {
                    id: claudeCol
                    anchors.fill: parent
                    anchors.margins: Kirigami.Units.largeSpacing
                    spacing: Kirigami.Units.smallSpacing

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Kirigami.Units.smallSpacing
                        Rectangle {
                            Layout.preferredWidth: 28; Layout.preferredHeight: 28; radius: 8; color: page.vivoBlueSoft
                            Kirigami.Icon { anchors.centerIn: parent; width: 16; height: 16; source: Qt.resolvedUrl("../../icons/claude-symbolic.svg"); isMask: true; color: page.vivoBlue }
                        }
                        QQC2.Label { Layout.fillWidth: true; text: "Claude Code"; font.weight: Font.DemiBold }
                        Rectangle {
                            implicitWidth: claudeHint.implicitWidth + 12; implicitHeight: claudeHint.implicitHeight + 4; radius: height / 2; color: page.vivoBlueSoft
                            QQC2.Label { id: claudeHint; anchors.centerIn: parent; text: "留空默认读取"; color: page.vivoBlue; font.pointSize: Kirigami.Theme.smallFont.pointSize }
                        }
                    }

                    Kirigami.FormLayout {
                        Layout.fillWidth: true
                        Kirigami.PasswordField {
                            id: claudeTokenField
                            Kirigami.FormData.label: "OAuth Token:"
                            Layout.fillWidth: true
                            placeholderText: "留空默认读取 CLAUDE_CODE_OAUTH_TOKEN 或 ~/.claude/.credentials.json"
                        }
                    }
                }
            }

            // DeepSeek
            Rectangle {
                Layout.fillWidth: true
                Layout.leftMargin: Kirigami.Units.largeSpacing
                Layout.rightMargin: Kirigami.Units.largeSpacing
                implicitHeight: dsCol.implicitHeight + Kirigami.Units.largeSpacing * 2
                radius: 14
                color: page.cardBg

                ColumnLayout {
                    id: dsCol
                    anchors.fill: parent
                    anchors.margins: Kirigami.Units.largeSpacing
                    spacing: Kirigami.Units.smallSpacing

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Kirigami.Units.smallSpacing
                        Rectangle {
                            Layout.preferredWidth: 28; Layout.preferredHeight: 28; radius: 8; color: page.vivoBlueSoft
                            Kirigami.Icon { anchors.centerIn: parent; width: 16; height: 16; source: Qt.resolvedUrl("../../icons/deepseek-symbolic.svg"); isMask: true; color: page.vivoBlue }
                        }
                        QQC2.Label { Layout.fillWidth: true; text: "DeepSeek"; font.weight: Font.DemiBold }
                        Rectangle {
                            implicitWidth: dsHint.implicitWidth + 12; implicitHeight: dsHint.implicitHeight + 4; radius: height / 2; color: page.vivoBlueSoft
                            QQC2.Label { id: dsHint; anchors.centerIn: parent; text: "留空默认读取"; color: page.vivoBlue; font.pointSize: Kirigami.Theme.smallFont.pointSize }
                        }
                    }

                    Kirigami.FormLayout {
                        Layout.fillWidth: true
                        Kirigami.PasswordField {
                            id: deepseekApiKeyField
                            Kirigami.FormData.label: "API Key:"
                            Layout.fillWidth: true
                            placeholderText: "留空默认读取 DEEPSEEK_API_KEY"
                        }
                    }
                }
            }

            // Z.ai
            Rectangle {
                Layout.fillWidth: true
                Layout.leftMargin: Kirigami.Units.largeSpacing
                Layout.rightMargin: Kirigami.Units.largeSpacing
                implicitHeight: zaiCol.implicitHeight + Kirigami.Units.largeSpacing * 2
                radius: 14
                color: page.cardBg

                ColumnLayout {
                    id: zaiCol
                    anchors.fill: parent
                    anchors.margins: Kirigami.Units.largeSpacing
                    spacing: Kirigami.Units.smallSpacing

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Kirigami.Units.smallSpacing
                        Rectangle {
                            Layout.preferredWidth: 28; Layout.preferredHeight: 28; radius: 8; color: page.vivoBlueSoft
                            Kirigami.Icon { anchors.centerIn: parent; width: 16; height: 16; source: Qt.resolvedUrl("../../icons/zai-symbolic.svg"); isMask: true; color: page.vivoBlue }
                        }
                        QQC2.Label { Layout.fillWidth: true; text: "Z.ai"; font.weight: Font.DemiBold }
                        Rectangle {
                            implicitWidth: zaiHint.implicitWidth + 12; implicitHeight: zaiHint.implicitHeight + 4; radius: height / 2; color: page.vivoBlueSoft
                            QQC2.Label { id: zaiHint; anchors.centerIn: parent; text: "留空默认读取"; color: page.vivoBlue; font.pointSize: Kirigami.Theme.smallFont.pointSize }
                        }
                    }

                    Kirigami.FormLayout {
                        Layout.fillWidth: true
                        Kirigami.PasswordField {
                            id: zaiApiKeyField
                            Kirigami.FormData.label: "API Key:"
                            Layout.fillWidth: true
                            placeholderText: "留空默认读取 Z_AI_API_KEY"
                        }
                    }
                }
            }

            // OpenCode Go
            Rectangle {
                Layout.fillWidth: true
                Layout.leftMargin: Kirigami.Units.largeSpacing
                Layout.rightMargin: Kirigami.Units.largeSpacing
                implicitHeight: ocCol.implicitHeight + Kirigami.Units.largeSpacing * 2
                radius: 14
                color: page.cardBg

                ColumnLayout {
                    id: ocCol
                    anchors.fill: parent
                    anchors.margins: Kirigami.Units.largeSpacing
                    spacing: Kirigami.Units.smallSpacing

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Kirigami.Units.smallSpacing
                        Rectangle {
                            Layout.preferredWidth: 28; Layout.preferredHeight: 28; radius: 8; color: page.vivoBlueSoft
                            Kirigami.Icon { anchors.centerIn: parent; width: 16; height: 16; source: Qt.resolvedUrl("../../icons/opencode-go-symbolic.svg"); isMask: true; color: page.vivoBlue }
                        }
                        QQC2.Label { Layout.fillWidth: true; text: "OpenCode Go"; font.weight: Font.DemiBold }
                        Rectangle {
                            implicitWidth: ocHint.implicitWidth + 12; implicitHeight: ocHint.implicitHeight + 4; radius: height / 2; color: page.vivoBlueSoft
                            QQC2.Label { id: ocHint; anchors.centerIn: parent; text: "留空默认读取"; color: page.vivoBlue; font.pointSize: Kirigami.Theme.smallFont.pointSize }
                        }
                    }

                    Kirigami.FormLayout {
                        Layout.fillWidth: true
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
                    }
                }
            }

            // Kimi (Moonshot)
            Rectangle {
                Layout.fillWidth: true
                Layout.leftMargin: Kirigami.Units.largeSpacing
                Layout.rightMargin: Kirigami.Units.largeSpacing
                implicitHeight: kimiCol.implicitHeight + Kirigami.Units.largeSpacing * 2
                radius: 14
                color: page.cardBg

                ColumnLayout {
                    id: kimiCol
                    anchors.fill: parent
                    anchors.margins: Kirigami.Units.largeSpacing
                    spacing: Kirigami.Units.smallSpacing

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Kirigami.Units.smallSpacing
                        Rectangle {
                            Layout.preferredWidth: 28; Layout.preferredHeight: 28; radius: 8; color: page.vivoBlueSoft
                            Kirigami.Icon { anchors.centerIn: parent; width: 16; height: 16; source: Qt.resolvedUrl("../../icons/kimi-symbolic.svg"); isMask: true; color: page.vivoBlue }
                        }
                        QQC2.Label { Layout.fillWidth: true; text: "Kimi (Moonshot)"; font.weight: Font.DemiBold }
                        Rectangle {
                            implicitWidth: kimiHint.implicitWidth + 12; implicitHeight: kimiHint.implicitHeight + 4; radius: height / 2; color: page.vivoBlueSoft
                            QQC2.Label { id: kimiHint; anchors.centerIn: parent; text: "留空默认读取"; color: page.vivoBlue; font.pointSize: Kirigami.Theme.smallFont.pointSize }
                        }
                    }

                    Kirigami.FormLayout {
                        Layout.fillWidth: true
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
                    }
                }
            }

            // OpenRouter
            Rectangle {
                Layout.fillWidth: true
                Layout.leftMargin: Kirigami.Units.largeSpacing
                Layout.rightMargin: Kirigami.Units.largeSpacing
                implicitHeight: orCol.implicitHeight + Kirigami.Units.largeSpacing * 2
                radius: 14
                color: page.cardBg

                ColumnLayout {
                    id: orCol
                    anchors.fill: parent
                    anchors.margins: Kirigami.Units.largeSpacing
                    spacing: Kirigami.Units.smallSpacing

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Kirigami.Units.smallSpacing
                        Rectangle {
                            Layout.preferredWidth: 28; Layout.preferredHeight: 28; radius: 8; color: page.vivoBlueSoft
                            Kirigami.Icon { anchors.centerIn: parent; width: 16; height: 16; source: Qt.resolvedUrl("../../icons/openrouter-symbolic.svg"); isMask: true; color: page.vivoBlue }
                        }
                        QQC2.Label { Layout.fillWidth: true; text: "OpenRouter"; font.weight: Font.DemiBold }
                        Rectangle {
                            implicitWidth: orHint.implicitWidth + 12; implicitHeight: orHint.implicitHeight + 4; radius: height / 2; color: page.vivoBlueSoft
                            QQC2.Label { id: orHint; anchors.centerIn: parent; text: "留空默认读取"; color: page.vivoBlue; font.pointSize: Kirigami.Theme.smallFont.pointSize }
                        }
                    }

                    Kirigami.FormLayout {
                        Layout.fillWidth: true
                        Kirigami.PasswordField {
                            id: openrouterApiKeyField
                            Kirigami.FormData.label: "API Key:"
                            Layout.fillWidth: true
                            placeholderText: "留空默认读取 OPENROUTER_API_KEY"
                        }
                    }
                }
            }

            // GitHub Copilot
            Rectangle {
                Layout.fillWidth: true
                Layout.leftMargin: Kirigami.Units.largeSpacing
                Layout.rightMargin: Kirigami.Units.largeSpacing
                implicitHeight: copilotCol.implicitHeight + Kirigami.Units.largeSpacing * 2
                radius: 14
                color: page.cardBg

                ColumnLayout {
                    id: copilotCol
                    anchors.fill: parent
                    anchors.margins: Kirigami.Units.largeSpacing
                    spacing: Kirigami.Units.smallSpacing

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Kirigami.Units.smallSpacing
                        Rectangle {
                            Layout.preferredWidth: 28; Layout.preferredHeight: 28; radius: 8; color: page.vivoBlueSoft
                            Kirigami.Icon { anchors.centerIn: parent; width: 16; height: 16; source: Qt.resolvedUrl("../../icons/copilot-symbolic.svg"); isMask: true; color: page.vivoBlue }
                        }
                        QQC2.Label { Layout.fillWidth: true; text: "GitHub Copilot"; font.weight: Font.DemiBold }
                    }

                    QQC2.Label {
                        Layout.fillWidth: true
                        wrapMode: Text.WordWrap
                        text: "GitHub Copilot 直接复用 gh CLI 的登录状态（请通过 gh auth login 登录）。"
                        color: page.subtleText
                        font.pointSize: Kirigami.Theme.smallFont.pointSize
                    }
                }
            }

            Item { Layout.preferredHeight: Kirigami.Units.largeSpacing }
        }
    }
}
