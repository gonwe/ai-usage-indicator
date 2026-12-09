import QtQuick
import QtQuick.Shapes
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami

Item {
    id: gauge
    property real value: 0            // 0..1
    property color color: "#415FFF"
    property color trackColor: Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.10)
    property real lineWidth: 7
    property string centerText: ""
    readonly property real clamped: Math.max(0, Math.min(1, value))
    readonly property real arcRadius: (Math.min(width, height) - lineWidth) / 2
    implicitWidth: 76
    implicitHeight: 76

    Behavior on value {
        NumberAnimation {
            duration: 450
            easing.type: Easing.OutCubic
        }
    }

    Shape {
        anchors.fill: parent
        layer.enabled: true
        layer.samples: 4

        ShapePath {
            strokeColor: gauge.trackColor
            strokeWidth: gauge.lineWidth
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            PathAngleArc {
                centerX: gauge.width / 2
                centerY: gauge.height / 2
                radiusX: gauge.arcRadius
                radiusY: gauge.arcRadius
                startAngle: -90
                sweepAngle: 360
            }
        }

        ShapePath {
            strokeColor: gauge.color
            strokeWidth: gauge.lineWidth
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            PathAngleArc {
                centerX: gauge.width / 2
                centerY: gauge.height / 2
                radiusX: gauge.arcRadius
                radiusY: gauge.arcRadius
                startAngle: -90
                sweepAngle: 360 * gauge.clamped
            }
        }
    }

    QQC2.Label {
        anchors.centerIn: parent
        text: gauge.centerText
        font.pointSize: Kirigami.Theme.defaultFont.pointSize + 1
        font.weight: Font.DemiBold
    }
}
