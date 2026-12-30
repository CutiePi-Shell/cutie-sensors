import Cutie
import Cutie.Sensors
import QtQuick
import QtQuick.Layouts

CutiePage {
    id: lightProxPage

    Component.onCompleted: {
        CutieSensors.lightActive = true
        CutieSensors.proximityActive = true
    }
    Component.onDestruction: {
        CutieSensors.lightActive = false
        CutieSensors.proximityActive = false
    }

    function lightCategory(lux) {
        if (lux < 10) return qsTr("Dark")
        if (lux < 80) return qsTr("Dim")
        if (lux < 400) return qsTr("Indoor")
        if (lux < 2000) return qsTr("Bright")
        return qsTr("Direct Sunlight")
    }

    // Logarithmic fill (0..1) so both indoor (50-500 lux) and sunny (10000+ lux) look smooth
    readonly property real lightFraction: Math.min(1.0, Math.log(CutieSensors.lux + 1) / Math.log(10001))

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
                title: qsTr("Light & Proximity")
            }

            // ── Ambient Light Card ───────────────────────────────────────────
            Card {
                spacing: 14

                RowLayout {
                    Layout.fillWidth: true

                    CutieLabel {
                        text: qsTr("Ambient Light")
                        font.pixelSize: 16
                        font.bold: true
                        Layout.fillWidth: true
                    }

                    CutieLabel {
                        text: CutieSensors.lightAvailable ? qsTr("Active") : qsTr("Unavailable")
                        font.pixelSize: 12
                        opacity: 0.65
                    }
                }

                // Glowing sun/brightness indicator
                Item {
                    Layout.alignment: Qt.AlignHCenter
                    width: 120
                    height: 120

                    Rectangle {
                        anchors.centerIn: parent
                        width: 60 + lightProxPage.lightFraction * 56
                        height: width
                        radius: width / 2
                        color: "#f59e0b"
                        opacity: 0.15 + lightProxPage.lightFraction * 0.35

                        Behavior on width { NumberAnimation { duration: 150 } }
                    }

                    Rectangle {
                        anchors.centerIn: parent
                        width: 56
                        height: 56
                        radius: 28
                        color: "#fbbf24"
                        opacity: 0.4 + lightProxPage.lightFraction * 0.6
                    }
                }

                CutieLabel {
                    text: Math.round(CutieSensors.lux) + " lux"
                    font.pixelSize: 32
                    font.bold: true
                    Layout.alignment: Qt.AlignHCenter
                }

                CutieLabel {
                    text: lightProxPage.lightCategory(CutieSensors.lux)
                    font.pixelSize: 14
                    opacity: 0.75
                    Layout.alignment: Qt.AlignHCenter
                }

                // Light level bar
                Rectangle {
                    Layout.fillWidth: true
                    height: 8
                    radius: 4
                    color: Atmosphere.secondaryAlphaColor
                    opacity: 0.25

                    Rectangle {
                        height: parent.height
                        radius: 4
                        color: "#f59e0b"
                        width: parent.width * lightProxPage.lightFraction
                        Behavior on width { NumberAnimation { duration: 120 } }
                    }
                }
            }

            // ── Proximity Sensor Card ────────────────────────────────────────
            Card {
                spacing: 14

                RowLayout {
                    Layout.fillWidth: true

                    CutieLabel {
                        text: qsTr("Proximity")
                        font.pixelSize: 16
                        font.bold: true
                        Layout.fillWidth: true
                    }

                    CutieLabel {
                        text: CutieSensors.proximityAvailable ? qsTr("Active") : qsTr("Unavailable")
                        font.pixelSize: 12
                        opacity: 0.65
                    }
                }

                // Visual near / far radar indicator
                Item {
                    Layout.alignment: Qt.AlignHCenter
                    width: 120
                    height: 120

                    Rectangle {
                        anchors.centerIn: parent
                        width: CutieSensors.near ? 110 : 72
                        height: width
                        radius: width / 2
                        color: "transparent"
                        border.color: CutieSensors.near ? "#ef4444" : "#22c55e"
                        border.width: 3
                        opacity: 0.5

                        Behavior on width { NumberAnimation { duration: 180 } }
                    }

                    Rectangle {
                        anchors.centerIn: parent
                        width: 58
                        height: 58
                        radius: 29
                        color: CutieSensors.near ? "#ef4444" : "#22c55e"
                        opacity: 0.85
                    }
                }

                CutieLabel {
                    text: CutieSensors.near ? qsTr("Object Near") : qsTr("Clear (Far)")
                    font.pixelSize: 22
                    font.bold: true
                    Layout.alignment: Qt.AlignHCenter
                }

                CutieLabel {
                    text: qsTr("Cover the top of the screen to test proximity")
                    font.pixelSize: 12
                    opacity: 0.7
                    Layout.alignment: Qt.AlignHCenter
                }
            }
        }
    }
}
