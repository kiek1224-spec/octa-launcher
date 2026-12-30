import QtQuick
import QtQuick.Controls as Controls

FocusScope {
    id: ui
    objectName: "octaSurface"
    visible: false
    required property var apps
    required property string packed
    signal store(string json)
    signal launch(string key)
    property int choosing: -1
    property int hot: -1
    property int keyboardIndex: -1
    property point origin: Qt.point(0,0)
    property string message: ""
    readonly property var keys: {
        let a=[]
        try { a=JSON.parse(packed) } catch (e) {}
        return Array.from({length:8},(_,i)=>Array.isArray(a) && typeof a[i]==="string"?a[i]:"")
    }
    readonly property var slots: keys.map(k=>apps.find(app=>app.key===k)??null)
    readonly property var choices: {
        const query=search.text.trim().toLowerCase()
        return apps.filter(a=>!query || (a.name+" "+a.key).toLowerCase().includes(query))
    }
    readonly property int edge: Math.min(352,Math.floor(Math.min(width,height)-40))
    readonly property int bottomPad: height>=630?102:50
    readonly property color panel: "#f317253c"
    readonly property color line: "#637e9cb7"
    readonly property bool korean: Qt.locale().name.split("_")[0] === "ko"
    readonly property string fontName: Qt.application.font.family
    readonly property string addLabel: korean ? "앱 추가" : "Add app"
    readonly property bool selecting: choosing>=0
    function clamp(v,lo,hi) {return Math.max(lo,Math.min(v,hi))}
    function openAt(px,py) {
        if(width<300 || height<300)return
        choosing=-1;hot=-1;keyboardIndex=-1;message="";origin=Qt.point(px,py)
        visible=true; wheel.forceActiveFocus();appear.restart()
    }
    function dismiss() {
        if (!visible) return
        visible=false;choosing=-1;hot=-1;keyboardIndex=-1;message="";search.text=""
    }
    function back() {
        if(!selecting){dismiss();return}
        choosing=-1;hot=-1;keyboardIndex=-1;search.text="";wheel.forceActiveFocus()
    }
    function activate(i){
        if (i<0 || i>7) return
        if(slots[i]){launch(keys[i]);return}
        hot=-1;choosing=i;message="";search.text="";list.currentIndex=0;list.positionViewAtBeginning()
        search.forceActiveFocus()
    }
    function assign(app){
        if(!app || !selecting)return
        if(keys.includes(app.key)){notify(korean ? "이미 등록한 앱이에요" : "App already added");return}
        let a=keys.slice();a[choosing]=app.key;store(JSON.stringify(a))
        back()
    }
    function clearSlot(i){
        if(i<0 || i>7 || !keys[i])return
        let a=keys.slice();a[i]="";store(JSON.stringify(a));hot=-1;keyboardIndex=-1
    }
    function notify(text){message=text;fadeNote.restart()}
    function failure(){notify(korean ? "앱을 열 수 없습니다" : "Unable to launch app")}
    Timer {id: fadeNote;interval:1700;onTriggered:ui.message=""}
    Connections {
        target: ui.Window.window
        function onActiveChanged(){if (ui.visible && ui.Window.window && !ui.Window.window.active)ui.dismiss()}
    }
    Shortcut { sequence:"Escape"; enabled:ui.visible; onActivated:ui.back() }
    MouseArea {
        anchors.fill:parent
        acceptedButtons:Qt.AllButtons
        onPressed: mouse=>ui.dismiss()
        onWheel: wheel=>wheel.accepted=true
    }
    Item {
        id: wheel
        objectName:"wheel"
        width:ui.edge;height:width
        visible:!ui.selecting
        x:Math.round(ui.clamp(ui.origin.x-width/2,12,ui.width-width-12))
        y:Math.round(ui.clamp(ui.origin.y-height/2,12,ui.height-height-ui.bottomPad))
        readonly property real half:width/2
        readonly property real inner:half*.34
        readonly property real pitch:Math.PI/4
        function cx(i){return half+Math.cos((i+.5)*pitch-Math.PI/2)*half*.619}
        function cy(i){return half+Math.sin((i+.5)*pitch-Math.PI/2)*half*.619}
        function at(px,py) {
            const a=px-half,b=py-half, theta=(Math.atan2(b,a)+2.5*Math.PI)%(2*Math.PI)
            const n=Math.floor(theta/pitch)%8, dist=Math.hypot(a,b)*Math.cos(theta-(n+.5)*pitch)
            return dist<inner*Math.cos(pitch/2)||dist>(half-2)*Math.cos(pitch/2)?-1:n
        }
        function overDelete(i,px,py){return i>=0 && !!ui.keys[i] && Math.hypot(px-cx(i)-19,py-cy(i)+19)<13}
        NumberAnimation {id:appear;target:wheel;property:"scale";from:.93;to:1;duration:120;easing.type:Easing.OutCubic}
        Keys.onPressed: event=>{
            if(event.key>=Qt.Key_1 && event.key<=Qt.Key_8)ui.activate(event.key-Qt.Key_1)
            else if(event.key===Qt.Key_Left || event.key===Qt.Key_Up)ui.keyboardIndex=ui.keyboardIndex<0?7:(ui.keyboardIndex+7)%8
            else if(event.key===Qt.Key_Right || event.key===Qt.Key_Down || event.key===Qt.Key_Tab)ui.keyboardIndex=(ui.keyboardIndex+1)%8
            else if(event.key===Qt.Key_Return || event.key===Qt.Key_Space || event.key===Qt.Key_Enter)ui.activate(ui.keyboardIndex)
            else if(event.key===Qt.Key_Delete)ui.clearSlot(ui.keyboardIndex)
            else if(event.key===Qt.Key_Escape)ui.back()
            else return
            event.accepted=true
        }
        Canvas {
            id: face
            anchors.fill:parent
            property int lit: ui.keyboardIndex>=0?ui.keyboardIndex:ui.hot
            onLitChanged: requestPaint()
            onVisibleChanged: if(visible)requestPaint()
            onPaint:{
                const ctx=getContext("2d"),c=wheel.half,r=wheel.inner,t=wheel.pitch
                ctx.clearRect(0,0,width,height)
                for (let i=0;i<8;i++){
                    const a=i*t-Math.PI/2,b=a+t,ox=wheel.cx(i),oy=wheel.cy(i)
                    ctx.beginPath()
                    const pts=[[a,c-2],[b,c-2],[b,r],[a,r]]
                    for(let j=0;j<4;j++){
                        const p=pts[j],x=(c+Math.cos(p[0])*p[1])*.971+ox*.029,y=(c+Math.sin(p[0])*p[1])*.971+oy*.029
                        if(!j)ctx.moveTo(x,y);else ctx.lineTo(x,y)
                    }
                    ctx.closePath()
                    ctx.fillStyle=lit===i?"#245484":ui.panel;ctx.fill()
                    ctx.lineWidth=lit===i?1.8:1
                    ctx.strokeStyle=lit===i?"#92dfff":ui.line;ctx.stroke()
                }
            }
        }
        Repeater {
            model:8
            Item {
                id: tile
                required property int index
                readonly property var entry:ui.slots[index]
                readonly property bool active:face.lit===index
                width:Math.round(wheel.width*.156);height:width
                x:Math.round(wheel.cx(index)-width/2); y:Math.round(wheel.cy(index)-height/2)
                Accessible.role:Accessible.Button
                Accessible.name:entry?entry.name:(ui.korean ? (index+1)+"번 칸에 앱 추가" : "Add app to slot "+(index+1))
                Accessible.onPressAction:ui.activate(index)
                RoundAppIcon {
                    anchors.fill:parent
                    visible:!!tile.entry
                    app:tile.entry
                    scale:tile.active?1.06:1
                    Behavior on scale{NumberAnimation{duration:85}}
                }
                Item {
                    visible:!tile.entry
                    anchors.centerIn:parent
                    width:26;height:26
                    Rectangle {anchors.centerIn:parent; width:26;height:3;radius:1.5;color:tile.active?"white":"#c1dbef"}
                    Rectangle {anchors.centerIn:parent; width:3;height:26;radius:1.5;color:tile.active?"white":"#c1dbef"}
                }
                Rectangle {
                    visible:tile.active && !!ui.keys[tile.index]
                    width:24;height:24;radius:12
                    x:parent.width/2+19-12;y:parent.height/2-19-12
                    color:hit.removing?"#ff515f":"#d33951";border.color:"#eef6ff";border.width:1.4
                    Text {anchors.centerIn:parent;text:"×";color:"white";font.pixelSize:18;font.bold:true}
                }
            }
        }
        MouseArea {
            id:hit
            objectName:"segments"
            anchors.fill: parent; hoverEnabled:true; acceptedButtons:Qt.AllButtons
            property bool removing:false
            property int down:-1
            property bool downDelete:false
            cursorShape:ui.hot<0?Qt.ArrowCursor:Qt.PointingHandCursor
            function updateAt(px,py){
                const n=wheel.at(px,py)
                ui.keyboardIndex=-1;ui.hot=n;removing=wheel.overDelete(n,px,py)
            }
            onPositionChanged: mouse=>updateAt(mouse.x,mouse.y)
            onExited:{ui.hot=-1;removing=false}
            onPressed:mouse=>{updateAt(mouse.x,mouse.y);down=ui.hot;downDelete=removing}
            onClicked:mouse=>{
                if(mouse.button!==Qt.LeftButton){ui.dismiss();return}
                const n=wheel.at(mouse.x,mouse.y)
                if(n<0){
                    if(Math.hypot(mouse.x-wheel.half,mouse.y-wheel.half)>wheel.half*.5)ui.dismiss()
                    return
                }
                if(down!==n || downDelete!==wheel.overDelete(n,mouse.x,mouse.y))return
                if(downDelete)ui.clearSlot(n);else ui.activate(n)
            }
        }
        ExitButton{objectName:"closeWheel";anchors.top:parent.top;anchors.right:parent.right;onTapped:ui.dismiss()}
    }
    component ExitButton: Rectangle {
        id:exitButton
        signal tapped()
        width:38;height:38;radius:19
        color:exitMouse.containsMouse?"#435c7c":"#192b45"
        border.width:1;border.color:"#7690ac"
        Text {anchors.centerIn:parent;text:"×";font.pixelSize:24;color:"white"}
        Accessible.role:Accessible.Button
        Accessible.name:ui.korean ? "닫기" : "Close"
        Accessible.onPressAction:exitButton.tapped()
        MouseArea {id:exitMouse;anchors.fill:parent;hoverEnabled:true;cursorShape:Qt.PointingHandCursor;onClicked:exitButton.tapped()}
    }
    Rectangle {
        id:picker
        objectName:"picker"
        visible:ui.selecting
        width:Math.min(488,ui.width-32);height:Math.min(492,ui.height-ui.bottomPad-20)
        x:Math.round(ui.clamp(ui.origin.x-width/2,16,ui.width-width-16))
        y:Math.round(ui.clamp(ui.origin.y-height/2,12,ui.height-height-ui.bottomPad))
        radius:25;color:"#fc142239";border.color:"#7898b5"
        MouseArea{anchors.fill:parent;acceptedButtons:Qt.AllButtons}
        Text{x:24; y:17;color:"#f4f9ff";text:ui.addLabel;font.family:ui.fontName;font.pixelSize:20;font.weight:Font.DemiBold}
        ExitButton{x:parent.width-width-15;y:12;onTapped:ui.back()}
        Rectangle {
            x:18;y:61;width:parent.width-36;height:43;radius:14;color:"#20334f"
            border.color:search.activeFocus?"#71c2ff":"#445977"
            Text {anchors.fill:search;verticalAlignment:Text.AlignVCenter;visible:!search.text && !search.preeditText;text:ui.korean ? "앱 이름 검색" : "Search apps";color:"#afc1d7";font:search.font}
            TextInput {
                id:search;objectName:"search"
                anchors.fill:parent;anchors.leftMargin:15;anchors.rightMargin:15;clip:true
                verticalAlignment:TextInput.AlignVCenter
                font.family:ui.fontName;font.pixelSize:15;color:"#ffffff";selectionColor:"#476bb1";selectByMouse:true
                onTextChanged:{list.currentIndex=0;list.positionViewAtBeginning()}
                onAccepted:if(list.currentIndex>=0)ui.assign(ui.choices[list.currentIndex])
                Keys.onPressed: event=>{
                    const step=event.key===Qt.Key_Down?list.cols:event.key===Qt.Key_Up?-list.cols:event.key===Qt.Key_Left && !text?-1:event.key===Qt.Key_Right && !text?1:0
                    if(step){list.currentIndex=ui.clamp(list.currentIndex+step,0,list.count-1);event.accepted=true}
                    if(event.key===Qt.Key_Escape){ui.back();event.accepted=true}
                }
            }
        }
        GridView {
            id:list;objectName:"appGrid"
            anchors{fill:parent;topMargin:117;leftMargin:15;rightMargin:15;bottomMargin:15}
            clip:true;cellHeight:89
            readonly property int cols:width<360?3:4
            cellWidth:Math.floor((width-6)/cols)
            model:ui.choices
            boundsBehavior:Flickable.StopAtBounds
            Controls.ScrollBar.vertical: Controls.ScrollBar {policy:Controls.ScrollBar.AsNeeded}
            delegate:Item {
                id:choice
                required property var modelData
                required property int index
                readonly property bool taken:ui.keys.includes(modelData.key)
                width:list.cellWidth;height:list.cellHeight
                Accessible.role:Accessible.Button;Accessible.name:modelData.name
                Accessible.onPressAction:ui.assign(modelData)
                Rectangle {anchors.fill:parent;anchors.margins:3;radius:13;color:selectMouse.containsMouse?"#314c72":choice.index===list.currentIndex?"#253c5b":"transparent"}
                RoundAppIcon{anchors.horizontalCenter:parent.horizontalCenter;y:7;width:49;height:49;app:choice.modelData;opacity: choice.taken ? 0.55 : 1}
                Text {visible:choice.taken;x:parent.width/2+15;y:4;text:"✓";color:"#8cead5";font.bold:true;font.pixelSize:17}
                Text {
                    x:6;y:58;width:parent.width-12;horizontalAlignment:Text.AlignHCenter
                    font.family:ui.fontName;font.pixelSize:13;color:"#ecf5ff";elide:Text.ElideRight;text:choice.modelData.name;textFormat:Text.PlainText
                }
                MouseArea {
                    id:selectMouse;anchors.fill:parent;hoverEnabled:true;cursorShape:Qt.PointingHandCursor
                    onClicked:ui.assign(choice.modelData)
                    Controls.ToolTip.visible:containsMouse
                    Controls.ToolTip.delay:600
                    Controls.ToolTip.text:choice.modelData.name
                }
            }
        }
        Text {anchors.centerIn:parent;visible:list.count===0;text:ui.korean ? "검색 결과가 없습니다" : "No results";font.pixelSize:15;color:"#c8d6ed"}
    }
    Rectangle {
        readonly property string label:ui.message || (!ui.selecting && face.lit>=0 ? (ui.slots[face.lit]?.name ?? (ui.keys[face.lit] ? (ui.korean ? "다시 지정" : "Reassign") : ui.addLabel)) : "")
        visible:label.length>0
        anchors.horizontalCenter:ui.selecting?picker.horizontalCenter:wheel.horizontalCenter
        y:ui.selecting?picker.y+picker.height-46:Math.min(ui.height-ui.bottomPad-36,wheel.y+wheel.height+7)
        width:Math.min(caption.implicitWidth+26,wheel.width-4)
        height:33;radius:16;color:"#f2132035"
        Text{id:caption;anchors.centerIn:parent;width:parent.width-14;horizontalAlignment:Text.AlignHCenter;elide:Text.ElideRight;font.pixelSize:14;font.family:ui.fontName;color:"#f5fbff";text:parent.label;textFormat:Text.PlainText}
    }
}
