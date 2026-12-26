import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.private.battery

PlasmoidItem {
    id: root
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation
    BatteryControlModel { id: battery }
    readonly property bool present: battery.hasCumulative
    readonly property int percent: present ? battery.percent : 0
    readonly property bool low: present && percent <= 20 && !battery.pluggedIn

    fullRepresentation: Item {
        id: face
        Layout.minimumWidth: 120; Layout.minimumHeight: 120
        Layout.preferredWidth: 240; Layout.preferredHeight: 240
        Rectangle {
            id: dial
            anchors.centerIn: parent
            width: Math.min(face.width, face.height); height: width; radius: width / 2
            color: "#0d0d0d"; border.color: "#2a2a2a"; border.width: 1; antialiasing: true
            Repeater {
                model: 50
                Rectangle {
                    required property int index
                    readonly property bool lit: index < Math.ceil(root.percent / 2)
                    readonly property real a: index * Math.PI / 25
                    width: dial.width * 0.028; height: width; radius: width / 2; antialiasing: true
                    x: dial.width / 2 + Math.sin(a) * dial.width * 0.435 - width / 2
                    y: dial.height / 2 - Math.cos(a) * dial.width * 0.435 - height / 2
                    color: !lit ? "#2a2a2a" : root.low ? "#d71921" : "#f0f0f0"
                }
            }
            Column {
                anchors.centerIn: parent
                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: root.present ? root.percent + "%" : "--"
                    color: root.low ? "#ff5a5f" : "#f0f0f0"
                    font.family: "Doto"; font.weight: Font.Black; font.pixelSize: dial.width * 0.25
                }
                Row {
                    anchors.horizontalCenter: parent.horizontalCenter
                    spacing: dial.width * 0.025
                    Rectangle { visible: battery.pluggedIn; width: dial.width * 0.034; height: width; radius: width / 2; color: "#d71921"; anchors.verticalCenter: parent.verticalCenter }
                    Text {
                        text: !root.present ? "NO BATTERY" : battery.pluggedIn ? "PLUGGED IN" : root.low ? "LOW" : "BATTERY"
                        color: "#a0a0a0"
                        font.family: "Doto"; font.weight: Font.Black; font.pixelSize: dial.width * 0.08
                    }
                }
            }
        }
    }
}
