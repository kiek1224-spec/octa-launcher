import QtQuick
import org.kde.plasma.private.kicker as Kicker

QtObject {
    id: catalog
    required property var owner
    property var entries: []
    property var source: null
    property Kicker.RootModel allApps: Kicker.RootModel {
        appletInterface: catalog.owner
        autoPopulate: true
        showAllApps: true
        showRecentApps: false
        showRecentFolders: false
        showRecentDocs: false
        showPowerSession: false
        showFavoritesPlaceholder: false
        showAllAppsCategorized: false
        showSeparators: false
        onRefreshed: { catalog.source = count ? modelForRow(0) : null; Qt.callLater(catalog.rebuild) }
    }
    property Instantiator rows: Instantiator {
        model: catalog.source
        delegate: QtObject {
            required property int index
            required property string favoriteId
            required property string display
            required property var decoration
        }
        onCountChanged: Qt.callLater(catalog.rebuild)
    }
    function rebuild() {
        if (!rows || !source) { entries=[]; return }
        let a=[]
        for (let i=0;i<rows.count;i++) {
            const obj=rows.objectAt(i)
            if (obj && obj.favoriteId && obj.display)
                a.push({key:obj.favoriteId,name:obj.display,icon:obj.decoration,row:i})
        }
        entries=a
    }
    function launch(key) {
        if (!key || !source) return false
        for(let i=0;i<rows.count;i++) {
            const obj=rows.objectAt(i)
            if (obj && obj.favoriteId === key) return source.trigger(i,"",null)
        }
        return false
    }
}
