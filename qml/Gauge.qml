import QtQuick 2.0

// Pure QtQuick 2.0 circular gauge (no Canvas — compatible with Volvo Sensus Qt 5.1)
Item {
    id: g
    width: 266
    height: 266

    property string dialImage: "gauge_speed.png"
    property real value: 0
    property real maxValue: 260
    property string displayText: "--"
    property string unitText: "km/h"
    property color textColor: "#eef4fa"
    property color subColor: "#8fa2b5"
    property bool hasValue: false

    property real frac: maxValue > 0 ? Math.max(0, Math.min(1, value / maxValue)) : 0

    // Pre-rendered crisp dial with ticks, numbers & redline
    Image {
        anchors.fill: parent
        source: g.dialImage
        smooth: true
    }

    // Active cyan arc made of 48 lightweight rotated segments (no Canvas)
    Item {
        anchors.fill: parent
        visible: g.hasValue && g.frac > 0.005
        Repeater {
            model: 48
            Item {
                property real segFrac: (index + 0.5) / 48.0
                visible: segFrac <= g.frac
                anchors.fill: parent
                rotation: -135 + 270 * segFrac
                Rectangle {
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 12
                    width: 8
                    height: 11
                    radius: 3
                    color: "#66d4ff"
                    opacity: 0.9
                }
            }
        }
    }

    // Glowing needle image rotated around center
    Image {
        anchors.fill: parent
        source: "needle.png"
        smooth: true
        visible: g.hasValue
        rotation: -135 + 270 * g.frac
    }

    // Center digital readout
    Column {
        anchors.centerIn: parent
        spacing: 2
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: g.hasValue ? g.displayText : "--"
            color: g.textColor
            font.pixelSize: 48
            font.bold: true
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: g.unitText
            color: g.subColor
            font.pixelSize: 16
        }
    }
}
