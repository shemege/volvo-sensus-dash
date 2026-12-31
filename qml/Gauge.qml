import QtQuick 2.0

Item {
    id: g
    width: 260
    height: 260

    property real value: 0
    property real maxValue: 260
    property real stepMajor: 20
    property real redlineStart: -1
    property string displayText: "--"
    property string unitText: "km/h"
    property color accentColor: "#66d4ff"
    property color trackColor: "#283542"
    property color textColor: "#eef4fa"
    property color subColor: "#8fa2b5"
    property bool hasValue: false
    property int decimals: 0

    onValueChanged: canvas.requestPaint()
    onHasValueChanged: canvas.requestPaint()
    onAccentColorChanged: canvas.requestPaint()

    Canvas {
        id: canvas
        anchors.fill: parent
        antialiasing: true
        onPaint: {
            var ctx = getContext("2d")
            var w = width, h = height
            ctx.clearRect(0, 0, w, h)

            var cx = w / 2, cy = h / 2
            var outerR = Math.min(w, h) * 0.46
            var ringR = outerR - 8
            var startDeg = 135
            var sweepDeg = 270
            var deg2rad = Math.PI / 180
            var startRad = startDeg * deg2rad
            var endRad = (startDeg + sweepDeg) * deg2rad

            // Subtle dark outer circle fill
            ctx.beginPath()
            ctx.arc(cx, cy, outerR, 0, Math.PI * 2)
            ctx.fillStyle = "rgba(18, 25, 33, 0.72)"
            ctx.fill()

            // Outer bezel arc
            ctx.beginPath()
            ctx.arc(cx, cy, outerR - 1, startRad, endRad)
            ctx.strokeStyle = "rgba(140, 165, 190, 0.35)"
            ctx.lineWidth = 1.5
            ctx.stroke()

            // Background track arc
            ctx.beginPath()
            ctx.arc(cx, cy, ringR, startRad, endRad)
            ctx.strokeStyle = g.trackColor
            ctx.lineWidth = 14
            ctx.stroke()

            // Redline arc if configured
            if (g.redlineStart > 0 && g.redlineStart < g.maxValue) {
                var rlStart = (startDeg + sweepDeg * (g.redlineStart / g.maxValue)) * deg2rad
                ctx.beginPath()
                ctx.arc(cx, cy, ringR, rlStart, endRad)
                ctx.strokeStyle = "rgba(218, 68, 68, 0.55)"
                ctx.lineWidth = 14
                ctx.stroke()
            }

            // Inner ring border
            ctx.beginPath()
            ctx.arc(cx, cy, outerR * 0.58, 0, Math.PI * 2)
            ctx.strokeStyle = "rgba(120, 145, 170, 0.22)"
            ctx.lineWidth = 1.5
            ctx.stroke()

            // Active progress wedge + glowing cyan arc
            var clamped = Math.max(0, Math.min(g.maxValue, g.value))
            var frac = g.maxValue > 0 ? (clamped / g.maxValue) : 0
            if (g.hasValue && frac > 0.002) {
                var valRad = (startDeg + sweepDeg * frac) * deg2rad

                // Soft inner fan
                ctx.beginPath()
                ctx.moveTo(cx, cy)
                ctx.arc(cx, cy, ringR - 8, startRad, valRad)
                ctx.closePath()
                ctx.fillStyle = "rgba(102, 212, 255, 0.14)"
                ctx.fill()

                // Outer glow
                ctx.beginPath()
                ctx.arc(cx, cy, ringR, startRad, valRad)
                ctx.strokeStyle = "rgba(102, 212, 255, 0.28)"
                ctx.lineWidth = 22
                ctx.stroke()

                // Crisp cyan arc
                ctx.beginPath()
                ctx.arc(cx, cy, ringR, startRad, valRad)
                ctx.strokeStyle = g.accentColor
                ctx.lineWidth = 10
                ctx.stroke()

                // Glowing needle
                var nx = cx + Math.cos(valRad) * (ringR + 6)
                var ny = cy + Math.sin(valRad) * (ringR + 6)
                var ix = cx + Math.cos(valRad) * (outerR * 0.56)
                var iy = cy + Math.sin(valRad) * (outerR * 0.56)
                ctx.beginPath()
                ctx.moveTo(ix, iy)
                ctx.lineTo(nx, ny)
                ctx.strokeStyle = "#dff6ff"
                ctx.lineWidth = 3.5
                ctx.stroke()
            }

            // Tick marks and numeric labels
            ctx.font = "13px sans-serif"
            ctx.textAlign = "center"
            ctx.textBaseline = "middle"
            var steps = Math.round(g.maxValue / g.stepMajor)
            for (var i = 0; i <= steps; i++) {
                var tv = i * g.stepMajor
                var ta = (startDeg + sweepDeg * (tv / g.maxValue)) * deg2rad
                var r1 = outerR - 18
                var r2 = outerR - 6
                var isRed = (g.redlineStart > 0 && tv >= g.redlineStart)
                ctx.beginPath()
                ctx.moveTo(cx + Math.cos(ta) * r1, cy + Math.sin(ta) * r1)
                ctx.lineTo(cx + Math.cos(ta) * r2, cy + Math.sin(ta) * r2)
                ctx.strokeStyle = isRed ? "#e35b5b" : "#9db1c4"
                ctx.lineWidth = 2
                ctx.stroke()

                var lr = outerR - 33
                var lx = cx + Math.cos(ta) * lr
                var ly = cy + Math.sin(ta) * lr
                ctx.fillStyle = isRed ? "#e87878" : "#c6d3e0"
                ctx.fillText(String(Math.round(tv)), lx, ly)
            }
        }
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
