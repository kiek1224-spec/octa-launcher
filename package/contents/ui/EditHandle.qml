import QtQuick
import QtQuick.Layouts

Item {
    id: handle
    required property Item container
    required property bool editing
    Layout.preferredWidth: 80
    Layout.preferredHeight: 80

    // Plasma explicitly shows the container after placement. Hide it again
    // after that step so desktop clicks pass through even on first login.
    function syncVisibility() {
        if (container) container.visible = editing
    }
    onContainerChanged: Qt.callLater(syncVisibility)
    onEditingChanged: Qt.callLater(syncVisibility)
    Component.onCompleted: Qt.callLater(syncVisibility)
    Connections {
        target: handle.container
        function onVisibleChanged() {
            if (!handle.editing && handle.container?.visible)
                Qt.callLater(handle.syncVisibility)
        }
    }
    Item {
        objectName: "editBadge"
        visible: handle.editing
        anchors.fill: parent
        Image {
            anchors.centerIn: parent
            width: 58
            height: 58
            source: Qt.resolvedUrl("../images/octa.svg")
            sourceSize: Qt.size(128,128)
            mipmap: true
        }
    }
}
