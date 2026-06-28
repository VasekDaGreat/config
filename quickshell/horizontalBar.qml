import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Services.UPower
import QtQuick
import QtQuick.Layouts

PanelWindow {
    id: root

    property color colBg: "#bb1a1b26"
    property color colFg: "#a9b1d6"
    property color colNotUsedWS: "#444b6a"
    property color colUsedWS: "#7aa2f7"
    property color colActiveWS: "#0db9d7"
    property color yellow: "#e0af68"
    property color green: "#13c299"
    property string fontFamily: "JetBrainsMono Nerd Font"
    property int clockFontSize: 16
    property int fontSize: 15
    property int panelHeight: 40

    anchors.top: true
    anchors.left: true
    anchors.right: true
    implicitHeight: root.panelHeight
    color: root.colBg

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 20
        anchors.rightMargin: 20
        spacing: 0

        // LEFT THIRD
        Item {
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignVCenter
            implicitHeight: parent.height

            RowLayout {
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                spacing: 8

                Repeater {
                    model: 10

                    Text {
                        Layout.alignment: Qt.AlignVCenter

                        property var ws: Hyprland.workspaces.values.find(w => w.id === index + 1)
                        property bool isActive: Hyprland.focusedWorkspace?.id === (index + 1)

                        text: index === 9 ? "0" : String(index + 1)
                        color: isActive ? root.colActiveWS : (ws ? root.colUsedWS : root.colNotUsedWS)

                        font {
                            family: root.fontFamily
                            pixelSize: root.fontSize
                            bold: true
                        }

                        MouseArea {
                            anchors.fill: parent
                            onClicked: Hyprland.dispatch("workspace " + (index + 1))
                        }
                    }
                }
            }
        }

        // CENTER THIRD
        Item {
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignVCenter
            implicitHeight: parent.height

            Text {
                id: clock
                anchors.centerIn: parent
                text: Qt.formatDateTime(new Date(), "ddd, dd MMM - HH:mm:ss")
                color: root.yellow

                font {
                    family: root.fontFamily
                    pixelSize: root.clockFontSize
                    bold: true
                }

                Timer {
                    interval: 1000
                    running: true
                    repeat: true
                    onTriggered: {
                        clock.text = Qt.formatDateTime(new Date(), "ddd, dd MMM - HH:mm:ss")
                    }
                }
            }
        }

        // RIGHT THIRD
        Item {
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignVCenter
            implicitHeight: parent.height

            RowLayout {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                spacing: 25

                Text {
                    id: wifiInfo
                    text: "WIFI: "
                    color: root.yellow

                    font {
                        family: root.fontFamily
                        pixelSize: root.fontSize
                        bold: true
                    }

                    Process {
                        id: wifiProcess
                        command: [
                            "sh",
                            "-c",
                            "nmcli -t -f active,ssid dev wifi | grep '^yes' | cut -d: -f2"
                        ]
                        running: true

                        stdout: StdioCollector {
                            onStreamFinished: {
                                const ssid = this.text.trim()
                                wifiInfo.text = "WIFI: " + (
                                    ssid.length > 0
                                    ? (ssid.length < 25 ? ssid : "Name too long")
                                    : "Disconnected"
                                )
                            }
                        }
                    }

                    Timer {
                        interval: 10000
                        running: true
                        repeat: true
                        onTriggered: wifiProcess.running = true
                    }

                    Component.onCompleted: wifiProcess.running = true
                }

                Text {
                    id: batteryInfo

                    property bool isCharging: UPower.displayDevice.state === UPowerDeviceState.Charging

                    text: "Battery: " +
                    String(Math.round(UPower.displayDevice.percentage * 100)).padStart(2, "0") + "%"

                    color: isCharging ? root.green : root.yellow

                    font {
                        family: root.fontFamily
                        pixelSize: root.fontSize
                        bold: true
                    }
                }
            }
        }
    }
}
