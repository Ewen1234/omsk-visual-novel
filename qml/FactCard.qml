import QtQuick 2.6
import Sailfish.Silica 1.0

// Справочная карточка: документальные сведения, отделённые от художественных реплик.
Item {
    id: root

    property bool shown: false
    property string title
    property string body
    property string sourceText
    signal closed()

    visible: opacity > 0
    opacity: shown ? 1 : 0
    Behavior on opacity { FadeAnimation { duration: 250 } }

    Rectangle {
        anchors.fill: parent
        color: "#b3000000"
    }

    MouseArea {
        anchors.fill: parent
        enabled: root.shown
        onClicked: root.closed()
    }

    Rectangle {
        id: card
        anchors.centerIn: parent
        width: Math.min(parent.width - 2 * Theme.horizontalPageMargin, Theme.itemSizeHuge * 7)
        height: Math.min(parent.height - 4 * Theme.paddingLarge, content.height + 2 * Theme.paddingLarge)
        radius: Theme.paddingMedium
        border.color: "#9c8450"
        border.width: 2
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#fbf5e6" }
            GradientStop { position: 1.0; color: "#eee0bf" }
        }
        // Карточка «всплывает» при открытии.
        scale: root.shown ? 1 : 0.92
        Behavior on scale { NumberAnimation { duration: 260; easing.type: Easing.OutBack } }

        // Поглощаем нажатия на самой карточке.
        MouseArea { anchors.fill: parent }

        SilicaFlickable {
            anchors.fill: parent
            anchors.margins: Theme.paddingLarge
            contentHeight: content.height
            clip: true

            Column {
                id: content
                width: parent.width
                spacing: Theme.paddingMedium

                Label {
                    width: parent.width
                    font.pixelSize: Theme.fontSizeExtraSmall
                    font.letterSpacing: 2
                    font.bold: true
                    color: "#8a6630"
                    text: "ⓘ  СПРАВКА"
                }

                Label {
                    width: parent.width
                    wrapMode: Text.Wrap
                    font.pixelSize: Theme.fontSizeLarge
                    font.bold: true
                    color: "#2d2416"
                    text: root.title
                }

                Ornament {
                    width: Math.min(parent.width, Theme.itemSizeHuge * 2.5)
                    anchors.horizontalCenter: parent.horizontalCenter
                    color: "#b39b6a"
                }

                Label {
                    width: parent.width
                    wrapMode: Text.Wrap
                    font.pixelSize: Theme.fontSizeSmall
                    color: "#2d2416"
                    text: root.body
                }

                Label {
                    visible: root.sourceText !== ""
                    width: parent.width
                    wrapMode: Text.Wrap
                    font.pixelSize: Theme.fontSizeTiny
                    font.italic: true
                    color: "#6b5a3a"
                    text: "Источник: " + root.sourceText
                }

                BackgroundItem {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: closeLabel.width + 4 * Theme.paddingLarge
                    height: Theme.itemSizeSmall
                    onClicked: root.closed()
                    Rectangle {
                        anchors.fill: parent
                        radius: Theme.paddingSmall
                        color: parent.highlighted ? "#5a4320" : "#7a6438"
                    }
                    Label {
                        id: closeLabel
                        anchors.centerIn: parent
                        color: "#fdf8ec"
                        text: "Закрыть"
                    }
                }
            }
        }
    }
}
