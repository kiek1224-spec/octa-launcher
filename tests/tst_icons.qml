import QtQuick
import QtTest
import QtCore
import "../package/contents/ui"
Item {
    width: 256; height: 256
    RoundAppIcon { id: icon; width:64; height:64; app:({icon:"computer"}) }
    Image { id: logo; x: 72; width:64; height:64; source:"../package/contents/images/octa.svg" }
    TestCase {
        name: "Icons"; when: windowShown
        function test_artwork() {
            tryCompare(logo,"status",Image.Ready)
            verify(String(icon.artwork).endsWith("images/computer.svg"))
            icon.app={icon:"../../untrusted"}
            compare(String(icon.artwork),"")
            for(const name of ["chatgpt","com.brave.Browser","firefox","com.valvesoftware.Steam","utilities-system-monitor"]) {
                icon.app={icon:name}
                if (String(StandardPaths.locate(StandardPaths.GenericDataLocation,"icons/Tela-circle-blue-apps/scalable/apps/"+name+".svg"))) {
                    tryCompare(icon.children[0],"status",Image.Ready)
                    verify(String(icon.artwork).endsWith(name+".svg"))
                }
            }
            icon.app={icon:"application-x-executable-unknown"}
            verify(icon.children[1].visible)
            icon.app=null
        }
    }
}
