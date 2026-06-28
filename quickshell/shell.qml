import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Services.UPower
import QtQuick
import QtQuick.Layouts 


PanelWindow {
	id: root

	//theme colors
	property color colBg: "#bb1a1b26"
	property color colFg: "#a9b1d6"
	property color colNotUsedWS: "#444b6a"
	property color colUsedWS: "#7aa2f7"
	property color colActiveWS: "#0db9d7"
	property color yellow: "#e0af68"
	property string fontFamily: "JetBrainsMono Nerd Font"
	property int clockFontSize:16
	property int fontSize: 14
	property int panelWidth: 40


	anchors.top: true
	anchors.left: true
	anchors.bottom: true
	implicitWidth: root.panelWidth
	color: root.colBg

	ColumnLayout {
		
		anchors.fill: parent
		anchors.margins: 8

		//workspaces
		ColumnLayout {
			anchors.fill: parent
			anchors.margins: 8

			Repeater {
				model: 10

				Text {
					Layout.alignment: Qt.AlignHCenter

					property var ws: Hyprland.workspaces.values.find(w => w.id === index+1)
					property bool isActive: Hyprland.focusedWorkspace?.id === (index + 1)
					text: index===9? 0 : index + 1
					color: isActive ? root.colActiveWS : (ws ? root.colUsedWS : root.colNotUsedWS)
					font { pixelSize: root.fontSize; bold: true}

					MouseArea {
						anchors.fill: parent
						onClicked: Hyprland.dispatch("workspace " + (index+1))
					}

				}
			}

			Item {Layout.fillHeight: true}
		}

		Text {
			id: clock
			anchors.centerIn: parent
			text: Qt.formatDateTime(new Date(), "ddd, dd MMM - HH:mm:ss")
			color: root.yellow
			rotation: -90
			font { family: root.fontFamily; pixelSize: root.clockFontSize; bold: true}
			transformOrigin: Item.Center

			Timer {
				interval: 1000
				running: true
				repeat: true
				onTriggered: clock.text = Qt.formatDateTime(new Date(), "ddd, dd MMM - HH:mm:ss")

			}

		}

		Item { Layout.fillHeight: true}
		Item { Layout.preferredHeight: parent.height/1.5}

		ColumnLayout{
		// Item{
		// 	Layout.bottomMargin: 60
		// 	Layout.leftMargin: (root.panelWidth-root.fontSize)/2
  //
		//
			Rectangle {
				Layout.preferredWidth: root.panelWidth-root.fontSize
				Layout.bottomMargin: 80



				Process {
					id: wifiProcess
					command: [
						"sh",
						"-c",
						"nmcli -t -f active,ssid dev wifi | grep '^yes' | cut -d: -f2"
					]

					running: true

					stdout: StdioCollector {
						onStreamFinished: wifiInfo.text = "WIFI: " + (this.text.length>0?(this.text.length<25?this.text:"Name too long"):"Disconnected")

					}
				}

				Text {
					id: wifiInfo
					anchors.centerIn: parent
					text: "WIFI: "
					color: root.yellow
					rotation: -90
					transformOrigin: Item.Center
					font { family: root.fontFamily; pixelSize: root.fontSize; bold: true }
				}

				Timer {
					interval: 10000
					running: true
					repeat: true
					onTriggered: wifiProcess.running = true
				}

				Component.onCompleted: wifiProcess.running = true
			}

			Item {Layout.preferredHeight: 50}

			Text {
						id: batteryInfo
						Layout.fillHeight:true

						text:  String(Math.round(UPower.displayDevice.percentage*100)).padStart(2,"0")+"%"
						color: root.yellow
						font { family: root.fontFamily; pixelSize: root.fontSize; bold: true}
						//rotation: -90
						//transformOrigin: Item.Center

					Timer {
						interval: 30000
						running: true
						repeat: true
						onTriggered: batteryInfo.text = String(Math.round(UPower.displayDevice.percentage*100)).padStart(2,"0")+"%"

					}
					}

		}

	}
}
