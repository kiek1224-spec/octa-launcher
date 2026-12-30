import QtQuick
import QtTest
import org.kde.kquickcontrolsaddons
import "../package/contents/ui"
Item {
    id: top
    width: 1100; height:780
    property string persisted:"[]"
    property string launched:""
    AppCatalog {id:cat;owner: top}
    Item {
        id: folderView; anchors.fill:parent
        property var view:grid
        property bool rubberBand:false
        property bool dragging:false
        property bool dragInProgressAnywhere:false
        property var editor:null
        property var dialog:null
        MouseEventListener {
            id: listener;anchors.fill:parent
            property int pressX:-1
            property var pressedItem:null
            function clearPressState(){pressX=-1}
            acceptedButtons:Qt.LeftButton|Qt.RightButton
            hoverEnabled:true
            onPressed: m=>{pressX=m.x}
            onReleased:clearPressState()
            Item {
                anchors.fill:parent;id:grid
                property Item contentItem:grid
                function safeItemAt(px,py){return px<80?{blank:false}:px<140?{blank:true}:null}
                MouseArea{anchors.fill:parent;acceptedButtons:Qt.LeftButton|Qt.RightButton}
            }
        }
    }
    DesktopHook {id:hook;folder:folderView;surface:menu;enabled:!menu.visible;delay:145;onInvoked: p=>menu.openAt(p.x,p.y)}
    OctaMenu {
        id: menu; anchors.fill:parent;apps:cat.entries;packed:top.persisted
        onStore:s=>top.persisted=s
        onLaunch:k=>{top.launched=k;menu.dismiss()}
    }
    TestCase{
        name:"Octa";when:windowShown
        function init(){menu.dismiss();top.persisted="[]";wait(80)}
        function test_input(){
            verify(hook.listener===listener)
            mouseClick(listener,200,200);wait(230);verify(!menu.visible)
            mousePress(listener,200,200);mouseMove(listener,248,180,30,Qt.LeftButton);wait(195);mouseRelease(listener,248,180);verify(!menu.visible)
            mousePress(listener,200,200,Qt.RightButton);wait(200);mouseRelease(listener,200,200,Qt.RightButton);verify(!menu.visible)
            mousePress(listener,40,250);wait(200);mouseRelease(listener,40,250);verify(!menu.visible)
            mousePress(listener,450,400);wait(225);mouseRelease(listener,450,400)
            verify(menu.visible);compare(menu.origin.x,450);compare(menu.origin.y,400)
            keyClick(Qt.Key_Escape);wait(30);verify(!menu.visible)
        }
        function test_manage(){
            tryVerify(()=>cat.entries.length>10)
            menu.openAt(500,320);wait(175)
            const wheel=findChild(top,"wheel")
            const zone=findChild(top,"segments")
            const sel=findChild(top,"appGrid")
            mouseClick(zone,176,176);verify(!menu.selecting);verify(menu.visible)
            for(let i=0;i<8;i++){
                const x=wheel.cx(i),y=wheel.cy(i);compare(wheel.at(x,y),i)
                mouseClick(zone,x,y);compare(menu.choosing,i)
                wait(25); mouseClick(sel,sel.cellWidth*(i%4+.5),sel.cellHeight*(Math.floor(i/4)+.5))
                tryCompare(menu,"choosing",-1)
                compare(menu.keys[i],cat.entries[i].key)
            }
            const x=wheel.cx(1),y=wheel.cy(1)
            mouseMove(zone,x,y);compare(menu.hot,1)
            mouseMove(zone,x+19,y-19);mouseClick(zone,x+19,y-19);compare(menu.keys[1],"")
            verify(!menu.selecting && menu.visible)
            mouseClick(zone,x,y)
            findChild(top,"search").text="FiReFoX";compare(menu.choices.length,1)
            keyClick(Qt.Key_Escape);wait(35);verify(!menu.selecting && menu.visible)
            mouseClick(findChild(top,"closeWheel"));verify(!menu.visible)
            menu.openAt(1089,770);wait(180);verify(wheel.x+wheel.width<=top.width && wheel.y+wheel.height<top.height-70)
            mouseClick(zone,wheel.cx(4),wheel.cy(4));compare(top.launched,cat.entries[4].key);verify(!menu.visible)
        }
    }
}
