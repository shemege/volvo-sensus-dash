import QtQuick 2.0

Rectangle {
    width: 768
    height: 1024
    color: "#0b0f14"

    property int safeX: 0
    property int safeY: 0
    property int safeWidth: 768
    property int safeHeight: 1024
    property int touchY: 0
    property int layoutState: 4
    property string carSays: ""
    property string gpsSays: ""
    property string clockText: "--:--"
    property string diagText: ""
    property int demoMode: 0

    signal fullScreenAsked()
    signal learnAsked()
    signal toggleDemoAsked()

    Column {
        anchors.centerIn: parent
        spacing: 16
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "SENSUS TELEMETRY (RESCUE)"
            color: "#66d4ff"
            font.pixelSize: 28
            font.bold: true
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "main.qml failed to load — check \\HDD3\\homebrew\\logs\\SensusTelemetry\\view.log"
            color: "#eef4fa"
            font.pixelSize: 18
        }
    }
}
