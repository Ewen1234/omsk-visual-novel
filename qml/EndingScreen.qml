import QtQuick 2.6
import Sailfish.Silica 1.0

// Титры. Партия завершена — сохранение удаляется, «Продолжить» в меню исчезает.
Page {
    id: page

    allowedOrientations: appWindow.allowedOrientations
    backNavigation: false

    Component.onCompleted: {
        appWindow.inGame = true
        game.finishGame()
    }

    function toMenu() {
        pageStack.replaceAbove(null, Qt.resolvedUrl("MainMenu.qml"))
    }

    SceneBackground {
        anchors.fill: parent
        source: Qt.resolvedUrl("../assets/backgrounds/irtysh_evening.jpg")
        placeholderText: ""
        bottomShade: 0.6
    }

    Rectangle {
        anchors.fill: parent
        color: "black"
        opacity: 0.72
    }

    Item {
        id: viewport
        anchors.fill: parent
        clip: true

        Column {
            id: credits
            width: parent.width
            spacing: Theme.paddingLarge
            y: viewport.height

            Label {
                x: Theme.horizontalPageMargin
                width: parent.width - 2 * x
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.Wrap
                font.pixelSize: Theme.fontSizeHuge
                font.family: Theme.fontFamilyHeading
                color: "#fff3d6"
                text: game.gameTitle
            }

            Ornament {
                anchors.horizontalCenter: parent.horizontalCenter
                width: Math.min(parent.width * 0.6, Theme.itemSizeHuge * 3)
            }

            Item { width: 1; height: Theme.paddingLarge }

            Repeater {
                model: game.credits
                Label {
                    x: Theme.horizontalPageMargin
                    width: credits.width - 2 * x
                    horizontalAlignment: Text.AlignHCenter
                    wrapMode: Text.Wrap
                    font.pixelSize: modelData.indexOf("—") === 0 ? Theme.fontSizeSmall : Theme.fontSizeMedium
                    color: modelData.indexOf("—") === 0 ? "#c8ffffff" : "#e8d3a0"
                    text: modelData
                }
            }

            Item { width: 1; height: Theme.paddingLarge * 3 }

            Label {
                x: Theme.horizontalPageMargin
                width: parent.width - 2 * x
                horizontalAlignment: Text.AlignHCenter
                font.pixelSize: Theme.fontSizeLarge
                font.family: Theme.fontFamilyHeading
                font.letterSpacing: Theme.paddingSmall
                color: "#d9bf86"
                text: "КОНЕЦ"
            }
        }

        NumberAnimation {
            id: scroll
            target: credits
            property: "y"
            from: viewport.height
            to: Math.min(Theme.paddingLarge * 4, viewport.height - credits.height - menuButton.height - Theme.paddingLarge * 4)
            duration: Math.max(8000, (viewport.height + credits.height) * 12)
            running: true
        }

        // Титры проявляются снизу и тают вверху.
        Rectangle {
            anchors { left: parent.left; right: parent.right; top: parent.top }
            height: Theme.itemSizeLarge * 1.5
            gradient: Gradient {
                GradientStop { position: 0.0; color: "#ff000000" }
                GradientStop { position: 1.0; color: "#00000000" }
            }
        }
        Rectangle {
            anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
            height: Theme.itemSizeLarge
            gradient: Gradient {
                GradientStop { position: 0.0; color: "#00000000" }
                GradientStop { position: 1.0; color: "#ff000000" }
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        onClicked: {
            if (scroll.running)
                scroll.complete()
        }
    }

    MenuButton {
        id: menuButton
        primary: true
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: Theme.paddingLarge * 2
        opacity: scroll.running ? 0 : 1
        enabled: !scroll.running
        Behavior on opacity { FadeAnimation {} }
        text: "В главное меню"
        onClicked: page.toMenu()
    }
}
