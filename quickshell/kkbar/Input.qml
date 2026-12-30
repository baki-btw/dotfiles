import QtQuick
import Quickshell

// Left section: media buttons, which turn into a search box for the launcher
Row {
    id: root

    required property var shell
    required property bool launching

    readonly property string query: field.text
    property int index: 0
    readonly property bool commandMode: shell.mode === "command"
    readonly property var matches: {
        const q = field.text.trim().toLowerCase()
        if (q === "" || commandMode) return []
        return DesktopEntries.applications.values
            .filter(a => !a.noDisplay && a.name.toLowerCase().includes(q))
            .sort((a, b) => (b.name.toLowerCase().startsWith(q) - a.name.toLowerCase().startsWith(q))
                            || a.name.localeCompare(b.name))
    }
    readonly property var selection: matches.length
        ? matches[index % matches.length] : null

    spacing: 16

    Connections {
        target: root.shell
        function onModeChanged() { field.text = "" }
    }

    onLaunchingChanged: {
        field.text = ""
        index = 0
        if (launching) Qt.callLater(() => field.forceActiveFocus())
    }

    BarText { text: "|"; height: 26 }

    Rectangle {
        width: 480
        height: 26
        color: "transparent"
        border { color: "#f2f2f2"; width: 1 }

        Row {
            anchors.fill: parent
            visible: !root.launching

            Repeater {
                model: ["REWIND", "PAUSE", "PLAY", "SOURCE"]

                BarText {
                    required property string modelData
                    readonly property var p: root.shell.player
                    readonly property bool active: p !== null &&
                        ((modelData === "PLAY" && p.isPlaying) ||
                         (modelData === "PAUSE" && !p.isPlaying))

                    width: 120
                    height: 26
                    horizontalAlignment: Text.AlignHCenter
                    text: active || mouse.containsMouse ? "[ " + modelData + " ]" : modelData

                    MouseArea {
                        id: mouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            const p = parent.p
                            if (parent.modelData === "SOURCE") root.shell.nextSource()
                            else if (!p) return
                            else if (parent.modelData === "PLAY" && p.canPlay) p.play()
                            else if (parent.modelData === "PAUSE" && p.canPause) p.pause()
                            else if (parent.modelData === "REWIND" && p.canSeek) p.seek(-10)
                        }
                    }
                }
            }
        }

        Item {
            anchors { fill: parent; leftMargin: 10; rightMargin: 10 }
            visible: root.launching

            BarText { text: "["; height: parent.height; anchors.left: parent.left }
            BarText { text: "]"; height: parent.height; anchors.right: parent.right }
            BarText {
                anchors.fill: parent
                horizontalAlignment: Text.AlignHCenter
                text: root.commandMode ? "type man" : "search"
                opacity: 0.5
                visible: field.text === ""
            }
            TextInput {
                id: field
                anchors { fill: parent; leftMargin: 20; rightMargin: 20 }
                horizontalAlignment: TextInput.AlignHCenter
                verticalAlignment: TextInput.AlignVCenter
                color: "#f2f2f2"
                font.family: "Departure Mono"
                font.pixelSize: 14
                clip: true

                onTextChanged: { root.index = 0 }
                onAccepted: {
                    if (root.commandMode) {
                        const line = text.trim()
                        if (line === "") return
                        const error = root.shell.commands.run(line)
                        root.shell.launcherScreen = ""
                        if (error) root.shell.flash(error)
                    } else if (root.selection) {
                        root.selection.execute()
                        root.shell.launcherScreen = ""
                    }
                }
                Keys.onEscapePressed: root.shell.launcherScreen = ""
                Keys.onDownPressed: root.index++
                Keys.onUpPressed: {
                    const n = root.matches.length
                    if (n) root.index = (root.index + n - 1) % n
                }
            }
        }
    }

    BarText { text: "|"; height: 26 }
}
