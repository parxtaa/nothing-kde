import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore

PlasmoidItem {
    id: root
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation
    toolTipMainText: Plasmoid.configuration.city
    toolTipSubText: updated ? "Updated " + Qt.formatTime(updated, "h:mm AP") + " · Weather data by Open-Meteo.com" : "Waiting for weather data"

    property var updated: null
    property bool stale: false
    property string temp: "--"
    property string range: ""
    property int code: -1
    property bool day: true
    readonly property string place: Plasmoid.configuration.latitude + "," + Plasmoid.configuration.longitude
    onPlaceChanged: { temp = "--"; range = ""; code = -1; updated = null; refresh() }

    readonly property var glyphs: ({
        sun:   ["o....o....o",".o.......o.","....ooo....","...ooooo...","o..ooooo..o","...ooooo...","....ooo....",".o.......o.","o....o....o"],
        moon:  ["....ooo....","..ooo......",".ooo.......",".ooo.......",".ooo.......",".oooo....o.","..oooooooo.","...oooooo..","....ooo...."],
        part:  [".......r...","....r.....r","......rrr..","...ooorrrr.","..ooooorrr.",".ooooooor..","ooooooooo..","ooooooooo..","..........."],
        cloud: ["...........","....ooo....","...ooooo...",".ooooooooo.","ooooooooooo","ooooooooooo",".ooooooooo.","...........","..........."],
        fog:   ["...........",".ooooooooo.","...........","ooooooooooo","...........",".ooooooooo.","...........","..ooooooo..","..........."],
        rain:  ["....ooo....","...ooooo...",".ooooooooo.","ooooooooooo",".ooooooooo.","...........","..r..r..r..",".r..r..r...","..........."],
        snow:  ["....ooo....","...ooooo...",".ooooooooo.","ooooooooooo",".ooooooooo.","...........","..o..o..o..","...........","...o..o...."],
        storm: ["....ooo....","...ooooo...",".ooooooooo.","ooooooooooo",".ooooooooo.",".....rr....","....rr.....",".....rr....","....r......"],
        none:  ["...........","...........","...........","...........","..o..o..o..","...........","...........","...........","..........."]
    })
    readonly property var look: {
        const c = code
        if (c < 0) return ["none", stale ? "OFFLINE" : "LOADING"]
        if (c === 0) return [day ? "sun" : "moon", "CLEAR"]
        if (c <= 2) return [day ? "part" : "moon", c === 1 ? "MOSTLY CLEAR" : "PARTLY CLOUDY"]
        if (c === 3) return ["cloud", "CLOUDY"]
        if (c <= 48) return ["fog", "FOG"]
        if (c <= 57) return ["rain", "DRIZZLE"]
        if (c <= 67) return ["rain", "RAIN"]
        if (c <= 77) return ["snow", "SNOW"]
        if (c <= 82) return ["rain", "SHOWERS"]
        if (c <= 86) return ["snow", "SNOW"]
        return ["storm", "STORM"]
    }

    function refresh() {
        const asked = place, x = new XMLHttpRequest()
        x.onreadystatechange = function() {
            if (x.readyState !== XMLHttpRequest.DONE || asked !== root.place) return
            try {
                if (x.status !== 200) throw x.status
                const d = JSON.parse(x.responseText)
                root.temp = Math.round(d.current.temperature_2m) + "°"
                root.code = d.current.weather_code
                root.day = d.current.is_day === 1
                root.range = "H " + Math.round(d.daily.temperature_2m_max[0]) + "°  L " + Math.round(d.daily.temperature_2m_min[0]) + "°"
                root.updated = new Date(); root.stale = false
            } catch (e) { root.stale = true }
            poll.interval = root.stale ? 60000 : 1800000; poll.restart()
        }
        x.open("GET", "https://api.open-meteo.com/v1/forecast?latitude=" + Plasmoid.configuration.latitude + "&longitude=" + Plasmoid.configuration.longitude
            + "&current=temperature_2m,weather_code,is_day&daily=temperature_2m_max,temperature_2m_min&timezone=auto&forecast_days=1")
        x.send()
    }
    Timer { id: poll; interval: 60000; running: true; onTriggered: root.refresh() }
    Component.onCompleted: refresh()

    fullRepresentation: Item {
        id: holder
        Layout.minimumWidth: 120; Layout.minimumHeight: 120
        Layout.preferredWidth: 240; Layout.preferredHeight: 240
        readonly property real side: Math.min(width, height)
        Rectangle {
            id: card
            anchors.centerIn: parent
            width: holder.side; height: width; radius: width * 0.2
            color: "#0d0d0d"; border.color: "#2a2a2a"; border.width: 1
            antialiasing: true
            readonly property real pad: width * 0.115
            Grid {
                anchors { right: parent.right; top: parent.top; rightMargin: card.pad; topMargin: card.pad }
                columns: 11; spacing: card.width * 0.008
                Repeater {
                    model: 99
                    Rectangle {
                        required property int index
                        readonly property string dot: root.glyphs[root.look[0]][Math.floor(index / 11)][index % 11]
                        width: card.width * 0.021; height: width; radius: width / 2
                        color: dot === "r" ? "#d71921" : dot === "o" ? "#f0f0f0" : "#1f1f1f"
                    }
                }
            }
            Text {
                anchors { left: parent.left; top: parent.top; leftMargin: card.pad; topMargin: card.pad }
                width: card.width * 0.42; elide: Text.ElideRight
                text: Plasmoid.configuration.city.toUpperCase()
                color: "#a0a0a0"
                font.family: "Doto"; font.weight: Font.Black; font.pixelSize: card.width * 0.075
            }
            Column {
                anchors { left: parent.left; bottom: parent.bottom; leftMargin: card.pad; bottomMargin: card.pad * 0.85 }
                width: card.width - 2 * card.pad
                Text {
                    text: root.temp
                    color: root.stale ? "#8c8c8c" : "#f0f0f0"
                    font.family: "Doto"; font.weight: Font.Black; font.pixelSize: card.width * 0.3
                }
                Text {
                    width: parent.width; elide: Text.ElideRight
                    text: root.look[1]
                    color: "#f0f0f0"
                    font.family: "Doto"; font.weight: Font.Black; font.pixelSize: card.width * 0.08
                }
                Text {
                    text: root.range
                    color: "#a0a0a0"
                    font.family: "Doto"; font.weight: Font.Black; font.pixelSize: card.width * 0.075
                }
            }
        }
    }
}
