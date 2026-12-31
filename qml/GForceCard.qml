import QtQuick 2.0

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

    onGLatChanged: radar.requestPaint()
    onGLonChanged: radar.requestPaint()
    onHasDataChanged: radar.requestPaint()

    Row {
        x: 16; y: 14
        spacing: 8
        Canvas {
            width: 22; height: 22
            onPaint: {
                var ctx = getContext("2d")
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = "#8fa2b5"
                ctx.lineWidth = 1.6
                ctx.beginPath(); ctx.arc(11, 11, 7, 0, Math.PI * 2); ctx.stroke()
                ctx.beginPath(); ctx.arc(11, 11, 2.5, 0, Math.PI * 2); ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(11, 1); ctx.lineTo(11, 21)
                ctx.moveTo(1, 11); ctx.lineTo(21, 11)
                ctx.stroke()
            }
        }
        Text {
            text: "G-FORCE"
            color: "#99aec2"
            font.pixelSize: 16
            font.letterSpacing: 1
        }
    }

    Canvas {
        id: radar
        anchors.horizontalCenter: parent.horizontalCenter
        y: 44
        width: 120; height: 90
        antialiasing: true
        onPaint: {
            var ctx = getContext("2d")
            ctx.clearRect(0, 0, width, height)
            var cx = width / 2, cy = height / 2
            ctx.strokeStyle = "rgba(130, 155, 180, 0.25)"
            ctx.lineWidth = 1
            ctx.beginPath(); ctx.arc(cx, cy, 40, 0, Math.PI * 2); ctx.stroke()
            ctx.beginPath(); ctx.arc(cx, cy, 24, 0, Math.PI * 2); ctx.stroke()
            ctx.beginPath(); ctx.arc(cx, cy, 10, 0, Math.PI * 2); ctx.stroke()
            ctx.beginPath()
            ctx.moveTo(cx - 48, cy); ctx.lineTo(cx + 48, cy)
            ctx.moveTo(cx, cy - 42); ctx.lineTo(cx, cy + 42)
            ctx.stroke()

            if (card.hasData) {
                var dx = Math.max(-34, Math.min(34, card.gLat * 80))
                var dy = Math.max(-34, Math.min(34, -card.gLon * 80))
                ctx.beginPath(); ctx.arc(cx + dx, cy + dy, 10, 0, Math.PI * 2)
                ctx.fillStyle = "rgba(102, 212, 255, 0.28)"; ctx.fill()
                ctx.beginPath(); ctx.arc(cx + dx, cy + dy, 5, 0, Math.PI * 2)
                ctx.fillStyle = "#66d4ff"; ctx.fill()
            } else {
                ctx.beginPath(); ctx.arc(cx, cy, 4, 0, Math.PI * 2)
                ctx.fillStyle = "#3f5366"; ctx.fill()
            }
        }
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 120
        text: card.hasData ? card.gTotal.toFixed(2) + " G" : "--"
        color: "#eef4fa"
        font.pixelSize: 22
        font.bold: true
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 152
        text: card.hasData ? "LAT: " + card.gLat.toFixed(2) + " | LON: " + card.gLon.toFixed(2) : "NO SENSOR"
        color: "#7f93a6"
        font.pixelSize: 12
    }
}
