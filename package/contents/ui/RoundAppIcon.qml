import QtQuick
import QtCore
import org.kde.kirigami as Kirigami

Item {
    id: badge
    required property var app
    readonly property string iconName: String(app?.icon ?? "")
    readonly property url artwork: {
        if (iconName === "computer") return Qt.resolvedUrl("../images/computer.svg")
        if (!/^[a-zA-Z0-9_.+-]+$/.test(iconName)) return ""
        return StandardPaths.locate(StandardPaths.GenericDataLocation,
            "icons/Tela-circle-blue-apps/scalable/apps/" + iconName + ".svg")
    }
    readonly property bool bitmap: iconName.startsWith("/") && /\.(png|webp|jpe?g)$/i.test(iconName)
    readonly property int diameter: Math.round(width*54/64)

    // Use the same circular artwork in the wheel and the picker, independently of KDE's theme.
    Image {
        id: themed
        anchors.fill: parent
        source: badge.artwork
        sourceSize: Qt.size(128,128)
        mipmap: true
        visible: status === Image.Ready
    }
    Rectangle {
        anchors.centerIn: parent
        visible: !!badge.app && !themed.visible
        width: badge.diameter; height: width; radius: width/2
        color: badge.bitmap ? "#ddebff" : "#5975b5"
        Kirigami.Icon {
            anchors.centerIn: parent
            width: Math.round(parent.width*.7); height: width
            source: badge.app?.icon ?? ""
            fallback: "application-x-executable"
            visible: !clipper.item?.paintedIcon
        }
        // Clip full-bleed custom icons locally. Never modify the original files.
        Loader {
            id: clipper
            anchors.centerIn: parent
            width: 128; height: 128
            scale: parent.width/width
            active: badge.bitmap
            sourceComponent: Canvas {
                id: cutout
                smooth: true
                property url file: "file://" + encodeURI(badge.iconName).replace(/#/g,"%23").replace(/\?/g,"%3F")
                property bool paintedIcon: false
                antialiasing: true
                onFileChanged: {
                    paintedIcon = false
                    if (available) loadImage(file)
                    requestPaint()
                }
                onAvailableChanged: if (available) loadImage(file)
                onImageLoaded: requestPaint()
                onPaint: {
                    const ctx=getContext("2d")
                    ctx.clearRect(0,0,128,128)
                    if (!isImageLoaded(file)) return
                    ctx.save()
                    ctx.beginPath()
                    ctx.arc(64,64,64,0,Math.PI*2)
                    ctx.clip()
                    ctx.drawImage(file,0,0,128,128)
                    ctx.restore()
                    paintedIcon = true
                }
            }
        }
    }
}
