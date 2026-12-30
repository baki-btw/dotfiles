import QtQuick
import Quickshell

// All command-mode commands. To add one: a case in `run`, a line in man.txt.
QtObject {
    id: root
    required property var shell

    property string remoteHost: ""   // RustDesk ID or address for "remote"

    function sh(script, arg) {
        Quickshell.execDetached(["sh", "-c", script, "sh", arg ?? ""])
    }

    // Run a script in a floating terminal
    function term(script) {
        Quickshell.execDetached(["kitty", "--class", "kkbar-float",
            "-o", "remember_window_size=no",
            "-o", "initial_window_width=1000", "-o", "initial_window_height=650",
            "-e", "sh", "-c", script])
    }

    function tool(name, command) {
        term('command -v ' + name + ' >/dev/null || { echo "' + name +
             ' is not installed. Press Enter."; read x; exit; }; ' +
             'start=$(date +%s); ' + (command ?? name) + '; s=$?; ' +
             'if [ $s -ne 0 ] || [ $(($(date +%s) - start)) -lt 3 ]; then ' +
             'echo; echo "' + name + ' closed (exit $s). Press Enter."; read x; fi')
    }

    // Returns "" on success, otherwise a message for the middle of the bar
    function run(line) {
        const words = line.trim().split(/\s+/)
        const name = words[0].toLowerCase()
        const arg = line.trim().slice(words[0].length).trim()
        const num = Number(arg)
        const inRange = (lo) => arg !== "" && Number.isInteger(num) && num >= lo && num <= 100
        const p = shell.player

        switch (name) {
        case "man": {
            const file = Qt.resolvedUrl("man.txt").toString().replace("file://", "")
            Quickshell.execDetached(["kitty", "--class", "kkbar-float", "-e", "nvim", "-R", file]); break
        }
        case "dark":
        case "light":
            sh('sh "$1" ' + name, Qt.resolvedUrl("theme.sh").toString().replace("file://", "")); break
        case "wifi": tool("nmtui"); break
        case "load": tool("btop", "LC_ALL=C.UTF-8 btop"); break
        case "monitors": tool("hyprmon"); break
        case "git": tool("lazygit", 'cd "$HOME/.config" && lazygit'); break
        case "google": tool("gws", 'gws; exec "${SHELL:-sh}"'); break
        case "scope": tool("scope-tui", "scope-tui pulse"); break
        case "music": Quickshell.exexDetached(["spotify"]); break
        case "audio": tool("wiremix"); break
        case "remote":
            if (remoteHost === "") return "SET REMOTEHOST IN COMMANDS.QML"
            Quickshell.execDetached(["rustdesk", "--connect", remoteHost]); break
        case "vol":
            if (!inRange(0)) return "USAGE: VOL <0-100>"
            sh('wpctl set-volume @DEFAULT_AUDIO_SINK@ "$1%"', String(num)); break
        case "mute": sh("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"); break
        case "bright":
            if (!inRange(1)) return "USAGE: BRIGHT <1-100>"
            sh('brightnessctl set "$1%"', String(num)); break
        case "wall":
            if (arg === "") return "USAGE: WALL <PATH>"
            sh('f=$1; case $f in "~/"*) f="$HOME/${f#??}";; esac; ' +
               '[ -f "$f" ] || exit; pkill swaybg; exec swaybg -i "$f" -m fill', arg); break
        case "shot": sh('sleep 0.3; g=$(slurp) && grim -g "$g" - | wl-copy'); break
        case "play": if (p && p.canPlay) p.play(); break
        case "pause": if (p && p.canPause) p.pause(); break
        case "next": if (p && p.canGoNext) p.next(); break
        case "prev": if (p && p.canGoPrevious) p.previous(); break
        case "lock": sh("hyprlock"); break
        case "sleep":
        case "suspend": sh("systemctl suspend"); break
        case "logout": sh("uwsm stop"); break
        case "reboot": sh("systemctl reboot"); break
        case "poweroff": sh("systemctl poweroff"); break
        default: return "UNKNOWN COMMAND"
        }
        return ""
    }
}
