import QtQuick 2.6
import Sailfish.Silica 1.0

// Кнопка меню в стиле игры: полупрозрачная «пилюля» с золотистой каймой.
BackgroundItem {
    id: btn

    property alias text: label.text
    property bool primary: false

    width: Math.min(parent ? parent.width - 2 * Theme.horizontalPageMargin : 0, Theme.itemSizeHuge * 4)
    height: Theme.itemSizeMedium
    highlightedColor: "transparent"
    opacity: enabled ? 1 : 0.45

    Rectangle {
        anchors.fill: parent
        radius: height / 2
        border.width: btn.primary ? 3 : 2
        border.color: btn.highlighted ? "#fff0c8" : (btn.primary ? "#e0c88a" : "#80e8d9b0")
        gradient: Gradient {
            GradientStop {
                position: 0.0
                color: btn.highlighted ? "#e0a07a40" : (btn.primary ? "#d02a4468" : "#a0182234")
            }
            GradientStop {
                position: 1.0
                color: btn.highlighted ? "#e06a4a20" : (btn.primary ? "#d0142238" : "#a00c121e")
            }
        }
    }

    Label {
        id: label
        anchors.centerIn: parent
        width: parent.width - 2 * Theme.paddingLarge
        horizontalAlignment: Text.AlignHCenter
        truncationMode: TruncationMode.Fade
        font.pixelSize: Theme.fontSizeMedium
        font.letterSpacing: 1
        color: btn.primary ? "#fff3d6" : "#f0e6d0"
    }
}
