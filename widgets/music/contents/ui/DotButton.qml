import QtQuick

Item {   // round button with a 7x7 dot-matrix symbol
    id: btn
    property var glyph: []
    property bool filled: false
    signal clicked()
    height: width
    opacity: enabled ? 1 : 0.3
    Rectangle { anchors.fill: parent; radius: width / 2; antialiasing: true; color: btn.filled ? (area.containsMouse ? "#ec2f37" : "#d71921") : area.containsMouse ? "#2a2a2a" : "#1a1a1a" }
    Grid {
        anchors.centerIn: parent; columns: 7; spacing: btn.width * 0.012
        Repeater {
            model: 49
            Rectangle { required property int index; width: btn.width * 0.06; height: width; radius: width / 2; color: "#f0f0f0"; opacity: (btn.glyph[Math.floor(index / 7)] || "")[index % 7] === "o" ? 1 : 0 }
        }
    }
    MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: btn.clicked() }
}
