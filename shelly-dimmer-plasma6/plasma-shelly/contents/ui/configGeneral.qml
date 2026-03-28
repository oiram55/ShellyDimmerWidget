import QtQuick
import QtQuick.Controls as Controls
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

Kirigami.ScrollablePage {
    id: page

    property string cfg_shellyIp
    property string cfg_shellyChannel

    Kirigami.FormLayout {
        anchors.fill: parent

        Controls.TextField {
            Kirigami.FormData.label: "Shelly IP-Adresse:"
            placeholderText: "192.168.55.20"
            text: cfg_shellyIp
            onEditingFinished: cfg_shellyIp = text
        }

        Controls.TextField {
            Kirigami.FormData.label: "Kanal:"
            placeholderText: "light/0"
            text: cfg_shellyChannel
            onEditingFinished: cfg_shellyChannel = text
        }

        Kirigami.InlineMessage {
            Layout.fillWidth: true
            Kirigami.FormData.isSection: true
            type: Kirigami.MessageType.Information
            text: "Befehl: wget -q -O- 'http://[IP]/[Kanal]?turn=on&brightness=[%]'"
            visible: true
        }
    }
}
