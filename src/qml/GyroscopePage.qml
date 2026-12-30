import Cutie
import Cutie.Sensors
import QtQuick
import QtQuick.Layouts

CutiePage {
    id: gyroPage

    Component.onCompleted: CutieSensors.gyroscopeActive = true
    Component.onDestruction: CutieSensors.gyroscopeActive = false

    // Integrated device rotation (in radians). We render the 3D cube using the
    // INVERSE rotation so the object stays visually stationary in 3D space.
    property real rotX: 0.35
    property real rotY: -0.45
    property real rotZ: 0.0

    function recenter() {
        rotX = 0.35
        rotY = -0.45
        rotZ = 0.0
    }

    Timer {
        interval: 16
        running: true
        repeat: true
        onTriggered: {
            var dt = 0.016
            var degToRad = Math.PI / 180.0
            // Apply inverse of angular velocity so the 3D cube counter-rotates
            gyroPage.rotX -= CutieSensors.gyroX * degToRad * dt
            gyroPage.rotY -= CutieSensors.gyroY * degToRad * dt
            gyroPage.rotZ -= CutieSensors.gyroZ * degToRad * dt
            cubeCanvas.requestPaint()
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
                title: qsTr("Gyroscope")
                description: CutieSensors.gyroscopeAvailable
                    ? qsTr("Rotate the device — the 3D cube stays stabilized")
                    : qsTr("Sensor unavailable (enable Demo Mode to preview)")
            }

            // ── Stationary 3D Cube Canvas ────────────────────────────────────
            Card {
                padding: 12
                spacing: 12

                Canvas {
                    id: cubeCanvas
                    Layout.fillWidth: true
                    Layout.preferredHeight: Math.min(width, 300)

                    function rotate3D(v, rx, ry, rz) {
                        // Rotate around X
                        var cy = Math.cos(rx), sy = Math.sin(rx)
                        var y1 = v[1] * cy - v[2] * sy
                        var z1 = v[1] * sy + v[2] * cy
                        // Rotate around Y
                        var cx = Math.cos(ry), sx = Math.sin(ry)
                        var x2 = v[0] * cx + z1 * sx
                        var z2 = -v[0] * sx + z1 * cx
                        // Rotate around Z
                        var cz = Math.cos(rz), sz = Math.sin(rz)
                        var x3 = x2 * cz - y1 * sz
                        var y3 = x2 * sz + y1 * cz
                        return [x3, y3, z2]
                    }

                    function project(p) {
                        var dist = 4.0
                        var scale = Math.min(width, height) * 0.95 / (dist - p[2])
                        return { x: width * 0.5 + p[0] * scale, y: height * 0.5 - p[1] * scale, z: p[2] }
                    }

                    onPaint: {
                        var ctx = getContext("2d")
                        ctx.clearRect(0, 0, width, height)

                        var s = 0.72
                        var verts = [
                            [-s,-s,-s], [ s,-s,-s], [ s, s,-s], [-s, s,-s],
                            [-s,-s, s], [ s,-s, s], [ s, s, s], [-s, s, s]
                        ]

                        var transformed = []
                        var projected = []
                        for (var i = 0; i < verts.length; ++i) {
                            var r = rotate3D(verts[i], gyroPage.rotX, gyroPage.rotY, gyroPage.rotZ)
                            transformed.push(r)
                            projected.push(project(r))
                        }

                        var faces = [
                            { idx: [4,5,6,7], color: "rgba(59, 130, 246, 0.78)" },  // Front (Blue)
                            { idx: [1,0,3,2], color: "rgba(30, 64, 175, 0.78)" },   // Back
                            { idx: [3,7,6,2], color: "rgba(16, 185, 129, 0.78)" },  // Top (Green)
                            { idx: [0,1,5,4], color: "rgba(5, 150, 105, 0.78)" },   // Bottom
                            { idx: [5,1,2,6], color: "rgba(245, 158, 11, 0.78)" },  // Right (Amber)
                            { idx: [0,4,7,3], color: "rgba(217, 119, 6, 0.78)" }    // Left
                        ]

                        // Painter's algorithm: sort faces back-to-front by average Z
                        for (var f = 0; f < faces.length; ++f) {
                            var ids = faces[f].idx
                            faces[f].avgZ = (transformed[ids[0]][2] + transformed[ids[1]][2]
                                           + transformed[ids[2]][2] + transformed[ids[3]][2]) * 0.25
                        }
                        faces.sort(function(a, b) { return a.avgZ - b.avgZ })

                        for (var fi = 0; fi < faces.length; ++fi) {
                            var face = faces[fi]
                            ctx.beginPath()
                            ctx.moveTo(projected[face.idx[0]].x, projected[face.idx[0]].y)
                            for (var k = 1; k < 4; ++k)
                                ctx.lineTo(projected[face.idx[k]].x, projected[face.idx[k]].y)
                            ctx.closePath()
                            ctx.fillStyle = face.color
                            ctx.fill()
                            ctx.strokeStyle = "rgba(255, 255, 255, 0.85)"
                            ctx.lineWidth = 1.5
                            ctx.stroke()
                        }
                    }
                }

                CutieButton {
                    Layout.fillWidth: true
                    text: qsTr("Re-center Object")
                    onClicked: gyroPage.recenter()
                }
            }

            // ── Live Values Card ─────────────────────────────────────────────
            Card {
                spacing: 10

                CutieLabel {
                    text: qsTr("Angular Velocity (°/s)")
                    font.pixelSize: 15
                    font.bold: true
                }

                GridLayout {
                    Layout.fillWidth: true
                    columns: 3
                    columnSpacing: 12

                    ColumnLayout {
                        Layout.fillWidth: true
                        CutieLabel { text: "X (Pitch)"; font.pixelSize: 12; opacity: 0.65 }
                        CutieLabel { text: CutieSensors.gyroX.toFixed(1); font.pixelSize: 18; font.bold: true }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        CutieLabel { text: "Y (Roll)"; font.pixelSize: 12; opacity: 0.65 }
                        CutieLabel { text: CutieSensors.gyroY.toFixed(1); font.pixelSize: 18; font.bold: true }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        CutieLabel { text: "Z (Yaw)"; font.pixelSize: 12; opacity: 0.65 }
                        CutieLabel { text: CutieSensors.gyroZ.toFixed(1); font.pixelSize: 18; font.bold: true }
                    }
                }
            }
        }
    }
}
