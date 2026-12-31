import QtQuick 2.0

Item {
    id: diag
    property var state: null
    signal learnAsked()

    Column {
        x: 24; y: 20
        width: parent.width - 48
        spacing: 14

        Text {
            text: "SENSUS DIAGNOSTICS"
            color: "#eef4fa"
            font.pixelSize: 24; font.bold: true
            font.letterSpacing: 1
        }
        Text {
            text: "Live read-only values from QtVictoriaIF.dll (QVICIFCarSignal & QVICIFLocation)"
            color: "#8196ab"
            font.pixelSize: 15
        }

        // Raw status card
        Rectangle {
            width: parent.width; height: 96
            radius: 12; color: "#141b22"; border.color: "#2b3744"; border.width: 1
            Column {
                x: 16; y: 14; width: parent.width - 32; spacing: 8
                Text { text: "RAW BUS SNAPSHOT"; color: "#66d4ff"; font.pixelSize: 14; font.letterSpacing: 1 }
                Text {
                    width: parent.width
                    wrapMode: Text.WordWrap
                    text: diag.state ? diag.state.diagText : "No data yet"
                    color: "#dbe6f2"
                    font.pixelSize: 15
                }
            }
        }

        // Signal availability table
        Rectangle {
            width: parent.width; height: 296
            radius: 12; color: "#141b22"; border.color: "#2b3744"; border.width: 1
            Column {
                x: 16; y: 14; width: parent.width - 32; spacing: 10
                Text { text: "SIGNAL SOURCE STATUS"; color: "#66d4ff"; font.pixelSize: 14; font.letterSpacing: 1 }

                Row {
                    width: parent.width
                    Text { width: 250; text: "Doors & tailgate (part[0..4])"; color: "#b6c7d8"; font.pixelSize: 16 }
                    Text { text: diag.state ? diag.state.doorsSummary : "--"; color: "#eef4fa"; font.pixelSize: 16 }
                }
                Row {
                    width: parent.width
                    Text { width: 250; text: "Windows & roof (part[5..9])"; color: "#b6c7d8"; font.pixelSize: 16 }
                    Text { text: diag.state ? diag.state.windowsSummary : "--"; color: "#eef4fa"; font.pixelSize: 16 }
                }
                Row {
                    width: parent.width
                    Text { width: 250; text: "Tyre status (tyre[0..3])"; color: "#b6c7d8"; font.pixelSize: 16 }
                    Text { text: diag.state ? diag.state.tyresSummary : "--"; color: "#eef4fa"; font.pixelSize: 16 }
                }
                Row {
                    width: parent.width
                    Text { width: 250; text: "Fuel / trip computer"; color: "#b6c7d8"; font.pixelSize: 16 }
                    Text { text: (diag.state && diag.state.carAny) ? "LIVE (QVICIFCarSignal)" : "WAITING"; color: (diag.state && diag.state.carAny) ? "#6fe0a4" : "#d9a95c"; font.pixelSize: 16 }
                }
                Row {
                    width: parent.width
                    Text { width: 250; text: "GPS / satellites"; color: "#b6c7d8"; font.pixelSize: 16 }
                    Text { text: (diag.state && diag.state.gpsOk) ? ("FIX (" + diag.state.gpsSats + " sats)") : "NO FIX / OFF"; color: (diag.state && diag.state.gpsOk) ? "#6fe0a4" : "#8ea2b6"; font.pixelSize: 16 }
                }
                Row {
                    width: parent.width
                    Text { width: 250; text: "Night / lighting state"; color: "#b6c7d8"; font.pixelSize: 16 }
                    Text { text: diag.state ? (diag.state.night ? "NIGHT" : "DAY") + " (light=" + diag.state.lightVal + ")" : "--"; color: "#eef4fa"; font.pixelSize: 16 }
                }
                Row {
                    width: parent.width
                    Text { width: 250; text: "RPM / Coolant / Exact bar / G"; color: "#b6c7d8"; font.pixelSize: 16 }
                    Text { text: "Not exposed by QtVictoriaIF"; color: "#7f93a6"; font.pixelSize: 15 }
                }
            }
        }

        // Calibration button
        Rectangle {
            width: parent.width; height: 84
            radius: 12; color: "#141b22"; border.color: "#2b3744"; border.width: 1
            Row {
                anchors.fill: parent
                anchors.margins: 16
                spacing: 16
                Column {
                    width: 440; anchors.verticalCenter: parent.verticalCenter
                    Text { text: "Baseline calibration"; color: "#eef4fa"; font.pixelSize: 18; font.bold: true }
                    Text { text: "Close all doors, windows & roof, then tap Save."; color: "#8ea2b6"; font.pixelSize: 14 }
                }
                Rectangle {
                    width: 210; height: 52; radius: 10
                    anchors.verticalCenter: parent.verticalCenter
                    color: learnMa.pressed ? "#3aa8d6" : "#1c4d66"
                    border.color: "#66d4ff"; border.width: 1.5
                    Text {
                        anchors.centerIn: parent
                        text: (diag.state && diag.state.carKnown) ? "RE-CALIBRATE" : "SET AS ALL SHUT"
                        color: "#eef8ff"; font.pixelSize: 15; font.bold: true
                    }
                    MouseArea {
                        id: learnMa
                        anchors.fill: parent
                        onClicked: diag.learnAsked()
                    }
                }
            }
        }
    }
}
