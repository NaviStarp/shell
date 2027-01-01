pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Item {
    id: root

    readonly property string configDir: (Quickshell.env("XDG_CONFIG_HOME") || (Quickshell.env("HOME") + "/.config")) + "/quickshell-config"
    readonly property string configPath: configDir + "/config.json"

    property alias barStyle: adapter.barStyle
    property alias animationStyle: adapter.animationStyle
    property alias theme: adapter.theme
    property alias pinnedApps: adapter.pinnedApps
    property alias recentApps: adapter.recentApps
    property bool loaded: false

    signal configLoaded()
    signal launcherStateChanged()

    function setBarStyle(style) {
        if (adapter.barStyle !== style) {
            adapter.barStyle = style;
            save();
        }
    }

    function setAnimationStyle(style) {
        if (adapter.animationStyle !== style) {
            adapter.animationStyle = style;
            save();
        }
    }

    function setTheme(themeId) {
        if (adapter.theme !== themeId) {
            adapter.theme = themeId;
            save();
        }
    }

    function getUsageMap() {
        try {
            var parsed = JSON.parse(adapter.appUsageJson || "{}");
            return (parsed && typeof parsed === "object" && !Array.isArray(parsed)) ? parsed : {};
        } catch(e) {
            return {};
        }
    }

    function isAppPinned(appId) {
        if (!appId) return false;
        for (var i = 0; i < adapter.pinnedApps.length; i++) {
            if (adapter.pinnedApps[i] === appId) return true;
        }
        return false;
    }

    function togglePinnedApp(appId) {
        if (!appId) return false;
        var next = [];
        var existed = false;
        for (var i = 0; i < adapter.pinnedApps.length; i++) {
            var id = adapter.pinnedApps[i];
            if (id === appId) {
                existed = true;
            } else {
                next.push(id);
            }
        }
        if (!existed) {
            next.push(appId);
        }
        adapter.pinnedApps = next;
        save();
        launcherStateChanged();
        return !existed;
    }

    function recordAppLaunch(appId) {
        if (!appId) return;
        var nextRecent = [appId];
        for (var i = 0; i < adapter.recentApps.length; i++) {
            var id = adapter.recentApps[i];
            if (id && id !== appId) {
                nextRecent.push(id);
                if (nextRecent.length >= 20) break;
            }
        }
        adapter.recentApps = nextRecent;

        var map = getUsageMap();
        var prev = map[appId] || { "count": 0, "lastUsed": 0 };
        map[appId] = {
            "count": (prev.count || 0) + 1,
            "lastUsed": Date.now()
        };

        var keys = Object.keys(map);
        if (keys.length > 100) {
            keys.sort(function(a, b) {
                return (map[b].lastUsed || 0) - (map[a].lastUsed || 0);
            });
            var pruned = {};
            for (var k = 0; k < 100; k++) {
                pruned[keys[k]] = map[keys[k]];
            }
            map = pruned;
        }

        adapter.appUsageJson = JSON.stringify(map);
        save();
        launcherStateChanged();
    }

    function save() {
        configFile.writeAdapter();
    }

    Process {
        id: ensureDirProc
        command: ["mkdir", "-p", root.configDir]
        onExited: (code, status) => {
            if (code === 0) {
                configFile.writeAdapter();
            }
        }
    }

    FileView {
        id: configFile
        path: root.configPath
        blockLoading: true
        watchChanges: true
        atomicWrites: true
        printErrors: false

        adapter: JsonAdapter {
            id: adapter
            property string barStyle: "three_pills"
            property string animationStyle: "fluid"
            property string theme: "aurora_dark"
            property list<string> pinnedApps: []
            property list<string> recentApps: []
            property string appUsageJson: "{}"
        }

        onLoaded: {
            root.loaded = true;
            root.configLoaded();
            root.launcherStateChanged();
        }

        onFileChanged: {
            reload();
            root.launcherStateChanged();
        }

        onLoadFailed: error => {
            if (error === FileViewError.FileNotFound) {
                if (!ensureDirProc.running) {
                    ensureDirProc.running = true;
                }
            }
        }

        onSaveFailed: error => {
            if (!ensureDirProc.running) {
                ensureDirProc.running = true;
            }
        }
    }
}
