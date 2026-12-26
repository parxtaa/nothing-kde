import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid

PlasmoidItem {
    id: root
    property date now: new Date()
    property int offset: 0   // months away from the current one
    readonly property date month: new Date(now.getFullYear(), now.getMonth() + offset, 1)
    readonly property int firstDay: Qt.locale().firstDayOfWeek % 7
    Timer { interval: 1000; running: true; repeat: true; onTriggered: { const d = new Date(); if (d.getMinutes() !== root.now.getMinutes() || d.getDate() !== root.now.getDate() || Math.abs(d - root.now) > 60000) root.now = d } }
    onExpandedChanged: () => { if (root.expanded) root.offset = 0 }
    Plasmoid.constraintHints: Plasmoid.CanFillArea
    toolTipMainText: Qt.formatTime(now, "h:mm AP")
    toolTipSubText: Qt.formatDate(now, "dddd, d MMMM yyyy")

    compactRepresentation: MouseArea {
        Layout.minimumWidth: label.implicitWidth + 16; Layout.preferredWidth: Layout.minimumWidth; Layout.maximumWidth: Layout.minimumWidth
        Accessible.role: Accessible.Button; Accessible.name: root.toolTipMainText + ", " + root.toolTipSubText
        onClicked: root.expanded = !root.expanded
        Text {
            id: label
            anchors.centerIn: parent
            text: Qt.formatDate(root.now, "ddd d MMM") + "  " + Qt.formatTime(root.now, "h:mm AP")
            color: "#f0f0f0"; renderType: Text.QtRendering
            font.family: "Doto"; font.weight: Font.Black; font.pixelSize: 15
        }
    }

    fullRepresentation: Item {
        id: cal
        readonly property int cell: 34
        Layout.minimumWidth: 7 * cell + 24; Layout.maximumWidth: Layout.minimumWidth; Layout.preferredWidth: Layout.minimumWidth
        Layout.minimumHeight: 7 * cell + 56; Layout.maximumHeight: Layout.minimumHeight; Layout.preferredHeight: Layout.minimumHeight
        component Arrow: MouseArea {
            property alias symbol: t.text
            width: 28; height: 28; hoverEnabled: true
            Rectangle { anchors.fill: parent; radius: 14; color: "#2a2a2a"; visible: parent.containsMouse }
            Text { id: t; anchors.centerIn: parent; color: "#f0f0f0"; font.family: "Inter"; font.pixelSize: 18 }
        }
        WheelHandler { onWheel: e => root.offset += e.angleDelta.y > 0 ? -1 : 1 }
        Item {
            id: head
            x: 12; y: 6; width: 7 * cal.cell; height: 32
            MouseArea {
                anchors { left: parent.left; leftMargin: 8; verticalCenter: parent.verticalCenter }
                width: title.implicitWidth; height: 28; onClicked: root.offset = 0
                Text { id: title; anchors.verticalCenter: parent.verticalCenter; text: Qt.formatDate(root.month, "MMMM yyyy").toUpperCase(); color: "#f0f0f0"; font.family: "Doto"; font.weight: Font.Black; font.pixelSize: 16 }
            }
            Arrow { anchors { right: next.left; verticalCenter: parent.verticalCenter } symbol: "‹"; onClicked: root.offset-- }
            Arrow { id: next; anchors { right: parent.right; verticalCenter: parent.verticalCenter } symbol: "›"; onClicked: root.offset++ }
        }
        Grid {
            anchors { top: head.bottom; topMargin: 6; left: head.left }
            columns: 7
            Repeater {
                model: 7
                Item { required property int index; width: cal.cell; height: cal.cell - 6
                    Text { anchors.centerIn: parent; text: Qt.locale().dayName((root.firstDay + parent.index) % 7, Locale.NarrowFormat); color: "#8c8c8c"; font.family: "Doto"; font.weight: Font.Black; font.pixelSize: 13 } }
            }
            Repeater {
                model: 42
                Item {
                    id: slot
                    required property int index
                    readonly property date day: new Date(root.month.getFullYear(), root.month.getMonth(), 1 - (root.month.getDay() - root.firstDay + 7) % 7 + index)
                    readonly property bool inMonth: day.getMonth() === root.month.getMonth()
                    readonly property bool today: day.toDateString() === root.now.toDateString()
                    width: cal.cell; height: cal.cell
                    Rectangle { anchors.centerIn: parent; width: 28; height: 28; radius: 14; color: "#d71921"; visible: slot.today }
                    Text { anchors.centerIn: parent; text: slot.day.getDate(); color: slot.today ? "#ffffff" : slot.inMonth ? "#e0e0e0" : "#4a4a4a"; font.family: "Inter"; font.weight: slot.today ? Font.DemiBold : Font.Normal; font.pixelSize: 13 }
                }
            }
        }
    }
}
