import QtQuick 2.6
import Sailfish.Silica 1.0

Dialog {
    id: dialog
    allowedOrientations: appWindow.allowedOrientations

    acceptDestination: Qt.resolvedUrl("DialogueScreen.qml")
    acceptDestinationAction: PageStackAction.Replace
    onAccepted: game.newGame(nameField.text)

    SceneBackground {
        anchors.fill: parent
        source: Qt.resolvedUrl("../assets/backgrounds/prologue_station.jpg")
        placeholderText: ""
        bottomShade: 0.9
    }

    Rectangle {
        anchors.fill: parent
        color: "black"
        opacity: 0.55
    }

    SilicaFlickable {
        anchors.fill: parent
        contentHeight: column.height

        Column {
            id: column
            width: parent.width
            spacing: Theme.paddingLarge

            DialogHeader {
                acceptText: "Начать"
                cancelText: "Назад"
            }

            Label {
                x: Theme.horizontalPageMargin
                width: parent.width - 2 * x
                wrapMode: Text.Wrap
                font.pixelSize: Theme.fontSizeExtraLarge
                font.family: Theme.fontFamilyHeading
                color: "#fff3d6"
                text: "Как зовут героя?"
            }

            Label {
                x: Theme.horizontalPageMargin
                width: parent.width - 2 * x
                wrapMode: Text.Wrap
                font.pixelSize: Theme.fontSizeSmall
                font.italic: true
                color: "#e8d3a0"
                text: "Возвращение в Омск начинается с записки дедушки."
            }

            TextField {
                id: nameField
                width: parent.width
                text: game.defaultPlayerName
                label: "Имя героя"
                placeholderText: "Имя героя"
                maximumLength: 24
                EnterKey.enabled: true
                EnterKey.iconSource: "image://theme/icon-m-enter-accept"
                EnterKey.onClicked: dialog.accept()
            }

            Label {
                visible: game.hasSave
                x: Theme.horizontalPageMargin
                width: parent.width - 2 * x
                wrapMode: Text.Wrap
                font.pixelSize: Theme.fontSizeSmall
                color: Theme.secondaryHighlightColor
                text: "Текущее сохранение будет заменено новой игрой."
            }
        }
    }
}
