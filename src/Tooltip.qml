import QtQuick 2.15
import QtQuick.Window 2.15

Rectangle {
    id: tooltipBox

    property Item target
    property string text
    property int size: 15
    property int delay: 500
    property int pad: size / 2.5
    property bool active: true
    property int maxWidth: Screen.width - 16

    onActiveChanged: {
        if (!active) {
            showTimer.stop()
            tooltipBox.visible = false
            tooltipBox.opacity = 0
        }
    }

    visible: false
    opacity: 0

    radius: 6
    color: conf.color.surface
    // border.color: conf.color.outline
    anchors.bottomMargin: 8
    anchors.bottom: parent.top

    implicitWidth: Math.min(tooltipText.implicitWidth + pad * 2, maxWidth)
    implicitHeight: tooltipText.implicitHeight + pad * 2

    function place() {
        var margin = 8;
        var parentX = parent ? parent.mapToItem(null, 0, 0).x : 0;
        var targetX = target ? target.mapToItem(null, 0, 0).x : parentX;
        var targetW = target ? target.width : (parent ? parent.width : 0);
        var centered = targetX + targetW / 2 - width / 2;
        var clamped = Math.max(margin, Math.min(centered, Screen.width - width - margin));
        x = clamped - parentX;
    }

    Behavior on opacity {
        NumberAnimation { duration: 120 }
    }

    Text {
        id: tooltipText
        anchors.centerIn: parent
        width: Math.min(implicitWidth, tooltipBox.maxWidth - tooltipBox.pad * 2)
        wrapMode: Text.WordWrap
        text: tooltipBox.text
        color: conf.color.on_background
        font.family: conf.font.primary
        font.weight: Font.DemiBold
        font.pixelSize: tooltipBox.size
    }

    Timer {
        id: showTimer
        interval: tooltipBox.delay
        repeat: false
        onTriggered: {
            tooltipBox.place()
            tooltipBox.visible = true
            tooltipBox.opacity = 1
        }
    }

    Connections {
        target: tooltipBox.target

        function onHoveredChanged() {
            if (tooltipBox.target.hovered && tooltipBox.active) {
                showTimer.restart()
            } else {
                showTimer.stop()
                tooltipBox.visible = false
                tooltipBox.opacity = 0
            }
        }
    }
}
