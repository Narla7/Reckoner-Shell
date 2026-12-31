import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick

// Theme switcher: lists every theme in ~/.config/hypr/themes (hypr/theme.sh
// list), previews its bg/accent/fg swatch, and applies with Enter/click.
// The panel stays open while applying so the live recolor is visible; the
// active theme comes from ~/.local/state/reckoner/theme. Esc closes.
// mod+G toggles the panel.
SidePanelWindow {
    id: picker

    property var shell
    open: !!picker.shell && picker.shell.themeOpen
    title: "theme"
    namespace: "quickshell-theme-switcher"

    readonly property string configHome: (Quickshell.env("XDG_CONFIG_HOME") || "").length > 0
        ? Quickshell.env("XDG_CONFIG_HOME")
        : Quickshell.env("HOME") + "/.config"
    readonly property string stateHome: (Quickshell.env("XDG_STATE_HOME") || "").length > 0
        ? Quickshell.env("XDG_STATE_HOME")
        : Quickshell.env("HOME") + "/.local/state"
    readonly property string themeScript: picker.configHome + "/hypr/theme.sh"
    readonly property string stateFile: picker.stateHome + "/reckoner/theme"

    property var themes: []
    property int selected: 0
    property bool loaded: false
    property string active: ""

    function refresh() {
        listProc.running = true;
    }

    function syncActive() {
        var a = activeFile.text().trim();
        if (a.length > 0)
            picker.active = a;
    }

    function selectActive() {
        for (var i = 0; i < picker.themes.length; i++) {
            if (picker.themes[i].name === picker.active) {
                picker.selected = i;
                list.positionViewAtIndex(i, ListView.Contain);
                return;
            }
        }
        picker.selected = 0;
    }

    function move(delta) {
        if (picker.themes.length === 0)
            return;
        var next = Math.max(0, Math.min(picker.themes.length - 1, picker.selected + delta));
        picker.selected = next;
        list.positionViewAtIndex(next, ListView.Contain);
    }

    function applyIndex(index) {
        if (index < 0 || index >= picker.themes.length)
            return;
        Quickshell.execDetached(["bash", picker.themeScript, picker.themes[index].name]);
    }

    onOpenChanged: if (open) {
        picker.refresh();
        keyCatcher.forceActiveFocus();
    }

    FileView {
        id: activeFile
        path: picker.stateFile
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: picker.syncActive()
        onTextChanged: picker.syncActive()
    }

    Process {
        id: listProc
        property var rows: []
        command: ["bash", picker.themeScript, "list"]
        stdout: SplitParser {
            onRead: line => {
                line = line.trim();
                if (line.length === 0)
                    return;
                var p = line.split("\t");
                if (p.length < 6)
                    return;
                listProc.rows.push({
                    name: p[0],
                    label: p[1],
                    bg: p[2],
                    accent: p[3],
                    fg: p[4],
                    hover: p[5]
                });
            }
        }
        onRunningChanged: if (running) {
            listProc.rows = [];
            picker.loaded = false;
        }
        onExited: {
            picker.themes = listProc.rows;
            picker.loaded = true;
            picker.selectActive();
            keyCatcher.forceActiveFocus();
        }
    }

    Item {
        anchors.fill: parent

        Column {
            anchors.fill: parent
            spacing: 4

            ListView {
                id: list
                width: parent.width
                height: parent.height - 18
                clip: true
                spacing: 4
                model: picker.themes

                delegate: Rectangle {
                    id: row
                    required property var modelData
                    required property int index

                    width: list.width
                    height: 48
                    radius: 0
                    color: (row.index === picker.selected || rowMouse.containsMouse)
                        ? picker.pal.hover : picker.pal.row
                    border.width: row.modelData.name === picker.active ? 2 : 1
                    border.color: row.modelData.name === picker.active
                        ? picker.pal.accent
                        : (rowMouse.containsMouse ? picker.pal.muted : picker.pal.border)

                    // preview swatch: theme bg, accent border/bar and fg bar
                    Rectangle {
                        id: swatch
                        anchors.left: parent.left
                        anchors.leftMargin: 8
                        anchors.verticalCenter: parent.verticalCenter
                        width: 40
                        height: 26
                        color: row.modelData.bg
                        border.width: 2
                        border.color: row.modelData.accent

                        Rectangle {
                            anchors.left: parent.left
                            anchors.leftMargin: 5
                            anchors.bottom: parent.bottom
                            anchors.bottomMargin: 4
                            width: 4
                            height: 12
                            color: row.modelData.accent
                        }

                        Rectangle {
                            anchors.left: parent.left
                            anchors.leftMargin: 12
                            anchors.bottom: parent.bottom
                            anchors.bottomMargin: 4
                            width: 4
                            height: 12
                            color: row.modelData.fg
                        }

                        Rectangle {
                            anchors.left: parent.left
                            anchors.leftMargin: 19
                            anchors.bottom: parent.bottom
                            anchors.bottomMargin: 4
                            width: 12
                            height: 12
                            color: row.modelData.hover
                        }
                    }

                    Text {
                        anchors.left: swatch.right
                        anchors.leftMargin: 10
                        anchors.right: parent.right
                        anchors.rightMargin: 8
                        anchors.verticalCenter: parent.verticalCenter
                        text: row.modelData.label
                        elide: Text.ElideRight
                        color: row.modelData.name === picker.active ? picker.pal.fg : picker.pal.muted
                        font.family: picker.pal.font
                        font.pixelSize: 11
                        font.bold: row.modelData.name === picker.active || row.index === picker.selected
                    }

                    MouseArea {
                        id: rowMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onPositionChanged: picker.selected = row.index
                        onClicked: {
                            picker.selected = row.index;
                            picker.applyIndex(row.index);
                        }
                    }
                }
            }

            Text {
                width: parent.width
                height: 14
                text: "up/down select · enter apply · esc close"
                color: picker.pal.muted
                font.family: picker.pal.font
                font.pixelSize: 9
                horizontalAlignment: Text.AlignRight
                verticalAlignment: Text.AlignVCenter
            }
        }
    }

    Text {
        anchors.centerIn: parent
        width: parent.width - 24
        visible: picker.loaded && picker.themes.length === 0
        text: "no themes\n\nadd <name>.sh in\n" + picker.configHome + "/hypr/themes"
        wrapMode: Text.Wrap
        horizontalAlignment: Text.AlignHCenter
        color: picker.pal.muted
        font.family: picker.pal.font
        font.pixelSize: 11
    }

    // one handler for every key: specific Keys.on* handlers would swallow
    // modified combos before this sees them
    Item {
        id: keyCatcher
        anchors.fill: parent
        focus: true

        Keys.onPressed: event => {
            if (event.key === Qt.Key_Escape) {
                picker.shell.closeAllBut("");
            } else if (event.key === Qt.Key_Up) {
                picker.move(-1);
            } else if (event.key === Qt.Key_Down) {
                picker.move(1);
            } else if (event.key === Qt.Key_Home) {
                picker.move(-picker.themes.length);
            } else if (event.key === Qt.Key_End) {
                picker.move(picker.themes.length);
            } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                picker.applyIndex(picker.selected);
            } else {
                return;
            }
            event.accepted = true;
        }
    }
}
