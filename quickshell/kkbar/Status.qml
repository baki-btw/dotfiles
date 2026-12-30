import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower

// Right section: time, battery, wifi
Row {
    id: root
    spacing: 28
    property bool wifi: false

    SystemClock { id: clock; precision: SystemClock.Minutes }

    Process {
        id: nmcli
        command: ["env", "LC_ALL=C", "nmcli", "-t", "-f", "TYPE,STATE", "device"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: root.wifi = text.split("\n").some(l => l.startsWith("wifi:connected"))
        }
    }

    Timer {
        interval: 5000
        running: true
        repeat: true
        onTriggered: nmcli.running = true
    }

    BarText { text: "|"; height: 26 }
    BarText { height: 26; text: "[ TIME: " + Qt.formatDateTime(clock.date, "HH:mm") + " ]" }
    BarText {
        height: 26
        visible: UPower.displayDevice.isLaptopBattery
        text: "[ BATTERY: " + Math.round(UPower.displayDevice.percentage * 100) + "% ]"
    }
    BarText { height: 26; text: "[ WIFI: " + (root.wifi ? "YES" : "NO") + " ]" }
    BarText { text: "|"; height: 26 }
}
