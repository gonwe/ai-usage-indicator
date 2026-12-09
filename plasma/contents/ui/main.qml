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
            panelValues: (result && result.panelValues && result.panelValues.length > 0) ? result.panelValues : [],
            metrics: (result && result.metrics && result.metrics.length > 0) ? result.metrics : [],
            details: (result && result.details && result.details.length > 0) ? result.details : [],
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

    function formatResetDate(timestamp) {
        if (!timestamp)
            return ""
        const date = new Date(timestamp)
        const diffMs = timestamp - root.nowMs
        return (diffMs >= 0 && diffMs < 86400000)
            ? Qt.formatTime(date, "HH:mm")
            : Qt.formatDateTime(date, "MM-dd HH:mm")
    }

    function formatResetCountdown(timestamp) {
        if (!timestamp)
            return ""
        const diffMs = timestamp - root.nowMs
        if (diffMs <= 0)
            return ""
        const totalMins = Math.floor(diffMs / 60000)
        const days = Math.floor(totalMins / 1440)
        const hours = Math.floor((totalMins % 1440) / 60)
        const mins = totalMins % 60
        if (days > 0)
            return days + "天" + hours + "小时后"
        if (hours > 0)
            return hours + "小时" + mins + "分后"
        return Math.max(1, mins) + "分后"
    }

    function formatReset(timestamp) {
        const d = formatResetDate(timestamp)
        if (!d)
            return ""
        const c = formatResetCountdown(timestamp)
        return c ? (d + "（" + c + "）") : d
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

    function panelItemColor(remaining) {
        if (remaining !== undefined && remaining !== null && remaining < 20)
            return Kirigami.Theme.negativeTextColor
        return Kirigami.Theme.textColor
    }

    function metricValueColor(metricItem) {
        if (metricItem && metricItem.remaining !== undefined && metricItem.remaining !== null)
            return root.statusColor(metricItem.remaining)
        return Kirigami.Theme.textColor
    }

    function providerMinRemaining(provider) {
        if (!provider || !provider.ok || !provider.metrics || provider.metrics.length === 0)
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

    function lowestMetricIn(list) {
        let best = null
        for (let i = 0; i < list.length; i++) {
            const m = list[i]
            if (m && m.remaining !== undefined && m.remaining !== null) {
                if (!best || m.remaining < best.remaining)
                    best = m
            }
        }
        return best
    }

    function panelItemsForProvider(provider) {
        if (!provider || !provider.ok || !provider.metrics || provider.metrics.length === 0)
            return [{ tag: "", value: "--", remaining: null }]

        let mode = Plasmoid.configuration.panelDisplayMode || "dual"
        if (mode === "all")
            mode = "dual"
        const agyGroup = Plasmoid.configuration.antigravityPanelGroup || "gemini"
        const metrics = provider.metrics

        if (provider.id === "antigravity") {
            if (agyGroup === "both") {
                const gList = metrics.filter(function(m) { return m.group === "gemini" })
                const cList = metrics.filter(function(m) { return m.group === "claude" })
                const out = []
                const gLow = lowestMetricIn(gList)
                const cLow = lowestMetricIn(cList)
                if (gLow)
                    out.push({ tag: "G", value: gLow.value, remaining: gLow.remaining })
                if (cLow)
                    out.push({ tag: "C", value: cLow.value, remaining: cLow.remaining })
                if (out.length > 0)
                    return out
            } else {
                const filtered = metrics.filter(function(m) { return m.group === agyGroup })
                const pool = filtered.length > 0 ? filtered : metrics
                if (mode === "5h") {
                    const m5 = pool.find(function(m) { return m.window === "5h" })
                    if (m5) return [{ tag: "5h", value: m5.value, remaining: m5.remaining }]
                } else if (mode === "7d") {
                    const m7 = pool.find(function(m) { return m.window === "7d" })
                    if (m7) return [{ tag: "7d", value: m7.value, remaining: m7.remaining }]
                } else if (mode === "primary") {
                    const low = lowestMetricIn(pool) || pool[0]
                    return [{ tag: "", value: low.value, remaining: low.remaining }]
                } else {
                    const items = []
                    const m5 = pool.find(function(m) { return m.window === "5h" })
                    const m7 = pool.find(function(m) { return m.window === "7d" })
                    if (m5) items.push({ tag: "5h", value: m5.value, remaining: m5.remaining })
                    if (m7) items.push({ tag: "7d", value: m7.value, remaining: m7.remaining })
                    if (items.length > 0) return items
                }
            }
        }

        const percentMetrics = metrics.filter(function(m) {
            return m && m.kind === "percent" && m.remaining !== undefined && m.remaining !== null
        })

        if (percentMetrics.length > 1) {
            const w5 = percentMetrics.find(function(m) { return m.window === "5h" })
            const w7 = percentMetrics.find(function(m) { return m.window === "7d" })
            if (mode === "5h" && w5)
                return [{ tag: "5h", value: w5.value, remaining: w5.remaining }]
            if (mode === "7d" && w7)
                return [{ tag: "7d", value: w7.value, remaining: w7.remaining }]
            if (mode === "dual" && (w5 || w7)) {
                const dualItems = []
                if (w5) dualItems.push({ tag: "5h", value: w5.value, remaining: w5.remaining })
                if (w7) dualItems.push({ tag: "7d", value: w7.value, remaining: w7.remaining })
                if (dualItems.length > 0)
                    return dualItems
            }
        }

        const fallback = metrics[0]
        const fallbackVal = provider.panelValue || (fallback ? fallback.value : "--")
        return [{ tag: "", value: fallbackVal, remaining: fallback ? fallback.remaining : null }]
    }

    function formatTooltipText() {
        if (activeProviders.length === 0)
            return "请在设置中选择数据来源"
        return activeProviders.map(function(provider) {
            if (!provider.ok)
                return provider.name + ": " + (provider.error || "--")
            if (!provider.metrics || provider.metrics.length === 0)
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
            if (parsed && parsed.providers && parsed.providers.length >= 0) {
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
            spacing: Kirigami.Units.mediumSpacing

            Repeater {
                model: root.activeProviders

                delegate: RowLayout {
                    required property var modelData
                    readonly property var items: root.panelItemsForProvider(modelData)
                    readonly property string layoutStyle: Plasmoid.configuration.panelLayoutStyle || "stacked"
                    readonly property var minRem: root.providerMinRemaining(modelData)
                    spacing: Kirigami.Units.smallSpacing

                    Kirigami.Icon {
                        visible: Plasmoid.configuration.showPanelIcons !== false
                        Layout.preferredWidth: Kirigami.Units.iconSizes.small
                        Layout.preferredHeight: Kirigami.Units.iconSizes.small
                        Layout.alignment: Qt.AlignVCenter
                        source: root.iconUrl(modelData.id)
                        isMask: true
                        color: Kirigami.Theme.textColor
                    }

                    // Style 1: Stacked (two compact rows for 5h / 7d)
                    ColumnLayout {
                        visible: layoutStyle === "stacked" && items.length > 1
                        Layout.alignment: Qt.AlignVCenter
                        spacing: -2

                        Repeater {
                            model: items

                            delegate: RowLayout {
                                required property var modelData
                                spacing: 3

                                QQC2.Label {
                                    visible: modelData.tag.length > 0
                                    text: modelData.tag
                                    font.pointSize: 7
                                    color: root.secondaryText
                                }

                                QQC2.Label {
                                    text: modelData.value
                                    font.pointSize: 8
                                    font.weight: Font.DemiBold
                                    color: root.panelItemColor(modelData.remaining)
                                }
                            }
                        }
                    }

                    // Style 2: Inline (5h 100% · 7d 46%) or single-item fallback
                    RowLayout {
                        visible: (layoutStyle === "inline" && items.length > 1) || items.length === 1
                        Layout.alignment: Qt.AlignVCenter
                        spacing: 4

                        Repeater {
                            model: items

                            delegate: RowLayout {
                                required property var modelData
                                required property int index
                                spacing: 2

                                QQC2.Label {
                                    visible: index > 0
                                    text: "·"
                                    font.pointSize: 9
                                    color: root.secondaryText
                                }

                                QQC2.Label {
                                    visible: modelData.tag.length > 0
                                    text: modelData.tag
                                    font.pointSize: 8
                                    color: root.secondaryText
                                }

                                QQC2.Label {
                                    text: modelData.value
                                    font.pointSize: 9
                                    font.weight: Font.Medium
                                    color: root.panelItemColor(modelData.remaining)
                                }
                            }
                        }
                    }

                    // Style 3: Compact slash (100%/46%)
                    QQC2.Label {
                        visible: layoutStyle === "compact" && items.length > 1
                        Layout.alignment: Qt.AlignVCenter
                        text: items.map(function(i) { return i.value }).join("/")
                        font.pointSize: 9
                        font.weight: Font.Medium
                        color: root.panelItemColor(minRem)
                    }
                }
            }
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
        implicitWidth: 680
        implicitHeight: 560
        Layout.minimumWidth: 560
        Layout.preferredWidth: 680
        Layout.minimumHeight: 440
        Layout.preferredHeight: 560

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: Kirigami.Units.largeSpacing
            spacing: Kirigami.Units.largeSpacing

            // Vivo OriginOS-style Hero Banner
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 84
                radius: 18
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0.0; color: "#4E6EF2" }
                    GradientStop { position: 1.0; color: "#3451E8" }
                }

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: Kirigami.Units.largeSpacing * 1.25
                    anchors.rightMargin: Kirigami.Units.largeSpacing * 1.25
                    spacing: Kirigami.Units.mediumSpacing

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 3

                        QQC2.Label {
                            text: "AI 用量"
                            color: "white"
                            font.pointSize: Kirigami.Theme.defaultFont.pointSize + 5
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

                    // Frosted summary pill
                    Rectangle {
                        visible: root.overallMinRemaining !== null
                        implicitWidth: summaryRow.implicitWidth + 20
                        implicitHeight: 48
                        radius: 14
                        color: Qt.rgba(1, 1, 1, 0.16)

                        RowLayout {
                            id: summaryRow
                            anchors.centerIn: parent
                            spacing: 8

                            QQC2.Label {
                                text: root.overallMinRemaining !== null
                                    ? Math.round(root.overallMinRemaining) + "%"
                                    : ""
                                color: "white"
                                font.pointSize: Kirigami.Theme.defaultFont.pointSize + 8
                                font.weight: Font.Bold
                            }

                            QQC2.Label {
                                text: "最低\n剩余"
                                color: "white"
                                opacity: 0.88
                                font.pointSize: Kirigami.Theme.smallFont.pointSize
                            }
                        }
                    }

                    RowLayout {
                        spacing: Kirigami.Units.smallSpacing
                        Layout.alignment: Qt.AlignVCenter

                        Rectangle {
                            width: 34
                            height: 34
                            radius: 17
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
                            width: 34
                            height: 34
                            radius: 17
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
                    readonly property string colsPref: Plasmoid.configuration.popupColumns || "auto"
                    columns: colsPref === "1" ? 1 : (colsPref === "2" ? 2 : (width >= 560 ? 2 : 1))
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

                                // Percentage Metrics in 2-column sub-card GridLayout
                                GridLayout {
                                    visible: providerCard.percentMetrics.length > 0
                                    Layout.fillWidth: true
                                    columns: 2
                                    columnSpacing: 8
                                    rowSpacing: 8

                                    Repeater {
                                        model: providerCard.percentMetrics

                                        delegate: Rectangle {
                                            required property var modelData
                                            Layout.fillWidth: true
                                            implicitHeight: ringSubCol.implicitHeight + Kirigami.Units.mediumSpacing * 2
                                            radius: 14
                                            color: Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.035)

                                            ColumnLayout {
                                                id: ringSubCol
                                                anchors.fill: parent
                                                anchors.margins: Kirigami.Units.mediumSpacing
                                                spacing: 3

                                                RingGauge {
                                                    Layout.alignment: Qt.AlignHCenter
                                                    implicitWidth: 64
                                                    implicitHeight: 64
                                                    lineWidth: 6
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
                                                    text: modelData.resetAt ? root.formatResetDate(modelData.resetAt) : ""
                                                    color: root.secondaryText
                                                    font.pointSize: Kirigami.Theme.smallFont.pointSize
                                                }

                                                QQC2.Label {
                                                    visible: Boolean(modelData.resetAt && root.formatResetCountdown(modelData.resetAt).length > 0)
                                                    Layout.fillWidth: true
                                                    horizontalAlignment: Text.AlignHCenter
                                                    text: modelData.resetAt ? root.formatResetCountdown(modelData.resetAt) : ""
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
                                }

                                // Other Metrics: Primary full-width card + Secondary 2-col grid
                                ColumnLayout {
                                    visible: providerCard.otherMetrics.length > 0
                                    Layout.fillWidth: true
                                    spacing: 8

                                    // Primary balance/credit card
                                    Rectangle {
                                        readonly property var primaryItem: providerCard.otherMetrics.length > 0 ? providerCard.otherMetrics[0] : null
                                        visible: primaryItem !== null
                                        Layout.fillWidth: true
                                        implicitHeight: primaryCol.implicitHeight + Kirigami.Units.mediumSpacing * 2
                                        radius: 14
                                        color: Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.04)

                                        ColumnLayout {
                                            id: primaryCol
                                            anchors.fill: parent
                                            anchors.margins: Kirigami.Units.mediumSpacing
                                            spacing: 4

                                            QQC2.Label {
                                                text: primaryCol.parent.primaryItem ? (primaryCol.parent.primaryItem.label || "") : ""
                                                color: root.secondaryText
                                                font.pointSize: Kirigami.Theme.smallFont.pointSize
                                            }

                                            QQC2.Label {
                                                text: primaryCol.parent.primaryItem ? (primaryCol.parent.primaryItem.value || "--") : "--"
                                                font.pointSize: Kirigami.Theme.defaultFont.pointSize + 7
                                                font.weight: Font.Bold
                                            }

                                            Rectangle {
                                                id: primaryProgTrack
                                                readonly property var progVal: primaryCol.parent.primaryItem ? primaryCol.parent.primaryItem.progress : null
                                                visible: progVal !== null && progVal !== undefined
                                                Layout.fillWidth: true
                                                Layout.preferredHeight: 6
                                                radius: 3
                                                color: Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.10)

                                                Rectangle {
                                                    width: (primaryProgTrack.progVal !== null && primaryProgTrack.progVal !== undefined)
                                                        ? primaryProgTrack.width * Math.max(0, Math.min(1, primaryProgTrack.progVal))
                                                        : 0
                                                    height: parent.height
                                                    radius: 3
                                                    color: root.vivoBlue
                                                }
                                            }

                                            QQC2.Label {
                                                visible: Boolean(primaryCol.parent.primaryItem && primaryCol.parent.primaryItem.detail && primaryCol.parent.primaryItem.detail.length > 0)
                                                text: primaryCol.parent.primaryItem ? (primaryCol.parent.primaryItem.detail || "") : ""
                                                color: root.secondaryText
                                                font.pointSize: Kirigami.Theme.smallFont.pointSize
                                                wrapMode: Text.WordWrap
                                                Layout.fillWidth: true
                                            }
                                        }
                                    }

                                    // Secondary balance cards in 2 columns
                                    GridLayout {
                                        visible: providerCard.otherMetrics.length > 1
                                        Layout.fillWidth: true
                                        columns: 2
                                        columnSpacing: 8
                                        rowSpacing: 8

                                        Repeater {
                                            model: providerCard.otherMetrics.slice(1)

                                            delegate: Rectangle {
                                                required property var modelData
                                                Layout.fillWidth: true
                                                implicitHeight: secCol.implicitHeight + Kirigami.Units.mediumSpacing * 2
                                                radius: 12
                                                color: Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.035)

                                                ColumnLayout {
                                                    id: secCol
                                                    anchors.fill: parent
                                                    anchors.margins: Kirigami.Units.mediumSpacing
                                                    spacing: 2

                                                    QQC2.Label {
                                                        Layout.fillWidth: true
                                                        text: modelData.label || ""
                                                        color: root.secondaryText
                                                        font.pointSize: Kirigami.Theme.smallFont.pointSize
                                                        elide: Text.ElideRight
                                                    }

                                                    QQC2.Label {
                                                        Layout.fillWidth: true
                                                        text: modelData.value || "--"
                                                        font.pointSize: Kirigami.Theme.defaultFont.pointSize + 2
                                                        font.weight: Font.DemiBold
                                                        elide: Text.ElideRight
                                                    }

                                                    QQC2.Label {
                                                        visible: Boolean(modelData.detail && modelData.detail.length > 0)
                                                        Layout.fillWidth: true
                                                        text: modelData.detail || ""
                                                        color: root.secondaryText
                                                        font.pointSize: Kirigami.Theme.smallFont.pointSize
                                                        elide: Text.ElideRight
                                                    }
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
