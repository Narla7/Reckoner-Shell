import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick

// Wallpaper switcher: opens directly on the folder of the current wallpaper's
// theme under ~/.config/quickshell/wallpapers/<theme>/ (synced from
// quickshell/wallpapers/<theme>/; live-only images added there survive sync).
// Wallpaper view: arrows move, Enter/click applies and closes, Ctrl+F stars
// the selected wallpaper (starred ones are pinned first, persisted in
// ~/.local/state/narla-shell/wallpaper-favorites), Esc or the "themes" header
// action opens the theme chooser. Theme view: up/down select, Enter/click
// opens that theme's wallpapers, Esc closes. mod+SHIFT+W toggles the panel.
SidePanelWindow {
    id: picker

    property var shell
    property var wallpaper
    open: !!picker.shell && picker.shell.wallpaperOpen
    title: picker.selectedTheme
        ? "wallpaper · " + picker.selectedTheme.label.toLowerCase()
        : "wallpaper"
    actionText: picker.selectedTheme ? "themes" : ""
    namespace: "quickshell-wallpaper-switcher"

    onActionClicked: picker.backToThemes()

    readonly property int cols: 2
    readonly property string configHome: (Quickshell.env("XDG_CONFIG_HOME") || "").length > 0
        ? Quickshell.env("XDG_CONFIG_HOME")
        : Quickshell.env("HOME") + "/.config"
    readonly property string stateHome: (Quickshell.env("XDG_STATE_HOME") || "").length > 0
        ? Quickshell.env("XDG_STATE_HOME")
        : Quickshell.env("HOME") + "/.local/state"
    readonly property string wallDir: picker.configHome + "/quickshell/wallpapers"
    readonly property string themeScript: picker.configHome + "/hypr/theme.sh"
    readonly property string themeStateFile: picker.stateHome + "/reckoner/theme"
    readonly property string favFile: picker.stateHome + "/narla-shell/wallpaper-favorites"
    readonly property string themeDir: picker.selectedTheme
        ? picker.wallDir + "/" + picker.selectedTheme.name
        : picker.wallDir

    // theme-chooser step
    property var themes: []
    property int selectedThemeIndex: 0
    property var selectedTheme: null
    property bool themesLoaded: false
    property string activeTheme: ""

    // wallpaper-grid step
    property var images: []
    property int selected: 0
    property bool loaded: false
    property var favourites: []

    function refreshThemes() {
        themesProc.running = true;
    }

    function syncActive() {
        var a = activeThemeFile.text().trim();
        if (a.length > 0) {
            picker.activeTheme = a;
            if (picker.open && !picker.selectedTheme)
                picker.selectActiveTheme();
        }
    }

    function selectActiveTheme() {
        var target = picker.activeTheme;
        for (var i = 0; i < picker.themes.length; i++) {
            if (picker.themes[i].name === target) {
                picker.selectedThemeIndex = i;
                themeList.positionViewAtIndex(i, ListView.Contain);
                return;
            }
        }
        picker.selectedThemeIndex = 0;
    }

    function moveTheme(delta) {
        if (picker.themes.length === 0)
            return;
        var next = Math.max(0, Math.min(picker.themes.length - 1, picker.selectedThemeIndex + delta));
        picker.selectedThemeIndex = next;
        themeList.positionViewAtIndex(next, ListView.Contain);
    }

    function chooseCurrentTheme() {
        if (picker.themes.length === 0)
            return;
        picker.chooseTheme(picker.themeForCurrentWallpaper());
    }

    function themeForCurrentWallpaper() {
        var cur = picker.wallpaper ? picker.wallpaper.currentPath : "";
        var name = "";
        if (cur.length > 0) {
            var dir = cur.slice(0, cur.lastIndexOf("/"));
            name = dir.slice(dir.lastIndexOf("/") + 1);
        }
        for (var i = 0; i < picker.themes.length; i++) {
            if (picker.themes[i].name === name)
                return i;
        }
        for (var j = 0; j < picker.themes.length; j++) {
            if (picker.themes[j].name === picker.activeTheme)
                return j;
        }
        return 0;
    }

    function chooseTheme(index) {
        if (index < 0 || index >= picker.themes.length)
            return;
        picker.selectedThemeIndex = index;
        picker.selectedTheme = picker.themes[index];
        picker.images = [];
        picker.loaded = false;
        picker.selected = 0;
        imagesProc.running = true;
        keyCatcher.forceActiveFocus();
    }

    function backToThemes() {
        if (!picker.selectedTheme)
            return;
        picker.selectedTheme = null;
        picker.images = [];
        picker.loaded = false;
        themeList.positionViewAtIndex(picker.selectedThemeIndex, ListView.Contain);
        keyCatcher.forceActiveFocus();
    }

    function fileUrl(path) {
        return "file://" + path.split("/").map(encodeURIComponent).join("/");
    }

    function isCurrent(path) {
        return picker.wallpaper ? picker.wallpaper.currentPath === path : false;
    }

    function isFavourite(path) {
        return picker.favourites.indexOf(path) >= 0;
    }

    function sortImages(list) {
        var copy = list.slice();
        copy.sort(function(a, b) {
            var sa = picker.isFavourite(a.path) ? 0 : 1;
            var sb = picker.isFavourite(b.path) ? 0 : 1;
            if (sa !== sb)
                return sa - sb;
            return a.name.localeCompare(b.name);
        });
        return copy;
    }

    function saveFavourites() {
        favSave.payload = picker.favourites.join("\n");
        favSave.running = true;
    }

    function deleteSelected() {
        if (picker.selected < 0 || picker.selected >= picker.images.length)
            return;
        var path = picker.images[picker.selected].path;
        if (path.indexOf(picker.themeDir + "/") !== 0)
            return;
        var at = picker.favourites.indexOf(path);
        if (at >= 0) {
            var nextFav = picker.favourites.slice();
            nextFav.splice(at, 1);
            picker.favourites = nextFav;
            picker.saveFavourites();
        }
        deleteProc.target = path;
        deleteProc.dir = picker.themeDir;
        deleteProc.pendingIndex = picker.selected;
        deleteProc.wasCurrent = picker.isCurrent(path);
        deleteProc.running = true;
    }

    function toggleFavourite(path) {
        if (!path || path.length === 0)
            return;
        var at = picker.favourites.indexOf(path);
        var next = picker.favourites.slice();
        if (at >= 0)
            next.splice(at, 1);
        else
            next.push(path);
        picker.favourites = next;
        picker.saveFavourites();
        picker.images = picker.sortImages(picker.images);
        for (var i = 0; i < picker.images.length; i++) {
            if (picker.images[i].path === path) {
                picker.selected = i;
                grid.positionViewAtIndex(i, GridView.Contain);
                break;
            }
        }
    }

    function selectCurrent() {
        var current = picker.wallpaper ? picker.wallpaper.currentPath : "";
        for (var i = 0; i < picker.images.length; i++) {
            if (picker.images[i].path === current) {
                picker.selected = i;
                grid.positionViewAtIndex(i, GridView.Contain);
                return;
            }
        }
        picker.selected = 0;
        grid.positionViewAtBeginning();
    }

    function move(delta) {
        if (picker.images.length === 0)
            return;
        var next = Math.max(0, Math.min(picker.images.length - 1, picker.selected + delta));
        picker.selected = next;
        grid.positionViewAtIndex(next, GridView.Contain);
    }

    function applyIndex(index) {
        if (index < 0 || index >= picker.images.length)
            return;
        if (picker.wallpaper)
            picker.wallpaper.setWallpaper(picker.images[index].path);
    }

    Component.onCompleted: favLoad.running = true

    onOpenChanged: if (open) {
        picker.selectedTheme = null;
        picker.images = [];
        picker.loaded = false;
        picker.refreshThemes();
        favLoad.running = true;
        keyCatcher.forceActiveFocus();
    }

    // persistent starred wallpapers: one absolute path per line
    Process {
        id: favLoad
        command: ["bash", "-c", "cat \"$1\" 2>/dev/null", "favload", picker.favFile]
        stdout: SplitParser {
            onRead: line => {
                var path = line.trim();
                if (path.length > 0) {
                    var next = picker.favourites.slice();
                    next.push(path);
                    picker.favourites = next;
                }
            }
        }
        onRunningChanged: if (running) picker.favourites = []
        onExited: if (picker.selectedTheme && picker.loaded) {
            picker.images = picker.sortImages(picker.images);
            picker.selectCurrent();
        }
    }

    Process {
        id: favSave
        property string payload
        command: ["bash", "-c",
            "mkdir -p \"$(dirname \"$2\")\" && printf '%s\\n' \"$1\" > \"$2\"",
            "favsave", favSave.payload, picker.favFile]
    }

    // delete selected wallpaper: only regular files inside the current theme dir
    Process {
        id: deleteProc
        property string target: ""
        property string dir: ""
        property int pendingIndex: 0
        property bool wasCurrent: false
        command: ["bash", "-c",
            "p=\"$1\"; d=\"$2\"; " +
            "case \"$p\" in \"$d\"/*) ;; *) exit 2 ;; esac; " +
            "[ -f \"$p\" ] && [ ! -L \"$p\" ] || exit 2; " +
            "rm -- \"$p\"",
            "walldel", deleteProc.target, deleteProc.dir]
        onExited: (code, status) => {
            if (code !== 0)
                return;
            var target = deleteProc.target;
            var wasCurrent = deleteProc.wasCurrent;
            var idx = deleteProc.pendingIndex;
            picker.images = picker.images.filter(function(item) {
                return item.path !== target;
            });
            if (picker.images.length > 0) {
                var next = Math.max(0, Math.min(idx, picker.images.length - 1));
                picker.selected = next;
                grid.positionViewAtIndex(next, GridView.Contain);
                if (wasCurrent)
                    picker.wallpaper.setWallpaper(picker.images[next].path);
            } else {
                picker.selected = 0;
                if (wasCurrent && picker.wallpaper) {
                    picker.wallpaper.usingFallback = true;
                    picker.wallpaper.currentPath = "";
                }
            }
            keyCatcher.forceActiveFocus();
        }
    }

    FileView {
        id: activeThemeFile
        path: picker.themeStateFile
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: picker.syncActive()
        onTextChanged: picker.syncActive()
    }

    Process {
        id: themesProc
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
                themesProc.rows.push({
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
            themesProc.rows = [];
            picker.themesLoaded = false;
        }
        onExited: {
            picker.themes = themesProc.rows;
            picker.themesLoaded = true;
            picker.selectActiveTheme();
            if (picker.open && picker.selectedTheme === null)
                picker.chooseCurrentTheme();
            keyCatcher.forceActiveFocus();
        }
    }

    Process {
        id: imagesProc
        property var lines: []
        // png/jpg/jpeg are built into Qt; webp would need qt6-imageformats
        command: ["bash", "-c",
            "find \"$1\" -maxdepth 1 -type f \\( -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' \\) -print 2>/dev/null | sort",
            "walllist", picker.themeDir]
        stdout: SplitParser {
            onRead: line => {
                var path = line.trim();
                if (path.length === 0)
                    return;
                var base = path.slice(path.lastIndexOf("/") + 1);
                imagesProc.lines.push({
                    path: path,
                    name: base.replace(/\.[^.]+$/, "")
                });
            }
        }
        onRunningChanged: if (running) {
            imagesProc.lines = [];
            picker.loaded = false;
        }
        onExited: {
            picker.images = picker.sortImages(imagesProc.lines);
            picker.loaded = true;
            picker.selectCurrent();
            keyCatcher.forceActiveFocus();
        }
    }

    // ── step 1: pick a theme ──────────────────────────────────────────────
    Item {
        anchors.fill: parent
        visible: picker.selectedTheme === null

        ListView {
            id: themeList
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.bottom: themeHint.top
            anchors.bottomMargin: 4
            clip: true
            spacing: 4
            model: picker.themes

            delegate: Rectangle {
                id: themeRow
                required property var modelData
                required property int index

                width: themeList.width
                height: 48
                radius: 0
                color: (themeRow.index === picker.selectedThemeIndex || themeRowMouse.containsMouse)
                    ? picker.pal.hover : picker.pal.row
                border.width: themeRow.modelData.name === picker.activeTheme ? 2 : 1
                border.color: themeRow.modelData.name === picker.activeTheme
                    ? picker.pal.accent
                    : (themeRowMouse.containsMouse ? picker.pal.muted : picker.pal.border)

                Rectangle {
                    id: swatch
                    anchors.left: parent.left
                    anchors.leftMargin: 8
                    anchors.verticalCenter: parent.verticalCenter
                    width: 40
                    height: 26
                    color: themeRow.modelData.bg
                    border.width: 2
                    border.color: themeRow.modelData.accent

                    Rectangle {
                        anchors.left: parent.left
                        anchors.leftMargin: 5
                        anchors.bottom: parent.bottom
                        anchors.bottomMargin: 4
                        width: 4
                        height: 12
                        color: themeRow.modelData.accent
                    }

                    Rectangle {
                        anchors.left: parent.left
                        anchors.leftMargin: 12
                        anchors.bottom: parent.bottom
                        anchors.bottomMargin: 4
                        width: 4
                        height: 12
                        color: themeRow.modelData.fg
                    }

                    Rectangle {
                        anchors.left: parent.left
                        anchors.leftMargin: 19
                        anchors.bottom: parent.bottom
                        anchors.bottomMargin: 4
                        width: 12
                        height: 12
                        color: themeRow.modelData.hover
                    }
                }

                Text {
                    anchors.left: swatch.right
                    anchors.leftMargin: 10
                    anchors.right: parent.right
                    anchors.rightMargin: 8
                    anchors.verticalCenter: parent.verticalCenter
                    text: themeRow.modelData.label
                    elide: Text.ElideRight
                    color: themeRow.modelData.name === picker.activeTheme ? picker.pal.fg : picker.pal.muted
                    font.family: picker.pal.font
                    font.pixelSize: 11
                    font.bold: themeRow.modelData.name === picker.activeTheme
                        || themeRow.index === picker.selectedThemeIndex
                }

                MouseArea {
                    id: themeRowMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onPositionChanged: picker.selectedThemeIndex = themeRow.index
                    onClicked: picker.chooseTheme(themeRow.index)
                }
            }
        }

        Text {
            anchors.centerIn: parent
            width: parent.width - 24
            visible: picker.themesLoaded && picker.themes.length === 0
            text: "no themes\n\nadd <name>.sh in\n" + picker.configHome + "/hypr/themes"
            wrapMode: Text.Wrap
            horizontalAlignment: Text.AlignHCenter
            color: picker.pal.muted
            font.family: picker.pal.font
            font.pixelSize: 11
        }

        Text {
            id: themeHint
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            height: 14
            text: "up/down select · enter choose · esc close"
            color: picker.pal.muted
            font.family: picker.pal.font
            font.pixelSize: 9
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
        }
    }

    // ── step 2: wallpapers for the chosen theme ───────────────────────────
    Item {
        anchors.fill: parent
        visible: picker.selectedTheme !== null

        GridView {
            id: grid
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.bottom: wallHint.top
            anchors.bottomMargin: 4
            clip: true
            cellWidth: Math.floor(width / picker.cols)
            cellHeight: 124
            model: picker.images

            delegate: Item {
                id: cell
                required property var modelData
                required property int index

                width: grid.cellWidth
                height: grid.cellHeight

                Rectangle {
                    anchors.fill: parent
                    anchors.margins: 3
                    color: (cell.index === picker.selected || cellMouse.containsMouse)
                        ? picker.pal.hover : picker.pal.row
                    border.width: picker.isCurrent(cell.modelData.path) ? 2 : 1
                    border.color: picker.isCurrent(cell.modelData.path)
                        ? picker.pal.accent
                        : (cellMouse.containsMouse ? picker.pal.muted : picker.pal.border)

                    Image {
                        anchors {
                            top: parent.top
                            left: parent.left
                            right: parent.right
                            margins: 4
                        }
                        height: 84
                        source: picker.fileUrl(cell.modelData.path)
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                        cache: true
                        sourceSize.width: 260
                        sourceSize.height: 146
                    }

                    Text {
                        anchors {
                            left: parent.left
                            right: parent.right
                            bottom: parent.bottom
                            leftMargin: 6
                            rightMargin: 6
                            bottomMargin: 4
                        }
                        text: cell.modelData.name
                        elide: Text.ElideRight
                        maximumLineCount: 1
                        color: picker.isCurrent(cell.modelData.path) ? picker.pal.fg : picker.pal.muted
                        font.family: picker.pal.font
                        font.pixelSize: 10
                    }

                    // star badge: opaque backdrop so it stays visible on any image
                    Rectangle {
                        visible: picker.favourites.indexOf(cell.modelData.path) >= 0
                        anchors.top: parent.top
                        anchors.right: parent.right
                        anchors.topMargin: 6
                        anchors.rightMargin: 6
                        width: 20
                        height: 20
                        radius: 4
                        color: picker.pal.bg
                        border.width: 1
                        border.color: picker.pal.accent

                        Text {
                            anchors.centerIn: parent
                            text: "★"
                            color: picker.pal.bright
                            font.family: picker.pal.font
                            font.pixelSize: 12
                        }
                    }

                    MouseArea {
                        id: cellMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onPositionChanged: picker.selected = cell.index
                        onClicked: picker.applyIndex(cell.index)
                    }
                }
            }
        }

        Text {
            anchors.centerIn: parent
            width: parent.width - 24
            visible: picker.loaded && picker.images.length === 0
            text: "no wallpapers\n\ndrop png/jpg images in\n" + picker.themeDir
            wrapMode: Text.Wrap
            horizontalAlignment: Text.AlignHCenter
            color: picker.pal.muted
            font.family: picker.pal.font
            font.pixelSize: 11
        }

        Text {
            id: wallHint
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            height: 14
            text: "arrows select · enter apply · ctrl+f star · ctrl+d del · esc themes"
            color: picker.pal.muted
            font.family: picker.pal.font
            font.pixelSize: 9
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
        }
    }

    // one handler for every key: specific Keys.on* handlers would swallow
    // modified combos before this sees them
    Item {
        id: keyCatcher
        anchors.fill: parent
        focus: true

        Keys.onPressed: event => {
            if (picker.selectedTheme === null) {
                if (event.key === Qt.Key_Escape) {
                    picker.shell.closeAllBut("");
                } else if (event.key === Qt.Key_Up) {
                    picker.moveTheme(-1);
                } else if (event.key === Qt.Key_Down) {
                    picker.moveTheme(1);
                } else if (event.key === Qt.Key_Home) {
                    picker.moveTheme(-picker.themes.length);
                } else if (event.key === Qt.Key_End) {
                    picker.moveTheme(picker.themes.length);
                } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                    picker.chooseTheme(picker.selectedThemeIndex);
                } else {
                    return;
                }
            } else {
                if (event.key === Qt.Key_Escape || event.key === Qt.Key_Backspace) {
                    picker.backToThemes();
                } else if (event.key === Qt.Key_Left) {
                    picker.move(-1);
                } else if (event.key === Qt.Key_Right) {
                    picker.move(1);
                } else if (event.key === Qt.Key_Up) {
                    picker.move(-picker.cols);
                } else if (event.key === Qt.Key_Down) {
                    picker.move(picker.cols);
                } else if (event.key === Qt.Key_Home) {
                    picker.move(-picker.images.length);
                } else if (event.key === Qt.Key_End) {
                    picker.move(picker.images.length);
                } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                    picker.applyIndex(picker.selected);
                } else if (event.key === Qt.Key_F && (event.modifiers & Qt.ControlModifier)) {
                    if (picker.images.length > 0)
                        picker.toggleFavourite(picker.images[picker.selected].path);
                } else if (event.key === Qt.Key_D && (event.modifiers & Qt.ControlModifier)
                           && !event.isAutoRepeat) {
                    if (!deleteProc.running && picker.images.length > 0)
                        picker.deleteSelected();
                } else {
                    return;
                }
            }
            event.accepted = true;
        }
    }
}
