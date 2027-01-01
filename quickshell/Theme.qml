import QtQuick
import Quickshell
import Quickshell.Io

// Shared palette for the whole shell. hypr/theme.sh renders the active theme
// (hypr/themes/*.sh) into ~/.local/state/reckoner/theme.json; FileView watches
// that file so switching themes recolors every panel live, no restart needed.
// Fallbacks are the default gruvbox values in case the file is missing.
QtObject {
    id: theme

    readonly property string stateHome: (Quickshell.env("XDG_STATE_HOME") || "").length > 0
        ? Quickshell.env("XDG_STATE_HOME")
        : Quickshell.env("HOME") + "/.local/state"

    readonly property var data: {
        try {
            var d = JSON.parse(themeFile.text());
            return (d && typeof d === "object") ? d : ({});
        } catch (e) {
            return ({});
        }
    }

    readonly property string themeId: data.id || "gruvbox"
    readonly property color bg: data.bg || "#282828"
    readonly property color row: data.row || "#1d2021"
    readonly property color hover: data.hover || "#3c3836"
    readonly property color border: data.border || "#504945"
    readonly property color fg: data.fg || "#ebdbb2"
    readonly property color muted: data.muted || "#a89984"
    readonly property color accent: data.accent || "#78824b"
    readonly property color bright: data.bright || "#b0a187"
    readonly property color error: data.error || "#f7768e"
    readonly property color hot: data.hot || "#fb4934"

    readonly property string font: "JetBrains Mono"
    readonly property int barHeight: 30
    readonly property int panelWidth: 380

    readonly property FileView paletteFile: FileView {
        id: themeFile
        path: theme.stateHome + "/reckoner/theme.json"
        watchChanges: true
        blockLoading: true
        printErrors: false
        onFileChanged: reload()
    }
}
