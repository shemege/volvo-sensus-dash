import QtQuick 2.0

Item {
    id: trip
    property var state: null

    Column {
        x: 24; y: 20
        width: parent.width - 48
        spacing: 16

        Text {
            text: "TRIP COMPUTER"
            color: "#eef4fa"
            font.pixelSize: 24; font.bold: true
            font.letterSpacing: 1
        }
        Text {
            text: "Live fuel consumption, range and average speed from Volvo Sensus"
            color: "#8196ab"
            font.pixelSize: 15
        }

        Row {
            spacing: 16
            Rectangle {
                width: 352; height: 150; radius: 14
                color: "#141b22"; border.color: "#2b3744"; border.width: 1
                Column {
                    x: 20; y: 18; spacing: 8
                    Text { text: "DISTANCE TO EMPTY"; color: "#66d4ff"; font.pixelSize: 14; font.letterSpacing: 1 }
                    Text {
                        text: (trip.state && trip.state.rangeVal > 0) ? (trip.state.rangeVal + " " + trip.state.distUnit) : "--"
                        color: "#eef4fa"; font.pixelSize: 40; font.bold: true
                    }
                }
            }
            Rectangle {
                width: 352; height: 150; radius: 14
                color: "#141b22"; border.color: "#2b3744"; border.width: 1
                Column {
                    x: 20; y: 18; spacing: 8
                    Text { text: "AVERAGE SPEED"; color: "#66d4ff"; font.pixelSize: 14; font.letterSpacing: 1 }
                    Text {
                        text: (trip.state && trip.state.avgSpeedText !== "") ? trip.state.avgSpeedText : "--"
                        color: "#eef4fa"; font.pixelSize: 40; font.bold: true
                    }
                }
            }
        }

        Row {
            spacing: 16
            Rectangle {
                width: 352; height: 150; radius: 14
                color: "#141b22"; border.color: "#2b3744"; border.width: 1
                Column {
                    x: 20; y: 18; spacing: 8
                    Text { text: "AVERAGE FUEL"; color: "#66d4ff"; font.pixelSize: 14; font.letterSpacing: 1 }
                    Text {
                        text: (trip.state && trip.state.avgFuelText !== "") ? trip.state.avgFuelText : "--"
                        color: "#eef4fa"; font.pixelSize: 40; font.bold: true
                    }
                }
            }
            Rectangle {
                width: 352; height: 150; radius: 14
                color: "#141b22"; border.color: "#2b3744"; border.width: 1
                Column {
                    x: 20; y: 18; spacing: 8
                    Text { text: "INSTANT FUEL"; color: "#66d4ff"; font.pixelSize: 14; font.letterSpacing: 1 }
                    Text {
                        text: (trip.state && trip.state.instFuelText !== "") ? trip.state.instFuelText : "--"
                        color: "#eef4fa"; font.pixelSize: 40; font.bold: true
                    }
                }
            }
        }

        Rectangle {
            width: parent.width; height: 140; radius: 14
            color: "#141b22"; border.color: "#2b3744"; border.width: 1
            Column {
                x: 20; y: 18; spacing: 10
                Text { text: "GPS LOCATION"; color: "#66d4ff"; font.pixelSize: 14; font.letterSpacing: 1 }
                Text {
                    text: (trip.state && trip.state.gpsOk) ? ("Lat: " + trip.state.gpsLat + "   Lon: " + trip.state.gpsLon) : "Waiting for GPS fix from QVICIFLocation"
                    color: "#eef4fa"; font.pixelSize: 22
                }
                Text {
                    text: (trip.state && trip.state.gpsOk) ? ("Satellites: " + trip.state.gpsSats) : "Satellites: --"
                    color: "#8ea2b6"; font.pixelSize: 16
                }
            }
        }
    }
}
