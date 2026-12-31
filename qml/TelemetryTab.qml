import QtQuick 2.0

Item {
    id: tab
    property var state: null

    // Upper gauges + center gear badge
    Row {
        id: gaugesRow
        anchors.horizontalCenter: parent.horizontalCenter
        y: 16
        spacing: 14

        Gauge {
            id: speedGauge
            width: 266; height: 266
            maxValue: 260
            stepMajor: 20
            hasValue: tab.state && tab.state.hasSpeed
            value: tab.state ? tab.state.speedVal : 0
            displayText: tab.state ? String(Math.round(tab.state.speedVal)) : "--"
            unitText: tab.state ? tab.state.speedUnit : "km/h"
        }

        Item {
            width: 108; height: 266
            Rectangle {
                anchors.centerIn: parent
                width: 98; height: 92
                radius: 12
                color: "#151d25"
                border.color: "#334354"
                border.width: 1.5
                Column {
                    anchors.centerIn: parent
                    spacing: 4
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: tab.state && tab.state.gearText !== "" ? tab.state.gearText : "--"
                        color: "#eef4fa"
                        font.pixelSize: 30
                        font.bold: true
                    }
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: tab.state && tab.state.driveMode !== "" ? tab.state.driveMode : "DRIVE"
                        color: "#7d92a7"
                        font.pixelSize: 13
                    }
                }
            }
        }

        Gauge {
            id: rpmGauge
            width: 266; height: 266
            maxValue: 6
            stepMajor: 1
            redlineStart: 5
            hasValue: tab.state && tab.state.hasRpm
            value: tab.state ? tab.state.rpmVal : 0
            displayText: tab.state ? tab.state.rpmVal.toFixed(1) : "--"
            unitText: "RPM x1000"
        }
    }

    // Center hero Volvo SUV + tire callouts
    Item {
        id: carArea
        anchors.horizontalCenter: parent.horizontalCenter
        y: 288
        width: 720; height: 326

        Rectangle {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: -6
            width: 318; height: 238
            radius: 26
            color: "transparent"
            border.color: "#2b3845"
            border.width: 2
        }

        Image {
            id: carImg
            anchors.horizontalCenter: parent.horizontalCenter
            y: 4
            width: 244; height: 289
            source: "volvo_car.png"
            smooth: true
            fillMode: Image.PreserveAspectFit
        }

        // Leader lines (Canvas)
        Canvas {
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d")
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = "#6c7f92"
                ctx.lineWidth = 1.6

                // FL
                ctx.beginPath(); ctx.moveTo(92, 96); ctx.lineTo(205, 96); ctx.lineTo(234, 118); ctx.stroke()
                // FR
                ctx.beginPath(); ctx.moveTo(628, 96); ctx.lineTo(515, 96); ctx.lineTo(486, 118); ctx.stroke()
                // RL
                ctx.beginPath(); ctx.moveTo(82, 224); ctx.lineTo(185, 224); ctx.lineTo(222, 198); ctx.stroke()
                // RR
                ctx.beginPath(); ctx.moveTo(638, 224); ctx.lineTo(535, 224); ctx.lineTo(498, 198); ctx.stroke()
            }
        }

        // Tire callouts
        Text {
            x: 92; y: 64
            text: tab.state ? tab.state.tyreText(0) : "--"
            color: (tab.state && tab.state.tyreWarn(0)) ? "#ff8c5a" : "#eef4fa"
            font.pixelSize: 22; font.bold: true
        }
        Text {
            x: 526; y: 64
            text: tab.state ? tab.state.tyreText(1) : "--"
            color: (tab.state && tab.state.tyreWarn(1)) ? "#ff8c5a" : "#eef4fa"
            font.pixelSize: 22; font.bold: true
        }
        Text {
            x: 82; y: 192
            text: tab.state ? tab.state.tyreText(2) : "--"
            color: (tab.state && tab.state.tyreWarn(2)) ? "#ff8c5a" : "#eef4fa"
            font.pixelSize: 22; font.bold: true
        }
        Text {
            x: 540; y: 192
            text: tab.state ? tab.state.tyreText(3) : "--"
            color: (tab.state && tab.state.tyreWarn(3)) ? "#ff8c5a" : "#eef4fa"
            font.pixelSize: 22; font.bold: true
        }

        // Vehicle status lines below car
        Column {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 284
            spacing: 2
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: tab.state ? tab.state.statusLine1 : "WAITING FOR CAR"
                color: (tab.state && tab.state.hasAlert) ? "#ff9e66" : "#b8c8d8"
                font.pixelSize: 15
                font.letterSpacing: 1
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: tab.state ? tab.state.statusLine2 : "CONNECTING TO SENSUS"
                color: (tab.state && tab.state.hasAlert) ? "#ffba8a" : "#7e93a7"
                font.pixelSize: 13
                font.letterSpacing: 1
            }
        }
    }

    // Bottom 3 info cards: ENGINE | FUEL | G-FORCE
    Row {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 622
        spacing: 16

        // ENGINE card
        Rectangle {
            width: 228; height: 184
            radius: 14
            color: "#141b22"
            border.color: "#2b3744"
            border.width: 1

            Row {
                x: 18; y: 14
                spacing: 8
                Text { text: "T"; color: "#66d4ff"; font.pixelSize: 16; font.bold: true }
                Text { text: "ENGINE"; color: "#99aec2"; font.pixelSize: 16; font.letterSpacing: 1 }
            }
            Text {
                x: 18; y: 66
                text: (tab.state && tab.state.hasCoolant) ? Math.round(tab.state.coolantC) + " °C" : "--"
                color: "#eef4fa"
                font.pixelSize: 34; font.bold: true
            }
            Text {
                x: 18; y: 112
                text: "COOLANT"
                color: "#8ea2b6"
                font.pixelSize: 14
            }
            Text {
                x: 18; y: 144
                text: (tab.state && tab.state.hasCoolant) ? (tab.state.coolantC > 105 ? "HIGH TEMP" : "OPTIMAL") : "NOT IN SENSUS"
                color: (tab.state && tab.state.coolantC > 105) ? "#ff7a7a" : "#7d93a8"
                font.pixelSize: 13
            }
        }

        // FUEL card
        Rectangle {
            width: 228; height: 184
            radius: 14
            color: "#141b22"
            border.color: "#2b3744"
            border.width: 1

            Row {
                x: 18; y: 14
                spacing: 8
                Text { text: "F"; color: "#66d4ff"; font.pixelSize: 16; font.bold: true }
                Text { text: "FUEL"; color: "#99aec2"; font.pixelSize: 16; font.letterSpacing: 1 }
            }
            Text {
                x: 18; y: 66
                text: (tab.state && tab.state.rangeVal > 0) ? tab.state.rangeVal + " " + tab.state.distUnit : "--"
                color: "#eef4fa"
                font.pixelSize: 34; font.bold: true
            }
            Text {
                x: 18; y: 112
                text: "RANGE"
                color: "#8ea2b6"
                font.pixelSize: 14
            }
            Rectangle {
                x: 18; y: 148
                width: 142; height: 8; radius: 4
                color: "#26323e"
                Rectangle {
                    width: parent.width * (tab.state ? Math.max(0, Math.min(1, tab.state.fuelPct / 100.0)) : 0)
                    height: parent.height; radius: 4
                    color: (tab.state && tab.state.lowFuel) ? "#ff8c5a" : "#b9d7e8"
                }
            }
            Text {
                x: 168; y: 143
                text: (tab.state && tab.state.hasFuelPct) ? Math.round(tab.state.fuelPct) + "%" : "--"
                color: "#8ea2b6"
                font.pixelSize: 14
            }
        }

        // G-FORCE card
        GForceCard {
            width: 228; height: 184
            hasData: tab.state ? tab.state.hasGForce : false
            gTotal: tab.state ? tab.state.gTotal : 0
            gLat: tab.state ? tab.state.gLat : 0
            gLon: tab.state ? tab.state.gLon : 0
        }
    }
}
