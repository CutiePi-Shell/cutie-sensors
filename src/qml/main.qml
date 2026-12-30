import Cutie
import Cutie.Sensors
import QtQuick
import QtQuick.Layouts

CutieWindow {
    id: mainWindow
    width: 400
    height: 800
    visible: true
    title: qsTr("Sensors")

    property var pages: [
        {
            text: qsTr("Accelerometer"),
            subText: qsTr("3D rolling ball in a tilted plane"),
            icon: "rotation-allowed-symbolic",
            componentPath: "AccelerometerPage.qml"
        },
        {
            text: qsTr("Gyroscope"),
            subText: qsTr("Stationary 3D object stabilized in space"),
            icon: "view-refresh-symbolic",
            componentPath: "GyroscopePage.qml"
        },
        {
            text: qsTr("Magnetometer"),
            subText: qsTr("Compass heading and magnetic field"),
            icon: "find-location-symbolic",
            componentPath: "MagnetometerPage.qml"
        },
        {
            text: qsTr("Light & Proximity"),
            subText: qsTr("Ambient light (lux) and near/far sensor"),
            icon: "display-brightness-symbolic",
            componentPath: "LightProximityPage.qml"
        }
    ]

    initialPage: CutiePage {
        width: mainWindow.width
        height: mainWindow.height

        Flickable {
            anchors.fill: parent
            contentHeight: rootColumn.height + 32
            clip: true

            Column {
                id: rootColumn
                width: parent.width
                spacing: 16

                CutiePageHeader {
                    width: parent.width
                    title: mainWindow.title
                    description: CutieSensors.backendName
                }

                // Sensor pages list (same pattern as cutie-settings)
                Column {
                    width: parent.width

                    Repeater {
                        model: mainWindow.pages

                        CutieListItem {
                            text: modelData.text
                            subText: modelData.subText
                            icon.name: modelData.icon
                            icon.color: Atmosphere.textColor

                            onClicked: {
                                var comp = Qt.createComponent(modelData.componentPath)
                                if (comp.status === Component.Ready) {
                                    mainWindow.pageStack.push(comp, {})
                                }
                            }
                        }
                    }
                }

                // Optional simulation toggle for testing on devices without sensors
                Card {
                    RowLayout {
                        Layout.fillWidth: true

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 2

                            CutieLabel {
                                text: qsTr("Demo / Simulation Mode")
                                font.pixelSize: 15
                                font.bold: true
                            }

                            CutieLabel {
                                text: qsTr("Generate synthetic readings for testing")
                                font.pixelSize: 12
                                opacity: 0.7
                            }
                        }

                        CutieToggle {
                            checked: CutieSensors.simulationMode
                            onToggled: CutieSensors.simulationMode = checked
                        }
                    }
                }
            }
        }
    }
}
