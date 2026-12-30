import QtQuick

// Middle section: OS name, now playing, or launcher state
Item {
    id: root

    required property var shell
    required property bool launching
    required property string query
    required property var selection

    readonly property var note: launching || shell.message !== "" ? null : shell.note
    readonly property bool playing: note === null && !launching && (shell.player?.isPlaying ?? false)
        && shell.player.trackTitle !== "" && shell.message === ""

    BarText {
        anchors.left: parent.left
        height: parent.height
        visible: root.playing || root.note !== null
        text: "["
    }

    BarText {
        anchors { fill: parent; leftMargin: 24; rightMargin: 24 }
        horizontalAlignment: Text.AlignHCenter
        elide: Text.ElideRight
        textFormat: Text.PlainText
        text: {
            if (root.launching) {
                if (root.shell.mode === "command")
                    return "COMMAND MODE"
                if (root.query === "") return "LAUNCHER ACTIVE"
                return root.selection ? "> " + root.selection.name.toUpperCase() : "NO MATCH"
            }
            if (root.shell.message) return root.shell.message
            if (root.note) {
                const n = root.note
                return [n.appName, n.summary, n.body].filter(s => s !== "")
                    .join(" - ").replace(/\s+/g, " ").toUpperCase()
            }
            return root.playing ? root.shell.player.trackTitle.toUpperCase()
                                : root.shell.osName
        }
    }

    BarText {
        anchors.right: parent.right
        height: parent.height
        visible: root.playing || root.note !== null
        text: "]"
    }

    // Click a notification to dismiss it
    MouseArea {
        anchors.fill: parent
        enabled: root.note !== null
        onClicked: root.note.dismiss()
    }
}
