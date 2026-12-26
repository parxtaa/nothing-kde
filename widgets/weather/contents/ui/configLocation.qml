import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

KCM.SimpleKCM {
    id: page
    property string cfg_city
    property double cfg_latitude
    property double cfg_longitude
    property var results: []
    property string status: ""
    function search() {
        const x = new XMLHttpRequest(); status = "Searching…"; results = []
        x.onreadystatechange = function() {
            if (x.readyState !== XMLHttpRequest.DONE) return
            try { page.results = JSON.parse(x.responseText).results || []; page.status = page.results.length ? "Pick a place:" : "No match found" }
            catch (e) { page.status = "Could not search. Check your connection." }
        }
        x.open("GET", "https://geocoding-api.open-meteo.com/v1/search?count=6&name=" + encodeURIComponent(field.text)); x.send()
    }
    Kirigami.FormLayout {
        QQC2.Label { Kirigami.FormData.label: "Current:"; text: page.cfg_city }
        RowLayout {
            Kirigami.FormData.label: "Find a city:"
            QQC2.TextField { id: field; onAccepted: page.search() }
            QQC2.Button { text: "Search"; enabled: field.text.length > 1; onClicked: page.search() }
        }
        QQC2.Label { text: page.status; visible: text.length > 0 }
        Repeater {
            model: page.results
            QQC2.Button {
                required property var modelData
                text: [modelData.name, modelData.admin1, modelData.country].filter(Boolean).join(", ")
                onClicked: { page.cfg_city = modelData.name; page.cfg_latitude = Math.round(modelData.latitude * 100) / 100; page.cfg_longitude = Math.round(modelData.longitude * 100) / 100; page.status = "Selected. Press Apply." }
            }
        }
        QQC2.Label { text: "Weather data by Open-Meteo.com"; opacity: 0.6 }
    }
}
