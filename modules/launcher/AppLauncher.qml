import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import "../../theme"
import "../../services"
import "components"
import "AppSearchEngine.js" as SearchEngine

Item {
    id: launcherRoot
    signal closeRequested()

    // Modos disponibles: "apps" | "calc" | "emojis"
    property string currentMode: "apps"

    property var allApps: []
    property var filteredApps: []
    property int selectedIndex: 0
    property var liveMathResult: null
    property bool isResetting: false

    property string toastMessage: ""
    property bool toastVisible: false

    function showToast(msg) {
        toastMessage = msg;
        toastVisible = true;
        toastTimer.restart();
    }

    Timer {
        id: toastTimer
        interval: 1800
        repeat: false
        onTriggered: launcherRoot.toastVisible = false
    }

    Timer {
        id: copyCloseTimer
        interval: 260
        repeat: false
        onTriggered: launcherRoot.closeRequested()
    }

    Process {
        id: copyProc
        function copyText(str) {
            command = ["wl-copy", str];
            running = true;
            Quickshell.clipboardText = str;
        }
    }

    function shellQuote(arg) {
        return "'" + String(arg).replace(/'/g, "'\\''") + "'";
    }

    function runShellCommand(cmdStr) {
        var trimmed = (cmdStr || "").trim();
        if (!trimmed) return false;
        var swaySock = Quickshell.env("SWAYSOCK");
        if (swaySock && swaySock !== "") {
            Quickshell.execDetached(["swaymsg", "-q", "exec", "--", trimmed]);
        } else {
            Quickshell.execDetached(["sh", "-c", trimmed]);
        }
        return true;
    }

    function launchDesktopEntry(item) {
        var entry = null;
        try {
            if (item && item.id && typeof DesktopEntries.byId === "function") {
                entry = DesktopEntries.byId(item.id) || item.entry;
            } else if (item) {
                entry = item.entry;
            }
        } catch (e) {
            entry = item ? item.entry : null;
        }

        var argv = [];
        if (entry && entry.command && entry.command.length > 0) {
            for (var i = 0; i < entry.command.length; i++) {
                var tok = String(entry.command[i] || "");
                if (!tok || /^%[fFuUdDnNickvm]$/.test(tok)) continue;
                argv.push(tok);
            }
        }

        if (argv.length === 0 && entry && entry.execString) {
            var rawExec = String(entry.execString).replace(/\s*%[fFuUdDnNickvm]\b/g, "").trim();
            if (rawExec !== "") {
                if (entry.runInTerminal) {
                    rawExec = "ghostty -e " + rawExec;
                }
                return runShellCommand(rawExec);
            }
        }

        if (argv.length > 0) {
            if (entry && entry.runInTerminal) {
                argv = ["ghostty", "-e"].concat(argv);
            }
            var wd = (entry && entry.workingDirectory) ? String(entry.workingDirectory).trim() : "";
            var swaySock = Quickshell.env("SWAYSOCK");
            if (swaySock && swaySock !== "") {
                var quoted = [];
                for (var q = 0; q < argv.length; q++) {
                    quoted.push(shellQuote(argv[q]));
                }
                var shellCmd = (wd !== "" ? ("cd " + shellQuote(wd) + " && ") : "") + "exec " + quoted.join(" ");
                Quickshell.execDetached(["swaymsg", "-q", "exec", "--", shellCmd]);
            } else if (wd !== "") {
                Quickshell.execDetached({ "command": argv, "workingDirectory": wd });
            } else {
                Quickshell.execDetached(argv);
            }
            return true;
        }

        if (entry && typeof entry.execute === "function") {
            entry.execute();
            return true;
        }

        if (item && item.id) {
            return runShellCommand(item.id);
        }
        return false;
    }

    Connections {
        target: DesktopEntries.applications
        function onValuesChanged() {
            launcherRoot.refreshApps(true);
        }
    }

    Connections {
        target: ConfigService
        function onLauncherStateChanged() {
            if (launcherRoot.currentMode === "apps") {
                var prevIdx = launcherRoot.selectedIndex;
                launcherRoot.filterContent(true);
                if (launcherRoot.filteredApps.length > 0) {
                    launcherRoot.selectedIndex = Math.min(prevIdx, launcherRoot.filteredApps.length - 1);
                }
            }
        }
    }

    // ==========================================
    // 1. CARGA Y FILTRADO DE APLICACIONES
    // ==========================================
    function refreshApps(force) {
        var rawApps = (DesktopEntries && DesktopEntries.applications) ? DesktopEntries.applications.values : [];
        if (!rawApps || rawApps.length === 0) return;

        if (launcherRoot.allApps.length > 0 && !force) {
            filterContent();
            return;
        }

        launcherRoot.allApps = SearchEngine.buildAppList(rawApps);
        filterContent();
    }

    // ==========================================
    // 2. FILTRADO MULTI-MODO Y AUTO-DETECCIÓN
    // ==========================================
    function filterContent(preserveSelection) {
        var rawText = searchBar.text;
        var q = rawText.trim().toLowerCase();

        launcherRoot.liveMathResult = calcView.evaluate(rawText);

        if (launcherRoot.currentMode === "emojis") {
            emojiView.filterEmojis(q);
            return;
        }

        if (launcherRoot.currentMode === "calc") {
            return;
        }

        var res = SearchEngine.buildAppsViewResults({
            "rawText": rawText,
            "allApps": launcherRoot.allApps,
            "liveMathResult": launcherRoot.liveMathResult,
            "pinnedApps": ConfigService.pinnedApps,
            "recentApps": ConfigService.recentApps,
            "usageMap": ConfigService.getUsageMap(),
            "searchEmojisFn": emojiView.searchEmojis
        });

        launcherRoot.filteredApps = res;
        if (!preserveSelection) {
            launcherRoot.selectedIndex = 0;
            if (appList.count > 0) {
                appList.positionViewAtIndex(0, ListView.Beginning);
            }
        }
    }

    // ==========================================
    // 3. CICLO DE VIDA, ESCAPE Y ACCIONES
    // ==========================================
    function resetState() {
        copyCloseTimer.stop();
        launcherRoot.toastVisible = false;
        launcherRoot.currentMode = "apps";

        launcherRoot.isResetting = true;
        searchBar.text = "";
        launcherRoot.isResetting = false;

        emojiView.resetState();

        if (launcherRoot.allApps.length === 0) {
            refreshApps(true);
        } else {
            filterContent();
        }

        launcherRoot.selectedIndex = 0;
        if (appList.count > 0) {
            appList.positionViewAtIndex(0, ListView.Beginning);
        }
        focusTimer.restart();
    }

    function handleEscape() {
        if (searchBar.text !== "") {
            searchBar.text = "";
            filterContent();
            searchBar.forceFocus();
            return true;
        }
        if (launcherRoot.currentMode !== "apps") {
            setMode("apps");
            return true;
        }
        launcherRoot.closeRequested();
        return false;
    }

    function togglePinAtIndex(idx) {
        if (launcherRoot.currentMode !== "apps") return;
        if (idx < 0 || idx >= launcherRoot.filteredApps.length) return;
        var it = launcherRoot.filteredApps[idx];
        if (!it || it.isCalculation || it.isEmoji || it.isCommand || !it.id) return;

        var nowPinned = ConfigService.togglePinnedApp(it.id);
        showToast((nowPinned ? "Fijada: " : "Desfijada: ") + it.name);
        searchBar.forceFocus();
    }

    function launchIndex(idx) {
        if (launcherRoot.currentMode === "calc") {
            if (launcherRoot.liveMathResult !== null) {
                copyResult(launcherRoot.liveMathResult.formatted);
            }
            return;
        }

        if (launcherRoot.currentMode === "emojis") {
            emojiView.activateSelected();
            return;
        }

        if (idx < 0 || idx >= launcherRoot.filteredApps.length) return;
        var it = launcherRoot.filteredApps[idx];
        if (!it) return;

        if (it.isCalculation) {
            copyResult(it.calcValue);
        } else if (it.isEmoji) {
            copyEmoji(it.emojiChar, it.emojiName);
        } else if (it.isCommand) {
            var execStr = it.cmdExec !== undefined ? it.cmdExec : it.name;
            if (!execStr || execStr.trim() === "") {
                searchBar.forceFocus();
                return;
            }
            runShellCommand(execStr);
            launcherRoot.closeRequested();
        } else if (it.entry || it.id) {
            try {
                if (!launchDesktopEntry(it) && it.id) {
                    runShellCommand(it.id);
                }
            } catch (e) {
                if (it.id) runShellCommand(it.id);
            }
            try {
                if (it.id) {
                    ConfigService.recordAppLaunch(it.id);
                }
            } catch (e) {}
            launcherRoot.closeRequested();
        }
    }

    function copyResult(val, customFormula) {
        copyProc.copyText(val);
        showToast("Copiado al portapapeles: " + val);
        calcView.addToHistory(customFormula !== undefined ? customFormula : searchBar.text.trim(), val);
        copyCloseTimer.restart();
    }

    function copyEmoji(ch, name) {
        copyProc.copyText(ch);
        showToast("Emoji copiado: " + ch + " (" + name + ")");
        copyCloseTimer.restart();
    }

    function setMode(mode) {
        if (launcherRoot.currentMode === mode) {
            searchBar.forceFocus();
            return;
        }
        launcherRoot.currentMode = mode;
        if (mode === "emojis") {
            emojiView.filterEmojis(searchBar.text.trim().toLowerCase());
        } else {
            filterContent();
        }
        searchBar.forceFocus();
    }

    Shortcut {
        sequence: "Ctrl+1"
        enabled: launcherRoot.visible
        onActivated: launcherRoot.setMode("apps")
    }

    Shortcut {
        sequence: "Ctrl+2"
        enabled: launcherRoot.visible
        onActivated: launcherRoot.setMode("calc")
    }

    Shortcut {
        sequence: "Ctrl+3"
        enabled: launcherRoot.visible
        onActivated: launcherRoot.setMode("emojis")
    }

    // ==========================================
    // 4. INTERFAZ VISUAL OBSIDIAN & CAD
    // ==========================================
    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 12
        spacing: 10

        LauncherHeader {
            Layout.fillWidth: true
            currentMode: launcherRoot.currentMode
            itemCountText: {
                if (launcherRoot.currentMode === "apps") {
                    return launcherRoot.filteredApps.length + (Colors.isAurora ? " resultados" : " ITEMS");
                } else if (launcherRoot.currentMode === "calc") {
                    return Colors.isAurora ? "Calculadora" : "MODO MATEMÁTICO";
                } else {
                    return emojiView.count + (Colors.isAurora ? " emojis" : " EMOJIS");
                }
            }
            onModeSelected: mode => launcherRoot.setMode(mode)
            onCloseRequested: launcherRoot.closeRequested()
        }

        LauncherSearchBar {
            id: searchBar
            Layout.fillWidth: true
            currentMode: launcherRoot.currentMode
            hasLiveMath: launcherRoot.liveMathResult !== null

            onTextChanged: {
                if (!launcherRoot.isResetting) {
                    launcherRoot.filterContent();
                }
            }

            onTabPressed: {
                if (searchBar.text === "") {
                    if (launcherRoot.currentMode === "apps") launcherRoot.setMode("calc");
                    else if (launcherRoot.currentMode === "calc") launcherRoot.setMode("emojis");
                    else launcherRoot.setMode("apps");
                } else if (launcherRoot.currentMode === "apps" && launcherRoot.filteredApps.length > 0) {
                    launcherRoot.selectedIndex = (launcherRoot.selectedIndex + 1) % launcherRoot.filteredApps.length;
                    appList.positionViewAtIndex(launcherRoot.selectedIndex, ListView.Contain);
                }
            }

            onBacktabPressed: {
                if (searchBar.text === "") {
                    if (launcherRoot.currentMode === "apps") launcherRoot.setMode("emojis");
                    else if (launcherRoot.currentMode === "emojis") launcherRoot.setMode("calc");
                    else launcherRoot.setMode("apps");
                } else if (launcherRoot.currentMode === "apps" && launcherRoot.filteredApps.length > 0) {
                    launcherRoot.selectedIndex = (launcherRoot.selectedIndex - 1 + launcherRoot.filteredApps.length) % launcherRoot.filteredApps.length;
                    appList.positionViewAtIndex(launcherRoot.selectedIndex, ListView.Contain);
                }
            }

            onNavigateDown: {
                if (launcherRoot.currentMode === "apps") {
                    var len = launcherRoot.filteredApps.length;
                    if (len > 0) {
                        launcherRoot.selectedIndex = (launcherRoot.selectedIndex + 1) % len;
                        appList.positionViewAtIndex(launcherRoot.selectedIndex, ListView.Contain);
                    }
                } else if (launcherRoot.currentMode === "emojis") {
                    emojiView.moveSelection(8);
                }
            }

            onNavigateUp: {
                if (launcherRoot.currentMode === "apps") {
                    var len = launcherRoot.filteredApps.length;
                    if (len > 0) {
                        launcherRoot.selectedIndex = (launcherRoot.selectedIndex - 1 + len) % len;
                        appList.positionViewAtIndex(launcherRoot.selectedIndex, ListView.Contain);
                    }
                } else if (launcherRoot.currentMode === "emojis") {
                    emojiView.moveSelection(-8);
                }
            }

            onPageDown: {
                if (launcherRoot.currentMode === "apps") {
                    var len = launcherRoot.filteredApps.length;
                    if (len > 0) {
                        launcherRoot.selectedIndex = Math.min(len - 1, launcherRoot.selectedIndex + 5);
                        appList.positionViewAtIndex(launcherRoot.selectedIndex, ListView.Contain);
                    }
                } else if (launcherRoot.currentMode === "emojis") {
                    emojiView.moveSelection(8);
                }
            }

            onPageUp: {
                if (launcherRoot.currentMode === "apps") {
                    if (launcherRoot.filteredApps.length > 0) {
                        launcherRoot.selectedIndex = Math.max(0, launcherRoot.selectedIndex - 5);
                        appList.positionViewAtIndex(launcherRoot.selectedIndex, ListView.Contain);
                    }
                } else if (launcherRoot.currentMode === "emojis") {
                    emojiView.moveSelection(-8);
                }
            }

            onNavigateRight: {
                if (launcherRoot.currentMode === "emojis") {
                    emojiView.moveSelection(1);
                }
            }

            onNavigateLeft: {
                if (launcherRoot.currentMode === "emojis") {
                    emojiView.moveSelection(-1);
                }
            }

            onPinSelectedRequested: launcherRoot.togglePinAtIndex(launcherRoot.selectedIndex)
            onSubmitRequested: launcherRoot.launchIndex(launcherRoot.currentMode === "emojis" ? emojiView.selectedIndex : launcherRoot.selectedIndex)
        }

        // CONTENEDOR DE VISTAS CON TRANSICIÓN SUAVE
        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true

            // VISTA 1: APLICACIONES (CON CÁLCULO E EMOJIS INLINE)
            ListView {
                id: appList
                anchors.fill: parent
                clip: true
                spacing: 3
                currentIndex: launcherRoot.selectedIndex
                highlightMoveDuration: AnimationService.isSnappy ? 90 : 140
                visible: opacity > 0.01
                opacity: launcherRoot.currentMode === "apps" ? 1.0 : 0.0
                Behavior on opacity { NumberAnimation { duration: AnimationService.contentFadeInDuration; easing.type: Easing.OutCubic } }

                model: launcherRoot.filteredApps

                delegate: AppResultDelegate {
                    width: appList.width
                    isSelected: launcherRoot.selectedIndex === index
                    onHovered: idx => { launcherRoot.selectedIndex = idx; }
                    onActivated: idx => launcherRoot.launchIndex(idx)
                    onPinToggled: idx => launcherRoot.togglePinAtIndex(idx)
                }
            }

            // VISTA 2: CALCULADORA DEDICADA
            CalculatorView {
                id: calcView
                anchors.fill: parent
                visible: opacity > 0.01
                opacity: launcherRoot.currentMode === "calc" ? 1.0 : 0.0
                Behavior on opacity { NumberAnimation { duration: AnimationService.contentFadeInDuration; easing.type: Easing.OutCubic } }

                expression: searchBar.text

                onCopyRequested: (val, formula) => launcherRoot.copyResult(val, formula)
                onChipInserted: val => {
                    if (val === "C") {
                        searchBar.text = "";
                    } else {
                        searchBar.text = searchBar.text + val;
                    }
                    searchBar.forceFocus();
                }
                onHistorySelected: (formula, result) => {
                    searchBar.text = formula;
                    launcherRoot.copyResult(result, formula);
                }
            }

            // VISTA 3: SELECTOR DE EMOJIS
            EmojiPickerView {
                id: emojiView
                anchors.fill: parent
                visible: opacity > 0.01
                opacity: launcherRoot.currentMode === "emojis" ? 1.0 : 0.0
                Behavior on opacity { NumberAnimation { duration: AnimationService.contentFadeInDuration; easing.type: Easing.OutCubic } }

                query: searchBar.text

                onEmojiSelected: em => {
                    if (em) launcherRoot.copyEmoji(em.char, em.name);
                }
            }
        }

        // BARRA INFERIOR DE ATAJOS
        Rectangle {
            Layout.fillWidth: true
            height: 22
            radius: Colors.radiusSm
            color: Colors.surfacePill
            border.color: Colors.border
            border.width: 1

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 10
                anchors.rightMargin: 10
                spacing: 8

                Text {
                    text: {
                        if (launcherRoot.currentMode === "apps") {
                            return "Enter Abrir  ·  Alt+P / Clic der. Fijar  ·  >Cmd  :Emoji  =Calc";
                        } else if (launcherRoot.currentMode === "calc") {
                            return "Enter Copiar resultado  ·  Tab Cambiar modo  ·  Esc Volver a Apps";
                        } else {
                            return "Flechas Navegar  ·  Enter Copiar emoji  ·  Esc Volver a Apps";
                        }
                    }
                    color: Colors.textDim
                    font.family: Colors.isAurora ? Colors.fontSans : Colors.fontMono
                    font.pixelSize: 9
                    Layout.fillWidth: true
                    elide: Text.ElideRight
                }

                Text {
                    text: "Ctrl+1/2/3  ·  Esc"
                    color: Colors.primary
                    opacity: 0.85
                    font.family: Colors.fontMono
                    font.pixelSize: 9
                }
            }
        }
    }

    // NOTIFICACIÓN FLOTANTE (TOAST DE COPIADO / FIJADO)
    Rectangle {
        id: toastPill
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 38
        anchors.horizontalCenter: parent.horizontalCenter
        height: 28
        width: toastRow.implicitWidth + 24
        radius: 14
        color: Colors.surfaceElevated
        border.color: Colors.primary
        border.width: 1
        z: 100

        visible: opacity > 0.01
        opacity: launcherRoot.toastVisible ? 1.0 : 0.0
        scale: launcherRoot.toastVisible ? 1.0 : 0.85

        Behavior on opacity { NumberAnimation { duration: 150 } }
        Behavior on scale { NumberAnimation { duration: 180; easing.type: Easing.OutBack; easing.overshoot: 1.15 } }

        Row {
            id: toastRow
            anchors.centerIn: parent
            spacing: 6

            Text {
                text: "󰄬"
                color: Colors.primary
                font.family: Colors.fontMono
                font.pixelSize: 11
                anchors.verticalCenter: parent.verticalCenter
            }

            Text {
                text: launcherRoot.toastMessage
                color: Colors.text
                font.family: Colors.fontSans
                font.pixelSize: 10
                font.bold: true
                anchors.verticalCenter: parent.verticalCenter
            }
        }
    }

    Component.onCompleted: {
        refreshApps(true);
        emojiView.resetState();
    }

    Timer {
        id: focusTimer
        interval: 35
        repeat: false
        onTriggered: searchBar.forceFocus()
    }

    onVisibleChanged: {
        if (visible) {
            launcherRoot.resetState();
        } else {
            copyCloseTimer.stop();
            focusTimer.stop();
        }
    }
}
