import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as Controls
import org.kde.plasma.plasmoid
import org.kde.plasma.components as PlasmaComponents
import org.kde.plasma.plasma5support as Plasma5Support
import org.kde.kirigami as Kirigami

PlasmoidItem {
    id: root

    preferredRepresentation: compactRepresentation

    property bool isOn: false
    property int brightness: plasmoid.configuration.lastBrightness

    // Shell-Befehle ausführen
    Plasma5Support.DataSource {
        id: executable
        engine: "executable"
        connectedSources: []
        onNewData: (sourceName, data) => {
            disconnectSource(sourceName)
        }
    }

    function runCommand(cmd) {
        if (cmd && cmd.trim() !== "") {
            executable.connectSource(cmd)
        }
    }

    function shellyUrl(params) {
        return "http://" + plasmoid.configuration.shellyIp
               + "/" + plasmoid.configuration.shellyChannel
               + "?" + params
    }

    function turnOn() {
        isOn = true
        runCommand("wget -q -O- '" + shellyUrl("turn=on&brightness=" + brightness) + "'")
    }

    function turnOff() {
        isOn = false
        runCommand("wget -q -O- '" + shellyUrl("turn=off") + "'")
    }

    function setBrightness() {
        runCommand("wget -q -O- '" + shellyUrl("turn=" + (isOn ? "on" : "on") + "&brightness=" + brightness) + "'")
        isOn = true
        plasmoid.configuration.lastBrightness = brightness
    }

    // ── Kompaktansicht ────────────────────────────────────────────────────────
    compactRepresentation: PlasmaComponents.ToolButton {
        icon.name: root.isOn ? "light-on" : "light-off"
        text: root.isOn ? (root.brightness + "%") : "Aus"
        display: Controls.AbstractButton.TextBesideIcon
        onClicked: root.expanded = !root.expanded
    }

    // ── Popup ─────────────────────────────────────────────────────────────────
    fullRepresentation: Item {
        Layout.preferredWidth: Kirigami.Units.gridUnit * 10
        Layout.preferredHeight: Kirigami.Units.gridUnit * 20

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: Kirigami.Units.largeSpacing
            spacing: Kirigami.Units.largeSpacing

            // Titel
            PlasmaComponents.Label {
                Layout.alignment: Qt.AlignHCenter
                text: "Shelly Dimmer"
                font.bold: true
            }

            // Statusanzeige
            PlasmaComponents.Label {
                Layout.alignment: Qt.AlignHCenter
                text: root.isOn ? ("Ein – " + root.brightness + "%") : "Aus"
                opacity: 0.7
            }

            // Vertikaler Slider + Prozentwert nebeneinander
            RowLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: Kirigami.Units.smallSpacing

                // Prozentzahl links vom Slider
                PlasmaComponents.Label {
                    Layout.alignment: Qt.AlignVCenter
                    text: root.brightness + "%"
                    horizontalAlignment: Text.AlignRight
                    Layout.minimumWidth: Kirigami.Units.gridUnit * 2
                }

                // Vertikaler Slider
                Controls.Slider {
                    id: brightnessSlider
                    Layout.fillHeight: true
                    Layout.alignment: Qt.AlignHCenter
                    orientation: Qt.Vertical
                    from: 0
                    to: 100
                    stepSize: 1
                    value: root.brightness

                    onMoved: {
                        root.brightness = Math.round(value)
                    }
                }

                // Skala rechts vom Slider
                ColumnLayout {
                    Layout.fillHeight: true
                    Layout.alignment: Qt.AlignVCenter
                    spacing: 0

                    PlasmaComponents.Label { text: "100"; font.pointSize: Kirigami.Theme.smallFont.pointSize }
                    Item { Layout.fillHeight: true }
                    PlasmaComponents.Label { text: "75";  font.pointSize: Kirigami.Theme.smallFont.pointSize }
                    Item { Layout.fillHeight: true }
                    PlasmaComponents.Label { text: "50";  font.pointSize: Kirigami.Theme.smallFont.pointSize }
                    Item { Layout.fillHeight: true }
                    PlasmaComponents.Label { text: "25";  font.pointSize: Kirigami.Theme.smallFont.pointSize }
                    Item { Layout.fillHeight: true }
                    PlasmaComponents.Label { text: "0";   font.pointSize: Kirigami.Theme.smallFont.pointSize }
                }
            }

            // Set-Button
            PlasmaComponents.Button {
                Layout.fillWidth: true
                icon.name: "dialog-ok-apply"
                text: "Set  " + root.brightness + "%"
                onClicked: root.setBrightness()
            }

            // Trennlinie
            PlasmaComponents.MenuSeparator { Layout.fillWidth: true }

            // Ein / Aus Buttons
            RowLayout {
                Layout.fillWidth: true
                spacing: Kirigami.Units.smallSpacing

                PlasmaComponents.Button {
                    Layout.fillWidth: true
                    icon.name: "dialog-cancel"
                    text: "Aus"
                    highlighted: !root.isOn
                    onClicked: root.turnOff()
                }

                PlasmaComponents.Button {
                    Layout.fillWidth: true
                    icon.name: "light-on"
                    text: "Ein"
                    highlighted: root.isOn
                    onClicked: root.turnOn()
                }
            }
        }
    }
}
