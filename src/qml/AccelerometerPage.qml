import Cutie
import Cutie.Sensors
import QtQuick
import QtQuick.Layouts

CutiePage {
    id: accelPage

    Component.onCompleted: CutieSensors.accelerometerActive = true
    Component.onDestruction: CutieSensors.accelerometerActive = false

    // Ball state in normalized plane coordinates [-1 .. +1]
    property real ballX: 0.0
    property real ballY: 0.0
    property real velX: 0.0
    property real velY: 0.0
    property real ballRadius: 0.13

    // Corner flash intensities [topLeft, topRight, bottomRight, bottomLeft]
    property var cornerFlash: [0.0, 0.0, 0.0, 0.0]

    function resetBall() {
        ballX = 0.0
        ballY = 0.0
        velX = 0.0
        velY = 0.0
        cornerFlash = [0.0, 0.0, 0.0, 0.0]
    }

    // 60 FPS physics step: gravity rolls the ball and bounces off walls & corners
    Timer {
        interval: 16
        running: true
        repeat: true
        onTriggered: {
            var dt = 0.016
            var limit = 1.0 - accelPage.ballRadius

            // Tilt acceleration (scaled so gentle tilts move smoothly)
            accelPage.velX += (-CutieSensors.accelX * 0.35) * dt
            accelPage.velY += (CutieSensors.accelY * 0.35) * dt

            // Light rolling friction
            accelPage.velX *= 0.985
            accelPage.velY *= 0.985

            accelPage.ballX += accelPage.velX * dt
            accelPage.ballY += accelPage.velY * dt

            var hitLeft = false, hitRight = false, hitTop = false, hitBottom = false

            if (accelPage.ballX < -limit) {
                accelPage.ballX = -limit
                accelPage.velX = Math.abs(accelPage.velX) * 0.65
                hitLeft = true
            } else if (accelPage.ballX > limit) {
                accelPage.ballX = limit
                accelPage.velX = -Math.abs(accelPage.velX) * 0.65
                hitRight = true
            }

            if (accelPage.ballY < -limit) {
                accelPage.ballY = -limit
                accelPage.velY = Math.abs(accelPage.velY) * 0.65
                hitTop = true
            } else if (accelPage.ballY > limit) {
                accelPage.ballY = limit
                accelPage.velY = -Math.abs(accelPage.velY) * 0.65
                hitBottom = true
            }

            // Flash the nearest corner when the ball hits a corner or wall edge
            var f = accelPage.cornerFlash.slice()
            for (var i = 0; i < 4; ++i) f[i] = Math.max(0.0, f[i] - 0.05)

            if ((hitLeft || hitTop) && accelPage.ballX < -0.45 && accelPage.ballY < -0.45) f[0] = 1.0
            if ((hitRight || hitTop) && accelPage.ballX > 0.45 && accelPage.ballY < -0.45) f[1] = 1.0
            if ((hitRight || hitBottom) && accelPage.ballX > 0.45 && accelPage.ballY > 0.45) f[2] = 1.0
            if ((hitLeft || hitBottom) && accelPage.ballX < -0.45 && accelPage.ballY > 0.45) f[3] = 1.0

            accelPage.cornerFlash = f
            planeCanvas.requestPaint()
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
                title: qsTr("Accelerometer")
                description: CutieSensors.accelerometerAvailable
                    ? qsTr("Tilt the device to roll the ball into the corners")
                    : qsTr("Sensor unavailable (enable Demo Mode to preview)")
            }

            // ── 3D Perspective Plane + Rolling Ball ──────────────────────────
            Card {
                padding: 12
                spacing: 12

                Canvas {
                    id: planeCanvas
                    Layout.fillWidth: true
                    Layout.preferredHeight: Math.min(width, 300)

                    // Simple 3D perspective projection for a tilted tray
                    function project(x, y, z) {
                        var tilt = 0.62 // ~35 deg camera pitch
                        var cosT = Math.cos(tilt)
                        var sinT = Math.sin(tilt)
                        var py = y * cosT - z * sinT
                        var pz = y * sinT + z * cosT + 3.2
                        var scale = Math.min(width, height) * 0.92 / pz
                        return {
                            x: width * 0.5 + x * scale,
                            y: height * 0.52 + py * scale,
                            s: scale
                        }
                    }

                    onPaint: {
                        var ctx = getContext("2d")
                        ctx.clearRect(0, 0, width, height)

                        var corners = [
                            project(-1, -1, 0),
                            project( 1, -1, 0),
                            project( 1,  1, 0),
                            project(-1,  1, 0)
                        ]
                        var wallTop = [
                            project(-1, -1, 0.22),
                            project( 1, -1, 0.22),
                            project( 1,  1, 0.22),
                            project(-1,  1, 0.22)
                        ]

                        // Draw floor plane
                        ctx.beginPath()
                        ctx.moveTo(corners[0].x, corners[0].y)
                        for (var i = 1; i < 4; ++i) ctx.lineTo(corners[i].x, corners[i].y)
                        ctx.closePath()
                        ctx.fillStyle = "rgba(120, 150, 200, 0.14)"
                        ctx.fill()

                        // Draw perspective grid lines on the floor
                        ctx.strokeStyle = "rgba(255, 255, 255, 0.16)"
                        ctx.lineWidth = 1
                        for (var g = -0.5; g <= 0.51; g += 0.5) {
                            var a = project(g, -1, 0), b = project(g, 1, 0)
                            ctx.beginPath(); ctx.moveTo(a.x, a.y); ctx.lineTo(b.x, b.y); ctx.stroke()
                            var c = project(-1, g, 0), d = project(1, g, 0)
                            ctx.beginPath(); ctx.moveTo(c.x, c.y); ctx.lineTo(d.x, d.y); ctx.stroke()
                        }

                        // Draw raised back/side tray rim
                        ctx.strokeStyle = "rgba(255, 255, 255, 0.45)"
                        ctx.lineWidth = 2
                        for (var k = 0; k < 4; ++k) {
                            var next = (k + 1) % 4
                            ctx.beginPath()
                            ctx.moveTo(corners[k].x, corners[k].y)
                            ctx.lineTo(wallTop[k].x, wallTop[k].y)
                            ctx.lineTo(wallTop[next].x, wallTop[next].y)
                            ctx.lineTo(corners[next].x, corners[next].y)
                            ctx.stroke()
                        }

                        // Highlight corners when the ball hits them
                        for (var ci = 0; ci < 4; ++ci) {
                            var fl = accelPage.cornerFlash[ci]
                            if (fl > 0.02) {
                                ctx.beginPath()
                                ctx.arc(corners[ci].x, corners[ci].y, 12 + fl * 10, 0, Math.PI * 2)
                                ctx.fillStyle = "rgba(59, 130, 246, " + (fl * 0.7) + ")"
                                ctx.fill()
                            }
                        }

                        // Draw ball shadow on the floor
                        var shadowP = project(accelPage.ballX, accelPage.ballY, 0.0)
                        var ballP = project(accelPage.ballX, accelPage.ballY, accelPage.ballRadius)
                        var rPx = accelPage.ballRadius * ballP.s

                        ctx.save()
                        ctx.translate(shadowP.x, shadowP.y)
                        ctx.scale(1.0, 0.58)
                        ctx.beginPath()
                        ctx.arc(0, 0, rPx * 1.05, 0, Math.PI * 2)
                        ctx.fillStyle = "rgba(0, 0, 0, 0.4)"
                        ctx.fill()
                        ctx.restore()

                        // Draw 3D shaded sphere
                        var grad = ctx.createRadialGradient(
                            ballP.x - rPx * 0.35, ballP.y - rPx * 0.35, rPx * 0.1,
                            ballP.x, ballP.y, rPx
                        )
                        grad.addColorStop(0, "#93c5fd")
                        grad.addColorStop(0.5, "#3b82f6")
                        grad.addColorStop(1, "#1e3a8a")

                        ctx.beginPath()
                        ctx.arc(ballP.x, ballP.y, rPx, 0, Math.PI * 2)
                        ctx.fillStyle = grad
                        ctx.fill()
                    }
                }

                CutieButton {
                    Layout.fillWidth: true
                    text: qsTr("Reset Ball")
                    onClicked: accelPage.resetBall()
                }
            }

            // ── Live Values Card ─────────────────────────────────────────────
            Card {
                spacing: 10

                CutieLabel {
                    text: qsTr("Live Readings (m/s²)")
                    font.pixelSize: 15
                    font.bold: true
                }

                GridLayout {
                    Layout.fillWidth: true
                    columns: 3
                    columnSpacing: 12

                    ColumnLayout {
                        Layout.fillWidth: true
                        CutieLabel { text: "X"; font.pixelSize: 12; opacity: 0.65 }
                        CutieLabel { text: CutieSensors.accelX.toFixed(2); font.pixelSize: 18; font.bold: true }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        CutieLabel { text: "Y"; font.pixelSize: 12; opacity: 0.65 }
                        CutieLabel { text: CutieSensors.accelY.toFixed(2); font.pixelSize: 18; font.bold: true }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        CutieLabel { text: "Z"; font.pixelSize: 12; opacity: 0.65 }
                        CutieLabel { text: CutieSensors.accelZ.toFixed(2); font.pixelSize: 18; font.bold: true }
                    }
                }
            }
        }
    }
}
