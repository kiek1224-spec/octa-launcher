import QtQuick
import QtTest
import "../package/contents/ui"

Item {
    width: 240; height: 240
    MouseArea {
        id: desktop
        anchors.fill: parent
        property int clicks: 0
        onClicked: clicks++
    }
    MouseArea {
        id: host
        width: 80; height: 64
        EditHandle {
            id: handle
            anchors.fill: parent
            container: null
            editing: false
        }
    }
    TestCase {
        name: "DesktopHandle"
        when: windowShown
        function test_placement() {
            const badge = findChild(host,"editBadge")
            verify(!badge.visible)
            handle.container = host
            host.visible = true
            tryCompare(host,"visible",false)
            host.visible = true
            verify(!badge.visible)
            tryCompare(host,"visible",false)
            mouseClick(desktop,30,30)
            compare(desktop.clicks,1)
            handle.editing = true
            tryCompare(badge,"visible",true)
            handle.editing = false
            verify(!badge.visible)
            tryCompare(host,"visible",false)
            mouseClick(desktop,30,30)
            compare(desktop.clicks,2)
        }
    }
}
