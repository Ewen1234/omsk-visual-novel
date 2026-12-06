import QtQuick 2.6
import Sailfish.Silica 1.0

// Варианты ответа. Тексты приходят из сценария; панель сообщает только индекс.
// Варианты нумеруются и появляются по очереди.
Column {
    id: root

    property var model: []
    signal chosen(int index)

    spacing: Theme.paddingMedium

    Repeater {
        model: root.model

        delegate: BackgroundItem {
            id: item
            width: root.width
            height: Math.max(choiceLabel.height, badge.height) + 2 * Theme.paddingLarge
            highlightedColor: "transparent"
            onClicked: root.chosen(index)

            // Поочерёдное появление при каждом показе панели.
            readonly property bool panelShown: root.visible
            onPanelShownChanged: if (panelShown) appear.restart()
            Component.onCompleted: if (panelShown) appear.restart()
            opacity: 0
            transform: Translate { id: slide }
            SequentialAnimation {
                id: appear
                PropertyAction { target: item; property: "opacity"; value: 0 }
                PropertyAction { target: slide; property: "x"; value: Theme.paddingLarge * 2 }
                PauseAnimation { duration: index * 110 }
                ParallelAnimation {
                    NumberAnimation { target: item; property: "opacity"; to: 1; duration: 320; easing.type: Easing.OutQuad }
                    NumberAnimation { target: slide; property: "x"; to: 0; duration: 380; easing.type: Easing.OutCubic }
                }
            }

            Rectangle {
                anchors.fill: parent
                radius: Theme.paddingMedium
                border.width: 2
                border.color: item.highlighted ? "#fff0c8" : "#a0d9bf86"
                gradient: Gradient {
                    GradientStop { position: 0.0; color: item.highlighted ? "#f0574220" : "#e81c2840" }
                    GradientStop { position: 1.0; color: item.highlighted ? "#f03a2a12" : "#e80e1424" }
                }
            }

            // Номер варианта.
            Rectangle {
                id: badge
                x: Theme.paddingLarge
                anchors.verticalCenter: parent.verticalCenter
                width: Theme.iconSizeSmallPlus
                height: width
                radius: width / 2
                color: item.highlighted ? "#fff0c8" : "#d9bf86"
                Label {
                    anchors.centerIn: parent
                    font.pixelSize: Theme.fontSizeSmall
                    font.bold: true
                    color: "#1a1408"
                    text: index + 1
                }
            }

            Label {
                id: choiceLabel
                anchors.verticalCenter: parent.verticalCenter
                anchors.left: badge.right
                anchors.leftMargin: Theme.paddingLarge
                anchors.right: parent.right
                anchors.rightMargin: Theme.paddingLarge
                wrapMode: Text.Wrap
                font.pixelSize: Theme.fontSizeMedium
                color: item.highlighted ? "#fff0c8" : "white"
                text: modelData
            }
        }
    }
}
