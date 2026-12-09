import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasmoid
import org.kde.plasma.plasma5support as Plasma5Support

PlasmoidItem {
    id: root

    property var quotaData: ({})
    property double nowMs: Date.now()
    readonly property string fetchCommand: Qt.resolvedUrl("../code/fetch.py").toString().replace(/^file:\/\//, "")
    readonly property var providerDefinitions: [
        { id: "codex", name: "Codex", configKey: "showCodex" },
        { id: "claude", name: "Claude Code", configKey: "showClaude" },
        { id: "antigravity", name: "Antigravity", configKey: "showAntigravity" },
        { id: "copilot", name: "GitHub Copilot", configKey: "showCopilot" },
        { id: "zai", name: "Z.ai", configKey: "showZai" },
        { id: "opencode-go", name: "OpenCode Go", configKey: "showOpenCodeGo" },
        { id: "deepseek", name: "DeepSeek", configKey: "showDeepSeek" },
        { id: "kimi", name: "Kimi", configKey: "showKimi" },
        { id: "openrouter", name: "OpenRouter", configKey: "showOpenRouter" }
    ]
    readonly property var activeDefinitions: providerDefinitions.filter(function(item) {
        return Boolean(Plasmoid.configuration[item.configKey])
    })
    readonly property var activeProviderIds: activeDefinitions.map(function(item) { return item.id })
    readonly property string currentCommand: fetchCommand + " --providers=" + activeProviderIds.join(",") + " --applet-id=" + Plasmoid.id
    readonly property var providerResults: quotaData.providers || []
    readonly property var activeProviders: activeDefinitions.map(function(definition) {
        const result = root.providerResults.find(function(item) { return item.id === definition.id })
        return {
            id: definition.id,
            name: definition.name,
            ok: result ? result.ok : false,
            error: result ? result.error : "",
            subtitle: result ? result.subtitle : "",
            badge: result ? result.badge : "",
            panelValue: result ? result.panelValue : "",
            panelValues: (result && Array.isArray(result.panelValues)) ? result.panelValues : [],
            metrics: (result && Array.isArray(result.metrics)) ? result.metrics : [],
            details: (result && Array.isArray(result.details)) ? result.details : [],
            description: result ? result.description : ""
        }
    })

    readonly property color secondaryText: Kirigami.Theme.disabledTextColor
    readonly property color vivoBlue: "#415FFF"
    readonly property color vivoBlueDeep: "#3049E6"
    readonly property color vivoBlueSoft: Qt.rgba(0.255, 0.373, 1.0, 0.12)
    readonly property color warnColor: "#FF8A00"
    readonly property color dangerColor: "#F5455C"
    readonly property color cardColor: Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.05)

    readonly property var overallMinRemaining: {
        let minVal = null
        for (let i = 0; i < activeProviders.length; i++) {
            const pMin = providerMinRemaining(activeProviders[i])
            if (pMin !== null && (minVal === null || pMin < minVal))
                minVal = pMin
        }
        return minVal
    }

    function iconUrl(providerId) {
        return Qt.resolvedUrl("../icons/" + providerId + "-symbolic.svg")
    }

    function formatTime(timestamp) {
        return timestamp ? Qt.formatTime(new Date(timestamp), "HH:mm") : ""
    }

    function formatReset(timestamp) {
        if (!timestamp)
            return ""
        const date = new Date(timestamp)
        const diffMs = timestamp - root.nowMs
        const dateStr = (diffMs >= 0 && diffMs < 86400000)
            ? Qt.formatTime(date, "HH:mm")
            : Qt.formatDateTime(date, "MM-dd HH:mm")
        if (diffMs <= 0)
            return dateStr
        const totalMins = Math.floor(diffMs / 60000)
        const days = Math.floor(totalMins / 1440)
        const hours = Math.floor((totalMins % 1440) / 60)
        const mins = totalMins % 60
        if (days > 0)
            return dateStr + "（" + days + "天" + hours + "小时后）"
        if (hours > 0)
            return dateStr + "（" + hours + "小时" + mins + "分后）"
        return dateStr + "（" + Math.max(1, mins) + "分后）"
    }

    function statusColor(remaining) {
        if (remaining === undefined || remaining === null)
            return root.vivoBlue
        if (remaining < 20)
            return root.dangerColor
        if (remaining < 50)
            return root.warnColor
        return root.vivoBlue
    }

    function metricValueColor(metricItem) {
        if (metricItem && metricItem.remaining !== undefined && metricItem.remaining !== null)
            return root.statusColor(metricItem.remaining)
        return Kirigami.Theme.textColor
    }

    function providerMinRemaining(provider) {
        if (!provider || !provider.ok || !Array.isArray(provider.metrics))
            return null
        let minVal = null
        for (let i = 0; i < provider.metrics.length; i++) {
            const rem = provider.metrics[i].remaining
            if (rem !== undefined && rem !== null) {
                if (minVal === null || rem < minVal)
                    minVal = rem
            }
        }
        return minVal
    }

    function formatTooltipText() {
        if (activeProviders.length === 0)
            return "请在设置中选择数据来源"
        return activeProviders.map(function(provider) {
            if (!provider.ok)
                return provider.name + ": " + (provider.error || "--")
            if (provider.metrics.length === 0)
                return provider.name + ": --"
            const parts = provider.metrics.map(function(m) {
                return m.label + " " + m.value
            })
            return provider.name + ": " + parts.join(" · ")
        }).join("\n")
    }

    function acceptOutput(output) {
        try {
            const parsed = JSON.parse(output)
            if (parsed && Array.isArray(parsed.providers)) {
                quotaData = parsed
                nowMs = Date.now()
            }
        } catch (error) {
            // Keep the last usable snapshot if a command returns malformed output.
        }
    }

    function refreshNow() {
        quotaSource.disconnectSource(currentCommand)
        Qt.callLater(function() {
            if (activeProviderIds.length > 0)
                quotaSource.connectSource(currentCommand)
        })
    }

    function openSettings() {
        const action = Plasmoid.internalAction("configure")
        if (action)
            action.trigger()
    }

    toolTipMainText: "AI 用量"
    toolTipSubText: formatTooltipText()
    toolTipTextFormat: Text.PlainText

    Timer {
        id: countdownTimer
        interval: 60000
        running: true
        repeat: true
        onTriggered: root.nowMs = Date.now()
    }

    Timer {
        id: startupRefreshRetry
        interval: 30000
        running: true
        repeat: false
        onTriggered: {
            if (root.activeProviderIds.length > 0)
                root.refreshNow()
        }
    }

    Timer {
        id: configRefreshTimer
        interval: 400
        running: false
        repeat: false
        onTriggered: {
            if (root.activeProviderIds.length > 0)
                root.refreshNow()
        }
    }

    Connections {
        target: Plasmoid.configuration
        function onValueChanged() {
            configRefreshTimer.restart()
        }
    }

    Plasma5Support.DataSource {
        id: quotaSource
        engine: "executable"
        interval: Math.max(1, Number(Plasmoid.configuration.refreshIntervalMinutes || 5)) * 60000
        connectedSources: root.activeProviderIds.length > 0 ? [root.currentCommand] : []

        onNewData: (sourceName, sourceData) => {
            if (sourceName === root.currentCommand && sourceData.stdout)
                root.acceptOutput(sourceData.stdout)
        }
    }

    compactRepresentation: Item {
        id: compactRoot

        implicitWidth: compactRow.implicitWidth + Kirigami.Units.smallSpacing * 2
        implicitHeight: Math.max(compactRow.implicitHeight, Kirigami.Units.iconSizes.small)
        Layout.minimumWidth: implicitWidth
        Layout.preferredWidth: implicitWidth
        Layout.maximumWidth: implicitWidth

        RowLayout {
            id: compactRow
            anchors.centerIn: parent
            spacing: Kirigami.Units.smallSpacing * 1.5

            Repeater {
                model: root.activeProviders

                delegate: RowLayout {
                    required property var modelData
                    readonly property var minRem: root.providerMinRemaining(modelData)
                    spacing: Kirigami.Units.smallSpacing / 2

                    Kirigami.Icon {
                        visible: Plasmoid.configuration.showPanelIcons !== false
                        Layout.preferredWidth: Kirigami.Units.iconSizes.small
                        Layout.preferredHeight: Kirigami.Units.iconSizes.small
                        source: root.iconUrl(modelData.id)
                        isMask: true
                        color: Kirigami.Theme.textColor
                    }

                    QQC2.Label {
                        text: compactRoot.compactValue(modelData)
                        font.pointSize: 9
                        font.weight: Font.Medium
                        color: (minRem !== null && minRem < 20)
                            ? Kirigami.Theme.negativeTextColor
                            : Kirigami.Theme.textColor
                    }
                }
            }
        }

        function compactValue(provider) {
            if (!provider.ok)
                return "--"
            const mode = Plasmoid.configuration.panelDisplayMode || "all"
            if (mode === "all" && Array.isArray(provider.panelValues) && provider.panelValues.length > 0)
                return provider.panelValues.join("/")
            return provider.panelValue || (provider.metrics.length > 0 ? provider.metrics[0].value : "--")
        }

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.LeftButton
            cursorShape: Qt.PointingHandCursor
            onClicked: root.expanded = !root.expanded
        }
    }

    fullRepresentation: Item {
        id: popupRoot
        implicitWidth: 720
        implicitHeight: 580

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: Kirigami.Units.largeSpacing
            spacing: Kirigami.Units.largeSpacing

            // Vivo OriginOS-style Hero Banner
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 96
                radius: 20
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0.0; color: "#5B7BFF" }
                    GradientStop { position: 1.0; color: "#3D5AFE" }
                }

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: Kirigami.Units.largeSpacing * 1.25
                    anchors.rightMargin: Kirigami.Units.largeSpacing * 1.25
                    spacing: Kirigami.Units.largeSpacing

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 4

                        QQC2.Label {
                            text: "AI 用量"
                            color: "white"
                            font.pointSize: Kirigami.Theme.defaultFont.pointSize + 6
                            font.weight: Font.DemiBold
                        }

                        QQC2.Label {
                            text: root.quotaData.updatedAt
                                ? "更新于 " + root.formatTime(root.quotaData.updatedAt) + " · " + root.activeProviders.length + " 个来源"
                                : "正在等待首次刷新"
                            color: "white"
                            opacity: 0.85
                            font.pointSize: Kirigami.Theme.smallFont.pointSize
                        }
                    }

                    ColumnLayout {
                        visible: root.overallMinRemaining !== null
                        spacing: 0
                        Layout.alignment: Qt.AlignVCenter

                        QQC2.Label {
                            Layout.alignment: Qt.AlignRight
                            text: root.overallMinRemaining !== null
                                ? Math.round(root.overallMinRemaining) + "%"
                                : ""
                            color: "white"
                            font.pointSize: Kirigami.Theme.defaultFont.pointSize + 12
                            font.weight: Font.Bold
                        }

                        QQC2.Label {
                            Layout.alignment: Qt.AlignRight
                            text: "最低剩余"
                            color: "white"
                            opacity: 0.85
                            font.pointSize: Kirigami.Theme.smallFont.pointSize
                        }
                    }

                    RowLayout {
                        spacing: Kirigami.Units.smallSpacing
                        Layout.alignment: Qt.AlignVCenter

                        Rectangle {
                            width: 32
                            height: 32
                            radius: 16
                            color: refreshMouse.containsMouse ? Qt.rgba(1, 1, 1, 0.30) : Qt.rgba(1, 1, 1, 0.18)

                            Kirigami.Icon {
                                anchors.centerIn: parent
                                width: 18
                                height: 18
                                source: "view-refresh"
                                isMask: true
                                color: "white"
                            }

                            MouseArea {
                                id: refreshMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.refreshNow()
                            }

                            QQC2.ToolTip.visible: refreshMouse.containsMouse
                            QQC2.ToolTip.text: "立即刷新"
                        }

                        Rectangle {
                            width: 32
                            height: 32
                            radius: 16
                            color: settingsMouse.containsMouse ? Qt.rgba(1, 1, 1, 0.30) : Qt.rgba(1, 1, 1, 0.18)

                            Kirigami.Icon {
                                anchors.centerIn: parent
                                width: 18
                                height: 18
                                source: "configure"
                                isMask: true
                                color: "white"
                            }

                            MouseArea {
                                id: settingsMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.openSettings()
                            }

                            QQC2.ToolTip.visible: settingsMouse.containsMouse
                            QQC2.ToolTip.text: "打开设置"
                        }
                    }
                }
            }

            QQC2.ScrollView {
                id: cardsScroll
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                contentWidth: availableWidth

                GridLayout {
                    id: cardsGrid
                    width: cardsScroll.availableWidth
                    columns: width >= 600 ? 2 : 1
                    columnSpacing: Kirigami.Units.mediumSpacing
                    rowSpacing: Kirigami.Units.mediumSpacing

                    Repeater {
                        model: root.activeProviders

                        delegate: Rectangle {
                            id: providerCard
                            required property var modelData
                            readonly property var percentMetrics: (modelData.metrics || []).filter(function(m) {
                                return m && m.kind === "percent" && m.remaining !== null && m.remaining !== undefined
                            })
                            readonly property var otherMetrics: (modelData.metrics || []).filter(function(m) {
                                return m && !(m.kind === "percent" && m.remaining !== null && m.remaining !== undefined)
                            })

                            Layout.fillWidth: true
                            Layout.preferredWidth: cardsGrid.columns === 2
                                ? (cardsGrid.width - cardsGrid.columnSpacing) / 2
                                : cardsGrid.width
                            Layout.alignment: Qt.AlignTop
                            implicitHeight: cardContent.implicitHeight + Kirigami.Units.largeSpacing * 2
                            radius: 18
                            color: root.cardColor

                            ColumnLayout {
                                id: cardContent
                                anchors.fill: parent
                                anchors.margins: Kirigami.Units.largeSpacing
                                spacing: Kirigami.Units.mediumSpacing

                                // Card Header
                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: Kirigami.Units.mediumSpacing

                                    Rectangle {
                                        Layout.preferredWidth: 36
                                        Layout.preferredHeight: 36
                                        radius: 10
                                        color: root.vivoBlueSoft

                                        Kirigami.Icon {
                                            anchors.centerIn: parent
                                            width: 20
                                            height: 20
                                            source: root.iconUrl(providerCard.modelData.id)
                                            isMask: true
                                            color: root.vivoBlue
                                        }
                                    }

                                    ColumnLayout {
                                        Layout.fillWidth: true
                                        spacing: 1

                                        QQC2.Label {
                                            Layout.fillWidth: true
                                            text: providerCard.modelData.name
                                            font.pointSize: Kirigami.Theme.defaultFont.pointSize + 1
                                            font.weight: Font.DemiBold
                                            elide: Text.ElideRight
                                        }

                                        QQC2.Label {
                                            visible: providerCard.modelData.subtitle.length > 0
                                            Layout.fillWidth: true
                                            text: providerCard.modelData.subtitle
                                            color: root.secondaryText
                                            font.pointSize: Kirigami.Theme.smallFont.pointSize
                                            elide: Text.ElideRight
                                        }
                                    }

                                    Rectangle {
                                        visible: providerCard.modelData.badge.length > 0
                                        implicitWidth: badgeLabel.implicitWidth + 16
                                        implicitHeight: badgeLabel.implicitHeight + 6
                                        radius: height / 2
                                        color: root.vivoBlueSoft

                                        QQC2.Label {
                                            id: badgeLabel
                                            anchors.centerIn: parent
                                            text: providerCard.modelData.badge
                                            color: root.vivoBlue
                                            font.pointSize: Kirigami.Theme.smallFont.pointSize
                                            font.weight: Font.Medium
                                        }
                                    }
                                }

                                // Error Banner
                                Rectangle {
                                    visible: !providerCard.modelData.ok && providerCard.modelData.error.length > 0
                                    Layout.fillWidth: true
                                    implicitHeight: errLabel.implicitHeight + Kirigami.Units.mediumSpacing * 2
                                    radius: 12
                                    color: Qt.rgba(1, 0.54, 0, 0.12)

                                    QQC2.Label {
                                        id: errLabel
                                        anchors.fill: parent
                                        anchors.margins: Kirigami.Units.mediumSpacing
                                        text: providerCard.modelData.error
                                        wrapMode: Text.WordWrap
                                        color: root.warnColor
                                        font.pointSize: Kirigami.Theme.smallFont.pointSize
                                    }
                                }

                                // Percentage Metrics with RingGauge
                                Flow {
                                    visible: providerCard.percentMetrics.length > 0
                                    Layout.fillWidth: true
                                    spacing: Kirigami.Units.largeSpacing

                                    Repeater {
                                        model: providerCard.percentMetrics

                                        delegate: ColumnLayout {
                                            required property var modelData
                                            width: 120
                                            spacing: 3

                                            RingGauge {
                                                Layout.alignment: Qt.AlignHCenter
                                                value: (modelData.remaining || 0) / 100
                                                color: root.statusColor(modelData.remaining)
                                                centerText: modelData.value || "--"
                                            }

                                            QQC2.Label {
                                                Layout.fillWidth: true
                                                horizontalAlignment: Text.AlignHCenter
                                                text: modelData.label || ""
                                                font.weight: Font.DemiBold
                                                font.pointSize: Kirigami.Theme.smallFont.pointSize
                                                maximumLineCount: 1
                                                elide: Text.ElideRight
                                            }

                                            QQC2.Label {
                                                visible: modelData.used !== null && modelData.used !== undefined
                                                Layout.fillWidth: true
                                                horizontalAlignment: Text.AlignHCenter
                                                text: (modelData.used !== null && modelData.used !== undefined)
                                                    ? "已用 " + Math.round(modelData.used) + "%"
                                                    : ""
                                                color: root.secondaryText
                                                font.pointSize: Kirigami.Theme.smallFont.pointSize
                                            }

                                            QQC2.Label {
                                                visible: Boolean(modelData.resetAt)
                                                Layout.fillWidth: true
                                                horizontalAlignment: Text.AlignHCenter
                                                wrapMode: Text.WordWrap
                                                text: modelData.resetAt ? root.formatReset(modelData.resetAt) : ""
                                                color: root.secondaryText
                                                font.pointSize: Kirigami.Theme.smallFont.pointSize
                                            }

                                            QQC2.Label {
                                                visible: Boolean(modelData.detail && modelData.detail.length > 0)
                                                Layout.fillWidth: true
                                                horizontalAlignment: Text.AlignHCenter
                                                wrapMode: Text.WordWrap
                                                text: modelData.detail || ""
                                                color: root.secondaryText
                                                font.pointSize: Kirigami.Theme.smallFont.pointSize
                                            }
                                        }
                                    }
                                }

                                // Other Metrics (currency / count)
                                Flow {
                                    visible: providerCard.otherMetrics.length > 0
                                    Layout.fillWidth: true
                                    spacing: Kirigami.Units.smallSpacing

                                    Repeater {
                                        model: providerCard.otherMetrics

                                        delegate: Rectangle {
                                            required property var modelData
                                            implicitWidth: Math.max(140, otherCol.implicitWidth + Kirigami.Units.mediumSpacing * 2)
                                            implicitHeight: otherCol.implicitHeight + Kirigami.Units.mediumSpacing * 2
                                            radius: 14
                                            color: Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.04)

                                            ColumnLayout {
                                                id: otherCol
                                                anchors.fill: parent
                                                anchors.margins: Kirigami.Units.mediumSpacing
                                                spacing: 3

                                                QQC2.Label {
                                                    text: modelData.label || ""
                                                    color: root.secondaryText
                                                    font.pointSize: Kirigami.Theme.smallFont.pointSize
                                                }

                                                QQC2.Label {
                                                    text: modelData.value || "--"
                                                    font.pointSize: Kirigami.Theme.defaultFont.pointSize + 6
                                                    font.weight: Font.DemiBold
                                                }

                                                Rectangle {
                                                    id: progTrack
                                                    visible: modelData.progress !== null && modelData.progress !== undefined
                                                    Layout.fillWidth: true
                                                    Layout.preferredHeight: 6
                                                    radius: 3
                                                    color: Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.10)

                                                    Rectangle {
                                                        width: (modelData.progress !== null && modelData.progress !== undefined)
                                                            ? progTrack.width * Math.max(0, Math.min(1, modelData.progress))
                                                            : 0
                                                        height: parent.height
                                                        radius: 3
                                                        color: root.vivoBlue
                                                    }
                                                }

                                                QQC2.Label {
                                                    visible: Boolean(modelData.detail && modelData.detail.length > 0)
                                                    text: modelData.detail || ""
                                                    color: root.secondaryText
                                                    font.pointSize: Kirigami.Theme.smallFont.pointSize
                                                }
                                            }
                                        }
                                    }
                                }

                                // Details list with vivoBlue dot
                                ColumnLayout {
                                    visible: (providerCard.modelData.details || []).length > 0
                                    Layout.fillWidth: true
                                    spacing: 4

                                    Repeater {
                                        model: providerCard.modelData.details

                                        delegate: RowLayout {
                                            required property string modelData
                                            Layout.fillWidth: true
                                            spacing: Kirigami.Units.smallSpacing

                                            Rectangle {
                                                Layout.preferredWidth: 6
                                                Layout.preferredHeight: 6
                                                radius: 3
                                                color: root.vivoBlue
                                                Layout.alignment: Qt.AlignVCenter
                                            }

                                            QQC2.Label {
                                                Layout.fillWidth: true
                                                text: modelData
                                                wrapMode: Text.WordWrap
                                                color: root.secondaryText
                                                font.pointSize: Kirigami.Theme.smallFont.pointSize
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }

                    // Empty state
                    ColumnLayout {
                        Layout.fillWidth: true
                        Layout.columnSpan: cardsGrid.columns
                        Layout.topMargin: Kirigami.Units.largeSpacing * 3
                        visible: root.activeProviders.length === 0
                        spacing: Kirigami.Units.mediumSpacing

                        Kirigami.Icon {
                            Layout.alignment: Qt.AlignHCenter
                            Layout.preferredWidth: 48
                            Layout.preferredHeight: 48
                            source: "view-statistics"
                            opacity: 0.4
                        }

                        QQC2.Label {
                            Layout.fillWidth: true
                            text: "尚未选择数据来源。打开设置以选择要显示的服务。"
                            wrapMode: Text.WordWrap
                            horizontalAlignment: Text.AlignHCenter
                            color: root.secondaryText
                        }
                    }
                }
            }
        }
    }
}
