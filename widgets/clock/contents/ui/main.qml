import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore

PlasmoidItem {
    id: root
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation
    property date now: new Date()
    Timer { interval: 1000; running: true; repeat: true; triggeredOnStart: true; onTriggered: root.now = new Date() }

    fullRepresentation: Item {
        id: face
        Layout.minimumWidth: 120; Layout.minimumHeight: 120
        Layout.preferredWidth: 240; Layout.preferredHeight: 240
        readonly property real side: Math.min(width, height)
        Rectangle {
            id: dial
            anchors.centerIn: parent
            width: face.side; height: width; radius: width / 2
            color: "#0d0d0d"; border.color: "#2a2a2a"; border.width: 1
            antialiasing: true
            Repeater {   // ring of 60 dots, the red one marks the seconds
                model: 60
                Rectangle {
                    required property int index
                    readonly property bool current: index === root.now.getSeconds()
                    readonly property real a: index * Math.PI / 30
                    width: dial.width * (current ? 0.034 : index % 5 === 0 ? 0.018 : 0.011); height: width; radius: width / 2
                    x: dial.width / 2 + Math.sin(a) * dial.width * 0.445 - width / 2
                    y: dial.height / 2 - Math.cos(a) * dial.width * 0.445 - height / 2
                    color: current ? "#d71921" : index % 5 === 0 ? "#f0f0f0" : "#5a5a5a"
                    antialiasing: true
                }
            }
            Column {
                anchors.centerIn: parent
                spacing: dial.width * 0.01
                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: Qt.formatTime(root.now, "h:mm AP").split(" ")[0]
                    color: "#f0f0f0"
                    font.family: "Doto"; font.weight: Font.Black; font.pixelSize: dial.width * 0.25
                }
                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: Qt.formatDate(root.now, "ddd d MMM").toUpperCase()
                    color: "#a0a0a0"
                    font.family: "Doto"; font.weight: Font.Black; font.pixelSize: dial.width * 0.085
                }
                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: root.now.getHours() < 12 ? "AM" : "PM"
                    color: "#ff5a5f"
                    font.family: "Doto"; font.weight: Font.Black; font.pixelSize: dial.width * 0.085
                }
            }
        }
    }
}
