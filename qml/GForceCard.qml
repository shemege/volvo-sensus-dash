import QtQuick 2.0

// Pure QtQuick 2.0 G-Force card (no Canvas)
Rectangle {
    id: card
    radius: 14
    color: "#141b22"
    border.color: "#2b3744"
    border.width: 1

    property real gLat: 0.0
    property real gLon: 0.0
    property real gTotal: 0.0
    property bool hasData: false

    Row {
        x: 16; y: 14
        spacing: 8
        Rectangle {
            width: 18; height: 18; radius: 9
            color: "transparent"; border.color: "#8fa2b5"; border.width: 1.5
            anchors.verticalCenter: parent.verticalCenter
            Rectangle { anchors.centerIn: parent; width: 4; height: 4; radius: 2; color: "#66d4ff" }
        }
        Text {
            text: "G-FORCE"
            color: "#99aec2"
            font.pixelSize: 16
            font.letterSpacing: 1
        }
    }

    Item {
        id: radarBox
        anchors.horizontalCenter: parent.horizontalCenter
        y: 42
        width: 130; height: 100

        Image {
            anchors.fill: parent
            source: "gforce_radar.png"
            smooth: true
        }

        // Glow halo
        Rectangle {
            visible: card.hasData
            width: 22; height: 22; radius: 11
            color: "#66d4ff"
            opacity: 0.28
            x: 65 + Math.max(-34, Math.min(34, card.gLat * 80)) - 11
            y: 50 + Math.max(-34, Math.min(34, -card.gLon * 80)) - 11
        }

        // Active dot
        Rectangle {
            width: 10; height: 10; radius: 5
            color: card.hasData ? "#66d4ff" : "#3f5366"
            x: 65 + (card.hasData ? Math.max(-34, Math.min(34, card.gLat * 80)) : 0) - 5
            y: 50 + (card.hasData ? Math.max(-34, Math.min(34, -card.gLon * 80)) : 0) - 5
        }
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 124
        text: card.hasData ? card.gTotal.toFixed(2) + " G" : "--"
        color: "#eef4fa"
        font.pixelSize: 22
        font.bold: true
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 154
        text: card.hasData ? "LAT: " + card.gLat.toFixed(2) + " | LON: " + card.gLon.toFixed(2) : "NO SENSOR"
        color: "#7f93a6"
        font.pixelSize: 12
    }
}
