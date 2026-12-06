import QtQuick 2.6
import Sailfish.Silica 1.0

// Декоративный разделитель: тающая линия — ромб — тающая линия.
// (В Qt 5.6 нет горизонтальных градиентов, поэтому линии — повёрнутые прямоугольники.)
Item {
    id: root
    property color color: "#d9bf86"
    readonly property real _arm: Math.max(0, (width - diamond.width * 1.5) / 2 - Theme.paddingMedium)
    implicitWidth: Theme.itemSizeHuge * 2
    implicitHeight: Theme.paddingLarge

    Item {
        anchors.verticalCenter: parent.verticalCenter
        anchors.left: parent.left
        width: root._arm
        height: 2
        Rectangle {
            anchors.centerIn: parent
            width: parent.height
            height: parent.width
            rotation: 90
            gradient: Gradient {
                GradientStop { position: 0.0; color: root.color }
                GradientStop { position: 1.0; color: "transparent" }
            }
        }
    }

    Rectangle {
        id: diamond
        anchors.centerIn: parent
        width: Theme.paddingMedium
        height: width
        rotation: 45
        color: root.color
    }

    Item {
        anchors.verticalCenter: parent.verticalCenter
        anchors.right: parent.right
        width: root._arm
        height: 2
        Rectangle {
            anchors.centerIn: parent
            width: parent.height
            height: parent.width
            rotation: -90
            gradient: Gradient {
                GradientStop { position: 0.0; color: root.color }
                GradientStop { position: 1.0; color: "transparent" }
            }
        }
    }
}
