import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.components as PlasmaComponents
import org.kde.plasma.plasmoid

PlasmoidItem {
    id: root

    property string fillLevel: "0%"
    property real progressValue: 0.0

    // Logic to fetch data from Bluesky Public API
    function fetchData() {
        var xhr = new XMLHttpRequest();
        var url = "https://public.api.bsky.app/xrpc/app.bsky.feed.getAuthorFeed?actor=iss-piss-tracker.bsky.social&limit=1";
        
        xhr.onreadystatechange = function() {
            if (xhr.readyState === XMLHttpRequest.DONE && xhr.status === 200) {
                try {
                    var response = JSON.parse(xhr.responseText);
                    var postText = response.feed[0].post.record.text;
                    var match = postText.match(/(\d+)%/);
                    if (match) {
                        fillLevel = match[0];
                        progressValue = parseInt(match[1]) / 100;
                    }
                } catch (e) {
                    console.error("Failed to parse ISS Piss Data");
                }
            }
        };
        xhr.open("GET", url);
        xhr.send();
    }

    // Update every 30 minutes
    Timer {
        interval: 1800000; running: true; repeat: true; triggeredOnStart: true
        onTriggered: fetchData()
    }

    // Panel Icon View
    compactRepresentation: PlasmaComponents.Label {
        text: fillLevel
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        font.bold: true
    }

    // Desktop/Popup View
    fullRepresentation: ColumnLayout {
        Layout.minimumWidth: Kirigami.Units.gridUnit * 10
        Layout.minimumHeight: Kirigami.Units.gridUnit * 6
        spacing: Kirigami.Units.smallSpacing

        Kirigami.Heading {
            text: "ISS Piss Tank"
            level: 3
            Layout.alignment: Qt.AlignCenter
        }

        PlasmaComponents.ProgressBar {
            value: progressValue
            Layout.fillWidth: true
        }

        PlasmaComponents.Label {
            text: fillLevel + " Full"
            font.pointSize: 16
            Layout.alignment: Qt.AlignCenter
        }
        
        PlasmaComponents.Label {
            text: "Source: @iss-piss-tracker"
            font.pointSize: 8
            opacity: 0.6
            Layout.alignment: Qt.AlignCenter
        }
    }
}