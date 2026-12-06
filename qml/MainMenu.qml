import QtQuick 2.6
import Sailfish.Silica 1.0

Page {
    id: page
    allowedOrientations: appWindow.allowedOrientations

    readonly property bool wide: width > height
    // Невысокий экран (или окно на ПК): плотнее раскладка, чтобы все кнопки помещались.
    readonly property bool compact: wide || height < Theme.itemSizeMedium * 9

    onStatusChanged: {
        if (status === PageStatus.Active)
            appWindow.inGame = false
    }

    SceneBackground {
        anchors.fill: parent
        source: Qt.resolvedUrl("../assets/backgrounds/menu_background.jpg")
        placeholderText: ""
        bottomShade: 0.9
    }

    // Общее притемнение, чтобы заголовок читался на любом кадре.
    Rectangle {
        anchors.fill: parent
        color: "#000000"
        opacity: 0.25
    }

    SilicaFlickable {
        anchors.fill: parent
        contentHeight: Math.max(height, column.height + 2 * Theme.paddingLarge)

        Column {
            id: column
            width: parent.width
            spacing: page.compact ? Theme.paddingMedium : Theme.paddingLarge
            y: Math.max(Theme.paddingLarge * 2, (page.height - height) / 2)

            // Появление заголовка и кнопок при открытии меню.
            opacity: 0
            Component.onCompleted: intro.start()
            ParallelAnimation {
                id: intro
                NumberAnimation { target: column; property: "opacity"; from: 0; to: 1; duration: 900; easing.type: Easing.OutQuad }
                NumberAnimation { target: shift; property: "y"; from: Theme.paddingLarge * 2; to: 0; duration: 900; easing.type: Easing.OutCubic }
            }
            transform: Translate { id: shift }

            Label {
                x: Theme.horizontalPageMargin
                width: parent.width - 2 * x
                horizontalAlignment: Text.AlignHCenter
                font.pixelSize: page.compact ? Theme.fontSizeHuge : Theme.fontSizeHuge * 1.35
                font.family: Theme.fontFamilyHeading
                font.letterSpacing: Theme.paddingSmall * 1.5
                color: "#fff6e3"
                text: "ОМСК"
            }

            Ornament {
                anchors.horizontalCenter: parent.horizontalCenter
                width: Math.min(parent.width * 0.6, Theme.itemSizeHuge * 3)
            }

            Label {
                x: Theme.horizontalPageMargin
                width: parent.width - 2 * x
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.Wrap
                font.pixelSize: Theme.fontSizeLarge
                font.italic: true
                color: "#e8d3a0"
                text: "Город между строк"
            }

            Item { width: 1; height: page.compact ? Theme.paddingSmall : Theme.paddingLarge * 3 }

            Label {
                visible: !game.storyLoaded
                x: Theme.horizontalPageMargin
                width: parent.width - 2 * x
                wrapMode: Text.Wrap
                horizontalAlignment: Text.AlignHCenter
                color: "#ff8080"
                text: game.storyError !== "" ? game.storyError : "Сценарий не загружен"
            }

            MenuButton {
                height: page.compact ? Theme.itemSizeSmall : Theme.itemSizeMedium
                anchors.horizontalCenter: parent.horizontalCenter
                visible: game.hasSave && game.storyLoaded
                primary: true
                text: "Продолжить"
                onClicked: {
                    if (game.continueGame())
                        pageStack.push(Qt.resolvedUrl("DialogueScreen.qml"))
                    else
                        errorLabel.text = "Не удалось загрузить сохранение"
                }
            }

            MenuButton {
                height: page.compact ? Theme.itemSizeSmall : Theme.itemSizeMedium
                anchors.horizontalCenter: parent.horizontalCenter
                enabled: game.storyLoaded
                primary: !game.hasSave
                text: "Новая игра"
                onClicked: pageStack.push(Qt.resolvedUrl("NameDialog.qml"))
            }

            MenuButton {
                height: page.compact ? Theme.itemSizeSmall : Theme.itemSizeMedium
                anchors.horizontalCenter: parent.horizontalCenter
                text: "Настройки"
                onClicked: pageStack.push(Qt.resolvedUrl("SettingsPage.qml"))
            }

            MenuButton {
                height: page.compact ? Theme.itemSizeSmall : Theme.itemSizeMedium
                anchors.horizontalCenter: parent.horizontalCenter
                text: "Выход"
                onClicked: Qt.quit()
            }

            Label {
                id: errorLabel
                x: Theme.horizontalPageMargin
                width: parent.width - 2 * x
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.Wrap
                color: "#ff8080"
                visible: text !== ""
            }
        }

        Label {
            visible: !page.compact
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: Theme.paddingLarge * 1.5
            font.pixelSize: Theme.fontSizeExtraSmall
            font.letterSpacing: 2
            color: "#99e8d9b0"
            text: "ВИЗУАЛЬНАЯ НОВЕЛЛА"
        }
    }
}
