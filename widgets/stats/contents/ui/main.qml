import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.ksysguard.sensors as Sensors

PlasmoidItem {
    id: root
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation
    fullRepresentation: Item {
        id: holder
        Layout.minimumWidth: 120; Layout.minimumHeight: 120
        Layout.preferredWidth: 240; Layout.preferredHeight: 240
        Rectangle {
            id: card
            anchors.centerIn: parent
            width: Math.min(holder.width, holder.height); height: width; radius: width * 0.2
            color: "#0d0d0d"; border.color: "#2a2a2a"; border.width: 1; antialiasing: true
            Column {
                anchors.centerIn: parent
                width: card.width * 0.77; spacing: card.width * 0.065
                Repeater {
                    model: [["CPU", "cpu/all/usage"], ["MEMORY", "memory/physical/usedPercent"], ["DISK", "disk/all/usedPercent"]]
                    Column {
                        id: row
                        required property var modelData
                        readonly property real value: { const v = Number(sensor.value); return isFinite(v) ? Math.max(0, Math.min(100, v)) : 0 }
                        width: parent.width; spacing: card.width * 0.025
                        Sensors.Sensor { id: sensor; sensorId: row.modelData[1]; updateRateLimit: 2000 }
                        Item {
                            width: parent.width; height: label.height
                            Text { id: label; text: row.modelData[0]; color: "#a0a0a0"; font.family: "Doto"; font.weight: Font.Black; font.pixelSize: card.width * 0.085 }
                            Text { anchors.right: parent.right; text: Math.round(row.value) + "%"; color: row.value > 90 ? "#ff5a5f" : "#f0f0f0"; font.family: "Doto"; font.weight: Font.Black; font.pixelSize: card.width * 0.085 }
                        }
                        Row {
                            spacing: (parent.width - 20 * card.width * 0.026) / 19
                            Repeater {
                                model: 20
                                Rectangle {
                                    required property int index
                                    width: card.width * 0.026; height: width; radius: width / 2; antialiasing: true
                                    color: index >= Math.ceil(row.value / 5) ? "#2a2a2a" : row.value > 90 ? "#d71921" : "#f0f0f0"
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
