import QtQuick

// Listen only to Folder View's existing input surface. No grabs or global input hooks.
QtObject {
    id: hook
    required property var folder
    required property Item surface
    required property bool enabled
    property int delay: 480
    signal invoked(point location)
    property point start
    readonly property var listener: {
        if (!folder) return null
        for (const child of folder.children) {
            if (child.pressX !== undefined && child.pressedItem !== undefined &&
                    typeof child.clearPressState === "function") return child
        }
        return null
    }
    function emptyAt(x,y) {
        if (!enabled || !folder || !listener || !surface || folder.rubberBand ||
            folder.editor || folder.dragging || folder.dragInProgressAnywhere || folder.dialog) return false
        const grid = folder.view
        if (!grid || !grid.contentItem || typeof grid.safeItemAt !== "function") return false
        const pos = listener.mapToItem(grid.contentItem, x, y)
        const cell = grid.safeItemAt(pos.x, pos.y)
        return !cell || cell.blank === true
    }
    property Timer timer: Timer {
        interval: hook.delay
        onTriggered: {
            const l = hook.listener
            if (!l || l.pressX < 0 || l.pressedItem || !hook.emptyAt(hook.start.x,hook.start.y)) return
            const p = l.mapToItem(hook.surface,hook.start.x,hook.start.y)
            // Once the hold wins, subsequent pointer motion shouldn't create a selection box.
            l.clearPressState()
            hook.invoked(p)
        }
    }
    onEnabledChanged: if (!enabled) timer.stop()
    property Connections events: Connections {
        target: hook.listener
        ignoreUnknownSignals: true
        function onPressed(mouse) {
            hook.timer.stop()
            if (mouse.button !== Qt.LeftButton || mouse.buttons !== Qt.LeftButton ||
                mouse.modifiers !== Qt.NoModifier || mouse.source === Qt.MouseEventSynthesizedByQt) return
            if (!hook.emptyAt(mouse.x,mouse.y)) return
            hook.start=Qt.point(mouse.x,mouse.y)
            hook.timer.restart()
        }
        function onPositionChanged(mouse) {
            if (hook.timer.running && (mouse.buttons !== Qt.LeftButton ||
                Math.abs(mouse.x-hook.start.x)+Math.abs(mouse.y-hook.start.y) >= Math.min(8,Application.styleHints.startDragDistance)))
                hook.timer.stop()
        }
        function onReleased() { hook.timer.stop() }
        function onCanceled() { hook.timer.stop() }
    }
}
