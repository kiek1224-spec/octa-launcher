import QtQuick
import QtTest
import "../package/contents/ui"
Item {
    width:600; height:600
    OctaMenu {id:menu; anchors.fill:parent; apps:[]; packed:"[]"}
    RoundAppIcon {id:badge; width:64; height:64; app:({icon:"firefox"})}
    TestCase {
        name:"NewUser";when:windowShown
        function test_fresh(){
            compare(menu.addLabel,Qt.locale().name==="ko_KR"?"앱 추가":"Add app")
            compare(menu.keys.length,8)
            verify(menu.keys.every(x=>x===""))
            compare(String(badge.artwork),"")
            verify(badge.children[1].visible)
            menu.openAt(300,300);wait(160);verify(menu.visible)
            menu.activate(0);verify(menu.selecting);menu.back();menu.dismiss()
        }
    }
}
