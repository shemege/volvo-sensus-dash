import QtQuick 2.0

Rectangle {
    id: root
    width: 768
    height: 1024
    color: "transparent"

    // Properties pushed by view/shell.cpp
    property int safeX: 0
    property int safeY: 0
    property int safeWidth: 768
    property int safeHeight: 1024
    property int touchY: 0
    property int layoutState: 4

    property string carSays: ""
    property string gpsSays: ""
    property string clockText: "--:--"
    property string diagText: "Initializing..."
    property int demoMode: 0

    // Signals wired to view/shell.cpp
    signal fullScreenAsked()
    signal learnAsked()
    signal toggleDemoAsked()

    property int activeTab: 0
    property real demoPhase: 0

    // Smooth demo animation timer (only runs when demoMode == 1)
    Timer {
        interval: 60
        repeat: true
        running: root.demoMode === 1
        onTriggered: {
            root.demoPhase += 0.04
        }
    }

    // Parsed live telemetry model
    QtObject {
        id: telemetry
        property bool demoMode: root.demoMode === 1
        property string diagText: root.diagText

        property var cn: root.carSays === "" ? [] : root.carSays.split(" ").map(Number)
        property bool carAny: cn.length >= 44 && cn[0] === 1
        property bool carKnown: carAny && cn[1] === 1
        property var units: [["l/100 km", "km/l", "mpg", "mpg (US)"], ["km/h", "mph"], ["km", "mi"]]
        property int tenths: carAny && cn[33] > (cn[30] > 1 ? 100 : 30) ? 10 : 1

        property bool night: carAny && cn[37] === 1
        property int lightVal: carAny ? cn[38] : 0

        function diffList(from, names) {
            var o = [], heard = false, k
            if (!carKnown) return o
            for (k = 2; k < 12; k++) if (cn[k] !== 0) heard = true
            if (!heard) return o
            for (var i = 0; i < names.length; i++) {
                if (cn[2 + from + i] !== cn[16 + from + i]) o.push(names[i])
            }
            return o
        }

        property var openDoors: diffList(0, ["Driver", "Pass", "RL", "RR", "Boot"])
        property var openWindows: diffList(5, ["Driver", "Pass", "RL", "RR", "Roof"])
        property var warnTyres: diffList(10, ["FL", "FR", "RL", "RR"])

        property string doorsSummary: !carAny ? "NO DATA" : !carKnown ? "CALIBRATE" : (openDoors.length ? "OPEN: " + openDoors.join(", ") : "ALL SHUT")
        property string windowsSummary: !carAny ? "NO DATA" : !carKnown ? "CALIBRATE" : (openWindows.length ? "OPEN: " + openWindows.join(", ") : "ALL SHUT")
        property string tyresSummary: !carAny ? "NO DATA" : !carKnown ? "CALIBRATE" : (warnTyres.length ? "CHECK: " + warnTyres.join(", ") : "OK")

        property string speedUnit: carAny && units[1][cn[31]] ? units[1][cn[31]] : "km/h"
        property string distUnit: carAny && units[2][cn[32]] ? units[2][cn[32]] : "km"

        function fmtAmount(idx, uIdx, scale) {
            if (!carAny) return ""
            var v = cn[33 + idx]
            var u = units[uIdx][cn[30 + uIdx]]
            if (v > 0 && v < 10000 && u) return (v / scale).toFixed(scale > 1 ? 1 : 0) + " " + u
            return ""
        }

        property string avgFuelText: demoMode ? "6.4 l/100 km" : fmtAmount(0, 0, tenths)
        property string avgSpeedText: demoMode ? "78 " + speedUnit : fmtAmount(1, 1, 1)
        property string instFuelText: demoMode ? "5.8 l/100 km" : fmtAmount(2, 0, tenths)
        property int rangeVal: demoMode ? 680 : (carAny && cn[36] > 0 && cn[36] < 10000 ? cn[36] : 0)
        property bool lowFuel: rangeVal > 0 && rangeVal < (distUnit === "mi" ? 50 : 80)

        // GPS
        property var gn: root.gpsSays === "" ? [] : root.gpsSays.split(" ").map(Number)
        property bool gpsOk: demoMode || (gn.length >= 4 && gn[0] === 1)
        property int gpsLat: gn.length >= 4 ? gn[1] : 0
        property int gpsLon: gn.length >= 4 ? gn[2] : 0
        property int gpsSats: demoMode ? 9 : (gn.length >= 4 ? gn[3] : 0)

        // Gauge display values (live vs demo)
        property bool hasSpeed: demoMode
        property real speedVal: demoMode ? (108 + Math.sin(root.demoPhase) * 14) : 0

        property bool hasRpm: demoMode
        property real rpmVal: demoMode ? (2.35 + Math.sin(root.demoPhase * 1.3) * 0.45) : 0

        property string gearText: demoMode ? "D4" : "--"
        property string driveMode: demoMode ? "HYBRID" : (night ? "NIGHT" : "LIVE")

        property bool hasCoolant: demoMode
        property real coolantC: demoMode ? 88 : 0

        property bool hasFuelPct: demoMode
        property real fuelPct: demoMode ? 74 : 0

        property bool hasGForce: demoMode
        property real gLat: demoMode ? (Math.sin(root.demoPhase * 0.8) * 0.08) : 0
        property real gLon: demoMode ? (Math.cos(root.demoPhase * 0.6) * 0.11) : 0
        property real gTotal: demoMode ? Math.sqrt(gLat * gLat + gLon * gLon) : 0

        function tyreWarn(idx) {
            if (demoMode) return false
            if (!carKnown) return false
            return cn[12 + idx] !== cn[26 + idx]
        }

        function tyreText(idx) {
            if (demoMode) return idx < 2 ? "2.4 bar" : "2.5 bar"
            if (!carAny) return "--"
            if (!carKnown) return "RAW " + cn[12 + idx]
            return tyreWarn(idx) ? "CHECK" : "OK"
        }

        property bool hasAlert: !demoMode && (openDoors.length > 0 || warnTyres.length > 0 || lowFuel)
        property string statusLine1: demoMode ? "DOORS LOCKED"
                                              : !carAny ? "WAITING FOR CAR"
                                              : !carKnown ? "CALIBRATION NEEDED"
                                              : openDoors.length ? ("OPEN: " + openDoors.join(", ").toUpperCase())
                                              : "DOORS CLOSED"
        property string statusLine2: demoMode ? "ALL SYSTEMS NORMAL"
                                              : !carAny ? "TAP DIAGNOSTICS FOR RAW BUS"
                                              : warnTyres.length ? "CHECK TYRE PRESSURE"
                                              : lowFuel ? "LOW FUEL RANGE"
                                              : "ALL SYSTEMS NORMAL"
    }

    // Main framed container positioned inside safe area
    Rectangle {
        id: frame
        x: root.safeWidth > 0 ? root.safeX : 0
        y: root.safeHeight > 0 ? root.safeY : 0
        width: root.safeWidth > 0 ? root.safeWidth : root.width
        height: root.safeHeight > 0 ? root.safeHeight : root.height
        color: "#0b0f14"
        clip: true

        // Virtual 768x1024 layout scaled smoothly to fit tile or full screen
        Item {
            width: 768; height: 1024
            anchors.centerIn: parent
            scale: Math.min(frame.width / 768, frame.height / 1024)

            // Subtle dark vertical background gradient
            Rectangle {
                anchors.fill: parent
                gradient: Gradient {
                    GradientStop { position: 0.0; color: "#0b1016" }
                    GradientStop { position: 0.5; color: "#10161e" }
                    GradientStop { position: 1.0; color: "#0c1117" }
                }
            }

            // TOP STATUS BAR
            Item {
                id: topBar
                x: 0; y: 0; width: 768; height: 56

                Row {
                    x: 24; anchors.verticalCenter: parent.verticalCenter
                    spacing: 14
                    Text { text: root.clockText; color: "#e6eff8"; font.pixelSize: 22 }
                    Text { text: telemetry.demoMode ? "DEMO" : "SENSUS"; color: telemetry.demoMode ? "#66d4ff" : "#8ea2b6"; font.pixelSize: 16; anchors.verticalCenter: parent.verticalCenter }
                    Text { text: telemetry.gpsOk ? "GPS" : "NO GPS"; color: telemetry.gpsOk ? "#9ec4da" : "#566879"; font.pixelSize: 16; anchors.verticalCenter: parent.verticalCenter }
                }

                Text {
                    anchors.centerIn: parent
                    text: telemetry.demoMode ? "18 °C" : (telemetry.night ? "NIGHT" : "DAY")
                    color: "#c8d6e4"
                    font.pixelSize: 21
                }

                Text {
                    anchors.right: parent.right; anchors.rightMargin: 24
                    anchors.verticalCenter: parent.verticalCenter
                    text: "SENSUS TELEMETRY"
                    color: "#b7c8da"
                    font.pixelSize: 18
                    font.letterSpacing: 1
                }

                Rectangle {
                    anchors.bottom: parent.bottom; width: parent.width; height: 1
                    color: "#2a3644"
                }
            }

            // TAB CONTENT AREA (between top bar and bottom nav bar)
            Item {
                id: content
                x: 0; y: 56; width: 768; height: 882

                TelemetryTab {
                    anchors.fill: parent
                    visible: root.activeTab === 0
                    state: telemetry
                }
                DiagnosticsTab {
                    anchors.fill: parent
                    visible: root.activeTab === 1
                    state: telemetry
                    onLearnAsked: root.learnAsked()
                }
                TripTab {
                    anchors.fill: parent
                    visible: root.activeTab === 2
                    state: telemetry
                }
                SettingsTab {
                    anchors.fill: parent
                    visible: root.activeTab === 3
                    state: telemetry
                    onToggleDemoAsked: root.toggleDemoAsked()
                    onFullScreenAsked: root.fullScreenAsked()
                    onLearnAsked: root.learnAsked()
                }
            }

            // BOTTOM NAVIGATION TABS
            Rectangle {
                id: bottomBar
                x: 0; y: 938; width: 768; height: 86
                color: "#0f151c"
                Rectangle { width: parent.width; height: 1; color: "#283543" }

                Row {
                    anchors.fill: parent
                    Repeater {
                        model: ["TELEMETRY", "DIAGNOSTICS", "TRIP", "SETTINGS"]
                        Item {
                            width: 192; height: 86
                            Rectangle {
                                anchors.top: parent.top; width: parent.width; height: 4
                                color: root.activeTab === index ? "#66d4ff" : "transparent"
                            }
                            Rectangle {
                                anchors.fill: parent
                                color: root.activeTab === index ? "#17212c" : "transparent"
                            }
                            Text {
                                anchors.centerIn: parent
                                text: modelData
                                color: root.activeTab === index ? "#eef7ff" : "#8094a8"
                                font.pixelSize: 17
                                font.bold: root.activeTab === index
                                font.letterSpacing: 0.8
                            }
                            MouseArea {
                                anchors.fill: parent
                                onClicked: root.activeTab = index
                            }
                        }
                    }
                }
            }
        }
    }
}
