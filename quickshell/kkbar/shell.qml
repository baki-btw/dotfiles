//@ pragma UseQApplication
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import Quickshell.Services.Mpris
import Quickshell.Services.Notifications

ShellRoot {
    id: root

    property string osName: "kkOS"      // idle text in the middle
    property string launcherScreen: ""  // monitor with the launcher open
    property string mode: "search"      // "search" or "command"
    property string message: ""
    property var commands: cmds
    property int sourceIndex: -1        // -1 = follow whatever is playing

    readonly property var players: Mpris.players.values
    readonly property var player: {
        if (players.length === 0) return null
        if (sourceIndex >= 0) return players[sourceIndex % players.length]
        return players.find(p => p.isPlaying) ?? players[0]
    }

    function nextSource() {
        if (players.length === 0) return
        const current = players.indexOf(player)
        sourceIndex = (current + 1) % players.length
    }

    function toggle(newMode) {
        const focused = Hyprland.focusedMonitor?.name ?? Quickshell.screens[0].name
        const close = launcherScreen !== "" && mode === newMode
        mode = newMode
        message = ""
        launcherScreen = close ? "" : focused
    }

    function flash(text) {
        message = text
        messageTimer.restart()
    }

    Timer { id: messageTimer; interval: 2000; onTriggered: root.message = "" }

    // Notifications: shown one at a time, oldest first
    readonly property var note: server.trackedNotifications.values[0] ?? null

    onNoteChanged: {
        if (note && note.urgency !== NotificationUrgency.Critical) noteTimer.restart()
        else noteTimer.stop()
    }

    NotificationServer {
        id: server
        bodySupported: true
        onNotification: n => n.tracked = true
    }

    Timer { id: noteTimer; interval: 5000; onTriggered: root.note?.expire() }

    Commands { id: cmds; shell: root }

    IpcHandler {
        target: "launcher"
        function toggle(): void { root.toggle("search") }
        function command(): void { root.toggle("command") }
    }

    Variants {
        model: Quickshell.screens
        Bar { shell: root }
    }
}
