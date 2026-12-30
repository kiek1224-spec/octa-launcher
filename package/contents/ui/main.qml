import QtQuick
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid

PlasmoidItem {
    id: root
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation
    readonly property bool editing: Plasmoid.containment.corona.editMode
    readonly property var desk: {
        for(let p=root.parent;p;p=p.parent)
            if (p.objectName==="folder" && p.isContainment && !p.inPanel) return p
        return null
    }
    readonly property var box: {
        for(let p=root.parent;p && p!==desk;p=p.parent)
            if (p.applet === root) return p
        return null
    }
    readonly property var folder: desk?.folderViewLayer?.view ?? null
    readonly property bool ready: !!desk && !!box && !!hook.listener
    fullRepresentation: EditHandle {
        container: root.box
        editing: root.editing
    }
    DesktopHook {
        id: hook
        folder: root.folder
        surface: menu
        enabled: root.ready && !root.editing && !menu.visible && !!root.desk?.visible
        delay: Plasmoid.configuration.holdMs
        onInvoked: p => menu.openAt(p.x,p.y)
    }
    AppCatalog { id: catalog; owner: root }
    OctaMenu {
        id: menu
        parent: root.desk ?? root
        anchors.fill: parent
        z: 10000
        apps: catalog.entries
        packed: Plasmoid.configuration.slotIds
        onStore: s => Plasmoid.configuration.slotIds=s
        onLaunch: key => { if (catalog.launch(key)) menu.dismiss(); else menu.failure() }
    }
    onEditingChanged: if(editing) menu.dismiss()
    onReadyChanged: if (!ready && menu) menu.dismiss()
}
