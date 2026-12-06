import QtQuick 2.6
import Sailfish.Silica 1.0

// Заставка при переходе в новую часть истории (пролог, локации, финал).
// Фон сцены остаётся виден сквозь затемнение; текст появляется по частям.
Item {
    id: root

    property bool shown: false
    property string title
    property string subtitle
    property bool playable: false
    signal dismissed()

    visible: opacity > 0
    opacity: shown ? 1 : 0
    Behavior on opacity { FadeAnimation { duration: 500 } }

    onShownChanged: if (shown) intro.restart()
    Component.onCompleted: if (shown) intro.restart()

    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#e6000000" }
            GradientStop { position: 0.5; color: "#a6000000" }
            GradientStop { position: 1.0; color: "#f0000000" }
        }
    }

    MouseArea {
        anchors.fill: parent
        enabled: root.shown
        onClicked: root.dismissed()
    }

    Column {
        id: content
        anchors.centerIn: parent
        width: parent.width - 4 * Theme.horizontalPageMargin
        spacing: Theme.paddingLarge

        Label {
            id: kicker
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            font.pixelSize: Theme.fontSizeExtraSmall
            font.letterSpacing: Theme.paddingSmall
            color: "#d9bf86"
            visible: root.playable
            text: "ЛОКАЦИЯ"
        }

        Label {
            id: titleLabel
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.Wrap
            font.pixelSize: Theme.fontSizeHuge
            font.family: Theme.fontFamilyHeading
            color: "#fff3d6"
            text: root.title
        }

        Ornament {
            id: ornament
            anchors.horizontalCenter: parent.horizontalCenter
            width: Math.min(parent.width * 0.7, Theme.itemSizeHuge * 3)
        }

        Label {
            id: subtitleLabel
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.Wrap
            font.pixelSize: Theme.fontSizeMedium
            font.italic: true
            color: "#e8dcc4"
            text: root.subtitle
        }
    }

    Label {
        id: hint
        anchors.horizontalCenter: parent.horizontalCenter
        width: parent.width - 2 * Theme.horizontalPageMargin
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.Wrap
        anchors.bottom: parent.bottom
        anchors.bottomMargin: Theme.itemSizeLarge
        font.pixelSize: Theme.fontSizeExtraSmall
        font.letterSpacing: 1
        color: "#b3ffffff"
        text: "Коснитесь экрана, чтобы продолжить"
    }

    // Заголовок, орнамент, подзаголовок и подсказка проявляются друг за другом.
    SequentialAnimation {
        id: intro
        PropertyAction { targets: [kicker, titleLabel, ornament, subtitleLabel, hint]; property: "opacity"; value: 0 }
        PropertyAction { target: ornament; property: "scale"; value: 0.4 }
        PauseAnimation { duration: 150 }
        NumberAnimation { target: kicker; property: "opacity"; to: 1; duration: 350 }
        NumberAnimation { target: titleLabel; property: "opacity"; to: 1; duration: 500 }
        ParallelAnimation {
            NumberAnimation { target: ornament; property: "opacity"; to: 1; duration: 450 }
            NumberAnimation { target: ornament; property: "scale"; to: 1; duration: 600; easing.type: Easing.OutBack }
        }
        NumberAnimation { target: subtitleLabel; property: "opacity"; to: 1; duration: 450 }
        PauseAnimation { duration: 300 }
        NumberAnimation { target: hint; property: "opacity"; to: 1; duration: 500 }
    }
}
