import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.kwindowsystem

PlasmoidItem {
    id: root
    readonly property bool peeking: KWindowSystem.showingDesktop
    function toggle() { KWindowSystem.showingDesktop = !KWindowSystem.showingDesktop }
    Plasmoid.onActivated: toggle()
    toolTipMainText: peeking ? "Bring windows back" : "Peek at Desktop"
    toolTipSubText: peeking ? "Return windows to where they were" : "Hide windows for a moment (Meta+D)"
    preferredRepresentation: fullRepresentation
    fullRepresentation: MouseArea {
        id: area
        Layout.minimumWidth: height; Layout.preferredWidth: height; Layout.maximumWidth: height
        hoverEnabled: true
        Accessible.role: Accessible.Button; Accessible.name: root.toolTipMainText
        onClicked: root.toggle()
        Rectangle {
            anchors.centerIn: parent
            width: Math.min(area.width, area.height) * 0.8; height: width; radius: width / 2
            color: "#2a2a2a"; visible: area.containsMouse
        }
        Rectangle {   // little screen outline
            id: screen
            anchors.centerIn: parent
            width: Math.round(Math.min(area.width, area.height) * 0.56); height: Math.round(width * 0.78); radius: 4
            color: "transparent"; border.color: "#f0f0f0"; border.width: 2
            Rectangle {   // white bar normally, red dot while peeking
                anchors.horizontalCenter: parent.horizontalCenter
                y: root.peeking ? (parent.height - height) / 2 : parent.height - height - 4
                width: root.peeking ? 6 : parent.width - 8; height: root.peeking ? 6 : 2; radius: height / 2
                color: root.peeking ? "#d71921" : "#f0f0f0"
            }
        }
    }
}
