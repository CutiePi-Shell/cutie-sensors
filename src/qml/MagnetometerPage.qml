import Cutie
import Cutie.Sensors
import QtQuick
import QtQuick.Layouts

CutiePage {
    id: magPage

    Component.onCompleted: CutieSensors.magnetometerActive = true
    Component.onDestruction: CutieSensors.magnetometerActive = false

    property real displayAzimuth: 0.0

    function cardinal(deg) {
        var dirs = ["N", "NE", "E", "SE", "S", "SW", "W", "NW"]
        return dirs[Math.round(deg / 45) % 8]
    }

    // Smoothly animate compass needle even across the 359° <-> 0° boundary
    Timer {
        interval: 25
        running: true
        repeat: true
        onTriggered: {
            var diff = CutieSensors.azimuth - magPage.displayAzimuth
            if (diff > 180) diff -= 360
            if (diff < -180) diff += 360
            magPage.displayAzimuth = (magPage.displayAzimuth + diff * 0.2 + 360) % 360
            compassCanvas.requestPaint()
        }
    }

    Flickable {
        anchors.fill: parent
        contentHeight: mainColumn.height + 40
        clip: true

        Column {
            id: mainColumn
            width: parent.width
            spacing: 18

            CutiePageHeader {
                width: parent.width
                title: qsTr("Magnetometer")
                description: CutieSensors.magnetometerAvailable
                    ? qsTr("Compass heading and magnetic field strength")
                    : qsTr("Sensor unavailable (enable Demo Mode to preview)")
            }

            // ── Compass Card ─────────────────────────────────────────────────
            Card {
                padding: 14
                spacing: 10

                Canvas {
                    id: compassCanvas
                    Layout.fillWidth: true
                    Layout.preferredHeight: Math.min(width, 280)

                    onPaint: {
                        var ctx = getContext("2d")
                        ctx.clearRect(0, 0, width, height)

                        var cx = width * 0.5
                        var cy = height * 0.5
                        var radius = Math.min(width, height) * 0.42

                        // Outer bezel ring
                        ctx.beginPath()
                        ctx.arc(cx, cy, radius, 0, Math.PI * 2)
                        ctx.fillStyle = "rgba(255, 255, 255, 0.06)"
                        ctx.fill()
                        ctx.strokeStyle = "rgba(255, 255, 255, 0.35)"
                        ctx.lineWidth = 2.5
                        ctx.stroke()

                        // Fixed top heading marker
                        ctx.beginPath()
                        ctx.moveTo(cx, cy - radius - 10)
                        ctx.lineTo(cx - 6, cy - radius - 1)
                        ctx.lineTo(cx + 6, cy - radius - 1)
                        ctx.closePath()
                        ctx.fillStyle = "#ef4444"
                        ctx.fill()

                        // Rotating compass dial
                        ctx.save()
                        ctx.translate(cx, cy)
                        ctx.rotate(-magPage.displayAzimuth * Math.PI / 180.0)

                        // Degree ticks
                        for (var a = 0; a < 360; a += 15) {
                            var rad = (a - 90) * Math.PI / 180.0
                            var isMajor = (a % 90 === 0)
                            var inner = radius - (isMajor ? 16 : 9)
                            ctx.beginPath()
                            ctx.moveTo(Math.cos(rad) * inner, Math.sin(rad) * inner)
                            ctx.lineTo(Math.cos(rad) * (radius - 2), Math.sin(rad) * (radius - 2))
                            ctx.strokeStyle = isMajor ? "#ffffff" : "rgba(255,255,255,0.4)"
                            ctx.lineWidth = isMajor ? 2.5 : 1.2
                            ctx.stroke()
                        }

                        // Cardinal labels (N, E, S, W)
                        var labels = [
                            { t: "N", angle: -90, color: "#ef4444" },
                            { t: "E", angle:   0, color: "#ffffff" },
                            { t: "S", angle:  90, color: "#ffffff" },
                            { t: "W", angle: 180, color: "#ffffff" }
                        ]
                        ctx.font = "bold 18px Lato"
                        ctx.textAlign = "center"
                        ctx.textBaseline = "middle"
                        for (var i = 0; i < labels.length; ++i) {
                            var lr = labels[i].angle * Math.PI / 180.0
                            var dist = radius - 30
                            ctx.fillStyle = labels[i].color
                            ctx.fillText(labels[i].t, Math.cos(lr) * dist, Math.sin(lr) * dist)
                        }

                        // North-pointing needle (red top, light bottom)
                        ctx.beginPath()
                        ctx.moveTo(0, -radius * 0.52)
                        ctx.lineTo(-9, 0)
                        ctx.lineTo(9, 0)
                        ctx.closePath()
                        ctx.fillStyle = "#ef4444"
                        ctx.fill()

                        ctx.beginPath()
                        ctx.moveTo(0, radius * 0.52)
                        ctx.lineTo(-9, 0)
                        ctx.lineTo(9, 0)
                        ctx.closePath()
                        ctx.fillStyle = "rgba(255, 255, 255, 0.75)"
                        ctx.fill()

                        // Center hub
                        ctx.beginPath()
                        ctx.arc(0, 0, 5, 0, Math.PI * 2)
                        ctx.fillStyle = "#ffffff"
                        ctx.fill()

                        ctx.restore()
                    }
                }

                CutieLabel {
                    text: Math.round(magPage.displayAzimuth) + "°  " + magPage.cardinal(magPage.displayAzimuth)
                    font.pixelSize: 28
                    font.bold: true
                    Layout.alignment: Qt.AlignHCenter
                }
            }

            // ── Magnetic Field Card ──────────────────────────────────────────
            Card {
                spacing: 10

                CutieLabel {
                    text: qsTr("Magnetic Field (µT)")
                    font.pixelSize: 15
                    font.bold: true
                }

                GridLayout {
                    Layout.fillWidth: true
                    columns: 4
                    columnSpacing: 8

                    ColumnLayout {
                        Layout.fillWidth: true
                        CutieLabel { text: "X"; font.pixelSize: 12; opacity: 0.65 }
                        CutieLabel { text: CutieSensors.magX.toFixed(1); font.pixelSize: 16; font.bold: true }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        CutieLabel { text: "Y"; font.pixelSize: 12; opacity: 0.65 }
                        CutieLabel { text: CutieSensors.magY.toFixed(1); font.pixelSize: 16; font.bold: true }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        CutieLabel { text: "Z"; font.pixelSize: 12; opacity: 0.65 }
                        CutieLabel { text: CutieSensors.magZ.toFixed(1); font.pixelSize: 16; font.bold: true }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        CutieLabel { text: "|B|"; font.pixelSize: 12; opacity: 0.65 }
                        CutieLabel {
                            text: Math.sqrt(
                                CutieSensors.magX * CutieSensors.magX
                                + CutieSensors.magY * CutieSensors.magY
                                + CutieSensors.magZ * CutieSensors.magZ
                            ).toFixed(1)
                            font.pixelSize: 16
                            font.bold: true
                        }
                    }
                }
            }
        }
    }
}
