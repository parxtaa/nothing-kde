import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.private.mpris as Mpris
import org.kde.taskmanager as TaskManager

PlasmoidItem {
    id: root
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation
    Mpris.Mpris2Model { id: players }
    readonly property var player: players.currentPlayer
    readonly property bool playing: player ? player.playbackStatus === Mpris.PlaybackStatus.Playing : false
    readonly property real progress: player && player.length > 0 ? Math.max(0, Math.min(1, player.position / player.length)) : 0
    TaskManager.TasksModel { id: tasks; groupMode: TaskManager.TasksModel.GroupDisabled; filterByVirtualDesktop: false; filterByScreen: false; filterByActivity: false }
    Plasmoid.onActivated: openSource()
    function openSource() {   // go to whatever is playing
        if (!player) return
        if (player.canRaise) { player.Raise(); return }
        const title = (player.track || "").toLowerCase()
        let best = null, bestScore = 0
        for (let i = 0; i < tasks.count; ++i) {
            const idx = tasks.makeModelIndex(i)
            if (!tasks.data(idx, TaskManager.AbstractTasksModel.IsWindow)) continue
            const pid = tasks.data(idx, TaskManager.AbstractTasksModel.AppPid)
            if (pid !== player.instancePid && pid !== player.kdePid) continue
            const name = String(tasks.data(idx, Qt.DisplayRole) || "").toLowerCase()
            const score = title && name.includes(title) ? 2 : 1   // prefer the window showing this song
            if (score > bestScore) { best = idx; bestScore = score }
        }
        if (best) tasks.requestActivate(best)
    }
    Timer { interval: 1000; repeat: true; running: root.playing; onTriggered: if (root.player) root.player.updatePosition() }

    fullRepresentation: Item {
        id: holder
        Layout.minimumWidth: 280; Layout.minimumHeight: 76
        Layout.preferredWidth: 528; Layout.preferredHeight: 144
        Rectangle {
            id: pill
            anchors.centerIn: parent
            width: Math.min(holder.width, holder.height * 3.67); height: width / 3.67; radius: height / 2
            color: "#0d0d0d"; border.color: "#2a2a2a"; border.width: 1; antialiasing: true
            DotButton {
                id: play
                anchors { left: parent.left; leftMargin: pill.height * 0.17; verticalCenter: parent.verticalCenter }
                width: pill.height * 0.66; filled: true
                enabled: root.player ? (root.player.canPlay || root.player.canPause) : false
                glyph: root.playing ? [".......", ".oo.oo.", ".oo.oo.", ".oo.oo.", ".oo.oo.", ".oo.oo.", "......."] : ["..o....", "..oo...", "..ooo..", "..oooo.", "..ooo..", "..oo...", "..o...."]
                onClicked: root.player.PlayPause()
            }
            Row {
                id: skip
                anchors { right: parent.right; rightMargin: pill.height * 0.3; top: parent.top; topMargin: pill.height * 0.2 }
                spacing: pill.height * 0.07
                DotButton { width: pill.height * 0.29; enabled: root.player ? root.player.canGoPrevious : false; glyph: [".......", ".o...o.", ".o..oo.", ".o.ooo.", ".o..oo.", ".o...o.", "......."]; onClicked: root.player.Previous() }
                DotButton { width: pill.height * 0.29; enabled: root.player ? root.player.canGoNext : false; glyph: [".......", ".o...o.", ".oo..o.", ".ooo.o.", ".oo..o.", ".o...o.", "......."]; onClicked: root.player.Next() }
            }
            MouseArea {
                id: source
                anchors { left: play.right; right: skip.left; top: parent.top; bottom: bar.top; topMargin: pill.height * 0.1 }
                enabled: !!root.player; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                Accessible.role: Accessible.Button; Accessible.name: "Go to " + (root.player ? root.player.identity : "player")
                onClicked: root.openSource()
            }
            Column {
                anchors { left: play.right; leftMargin: pill.height * 0.17; right: skip.left; rightMargin: pill.height * 0.1; top: parent.top; topMargin: pill.height * 0.17 }
                Text {
                    width: parent.width; elide: Text.ElideRight; textFormat: Text.PlainText; maximumLineCount: 1
                    text: root.player && root.player.track ? root.player.track : "NOTHING PLAYING"
                    color: "#f0f0f0"; font.family: "Doto"; font.weight: Font.Black; font.pixelSize: pill.height * 0.17
                }
                Text {
                    width: parent.width; elide: Text.ElideRight; textFormat: Text.PlainText; maximumLineCount: 1
                    text: root.player ? (source.containsMouse ? "Open " + root.player.identity + " ›" : root.player.artist || root.player.identity || "") : "Play some music"
                    color: source.containsMouse ? "#ff5a5f" : "#a0a0a0"; font.family: "Doto"; font.weight: Font.Black; font.pixelSize: pill.height * 0.115
                }
            }
            Row {
                id: bar
                anchors { left: play.right; leftMargin: pill.height * 0.17; right: parent.right; rightMargin: pill.height * 0.36; bottom: parent.bottom; bottomMargin: pill.height * 0.22 }
                readonly property real dot: pill.height * 0.036
                spacing: (width - 36 * dot) / 35
                Repeater {
                    model: 36
                    Rectangle {
                        required property int index
                        readonly property int head: Math.min(35, Math.floor(root.progress * 36))
                        width: bar.dot; height: width; radius: width / 2; antialiasing: true
                        color: !root.player || index > head || root.progress === 0 ? "#2a2a2a" : index === head ? "#d71921" : "#f0f0f0"
                    }
                }
            }
        }
    }
}
