import QtQuick
import Quickshell
import Quickshell.Wayland

PanelWindow {
    id: bar

    required property var modelData
    required property var shell
    screen: modelData

    readonly property bool launching: shell.launcherScreen === modelData.name

    anchors { top: true; left: true; right: true }
    implicitHeight: 36
    color: "transparent"   // use "#6f6f6f" for a solid grey bar
    WlrLayershell.keyboardFocus: launching ? WlrKeyboardFocus.Exclusive
                                           : WlrKeyboardFocus.None

    Input {
        id: input
        anchors { left: parent.left; leftMargin: 16; verticalCenter: parent.verticalCenter }
        shell: bar.shell
        launching: bar.launching
    }

    Notifier {
        anchors.centerIn: parent
        width: Math.max(0, parent.width - 2 * (input.width + 32))
        height: parent.height
        shell: bar.shell
        launching: bar.launching
        query: input.query
        selection: input.selection
    }

    Status {
        anchors { right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter }
    }
}
