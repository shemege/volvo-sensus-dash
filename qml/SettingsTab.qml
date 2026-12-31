import QtQuick 2.0

Item {
    id: st
    property var state: null
    signal toggleDemoAsked()
    signal fullScreenAsked()
    signal learnAsked()

    Column {
        x: 24; y: 20
        width: parent.width - 48
        spacing: 16

        Text {
            text: "SETTINGS"
            color: "#eef4fa"
            font.pixelSize: 24; font.bold: true
            font.letterSpacing: 1
        }

        // Demo mode toggle
        Rectangle {
            width: parent.width; height: 100; radius: 14
            color: "#141b22"; border.color: "#2b3744"; border.width: 1
            Row {
                anchors.fill: parent; anchors.margins: 18; spacing: 16
                Column {
                    width: 470; anchors.verticalCenter: parent.verticalCenter; spacing: 4
                    Text { text: "Demo Mode"; color: "#eef4fa"; font.pixelSize: 20; font.bold: true }
                    Text { text: "Animate all gauges to preview the full dashboard while parked."; color: "#8ea2b6"; font.pixelSize: 14 }
                }
                Rectangle {
                    width: 170; height: 54; radius: 10
                    anchors.verticalCenter: parent.verticalCenter
                    color: (st.state && st.state.demoMode) ? "#1f5a75" : "#222c37"
                    border.color: (st.state && st.state.demoMode) ? "#66d4ff" : "#445466"
                    border.width: 1.5
                    Text {
                        anchors.centerIn: parent
                        text: (st.state && st.state.demoMode) ? "DEMO: ON" : "LIVE CAR"
                        color: "#eef4fa"; font.pixelSize: 16; font.bold: true
                    }
                    MouseArea { anchors.fill: parent; onClicked: st.toggleDemoAsked() }
                }
            }
        }

        // Fullscreen toggle
        Rectangle {
            width: parent.width; height: 96; radius: 14
            color: "#141b22"; border.color: "#2b3744"; border.width: 1
            Row {
                anchors.fill: parent; anchors.margins: 18; spacing: 16
                Column {
                    width: 470; anchors.verticalCenter: parent.verticalCenter; spacing: 4
                    Text { text: "Full Screen View"; color: "#eef4fa"; font.pixelSize: 20; font.bold: true }
                    Text { text: "Expand Sensus Telemetry over the center display."; color: "#8ea2b6"; font.pixelSize: 14 }
                }
                Rectangle {
                    width: 170; height: 54; radius: 10
                    anchors.verticalCenter: parent.verticalCenter
                    color: "#222c37"; border.color: "#66d4ff"; border.width: 1.5
                    Text { anchors.centerIn: parent; text: "EXPAND"; color: "#eef4fa"; font.pixelSize: 16; font.bold: true }
                    MouseArea { anchors.fill: parent; onClicked: st.fullScreenAsked() }
                }
            }
        }

        // Calibration shortcut
        Rectangle {
            width: parent.width; height: 96; radius: 14
            color: "#141b22"; border.color: "#2b3744"; border.width: 1
            Row {
                anchors.fill: parent; anchors.margins: 18; spacing: 16
                Column {
                    width: 470; anchors.verticalCenter: parent.verticalCenter; spacing: 4
                    Text { text: "Calibrate Doors & Tyres"; color: "#eef4fa"; font.pixelSize: 20; font.bold: true }
                    Text { text: "Store current QVICIFCarSignal values as 'All shut'."; color: "#8ea2b6"; font.pixelSize: 14 }
                }
                Rectangle {
                    width: 170; height: 54; radius: 10
                    anchors.verticalCenter: parent.verticalCenter
                    color: "#222c37"; border.color: "#4d647a"; border.width: 1.5
                    Text { anchors.centerIn: parent; text: "SAVE SHUT"; color: "#eef4fa"; font.pixelSize: 16; font.bold: true }
                    MouseArea { anchors.fill: parent; onClicked: st.learnAsked() }
                }
            }
        }

        // About box
        Rectangle {
            width: parent.width; height: 140; radius: 14
            color: "#141b22"; border.color: "#2b3744"; border.width: 1
            Column {
                x: 20; y: 18; spacing: 6
                Text { text: "ABOUT SENSUS TELEMETRY"; color: "#66d4ff"; font.pixelSize: 14; font.letterSpacing: 1 }
                Text { text: "Version 1.0.0  •  IHU 3.0 / 3.1 / 3.2"; color: "#eef4fa"; font.pixelSize: 18 }
                Text { text: "Built for Volvo SPA Sensus Homebrew (SPAppstore)."; color: "#8ea2b6"; font.pixelSize: 15 }
                Text { text: "Logs: \\HDD3\\homebrew\\logs\\SensusTelemetry\\view.log"; color: "#6f8498"; font.pixelSize: 14 }
            }
        }
    }
}
