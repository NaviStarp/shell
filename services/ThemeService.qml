pragma Singleton
import QtQuick
import "."
import "../theme"

Item {
    id: service

    // ==========================================
    // THEME STATE & DEFINITIONS
    // ==========================================
    // Temas disponibles:
    //   1. "aurora_dark"  -> Grafito cómodo #0d1014 + Verde Polar (default)
    //   2. "aurora_oled"  -> Negro puro #000000 + Verde Polar
    //   3. "aurora_light" -> Papel técnico #f6f7f5 + Verde Polar WCAG AA
    //   4. "obsidian"     -> Tema original Obsidian OLED
    function validTheme(t) {
        if (t === "aurora_dark" || t === "aurora_oled" || t === "aurora_light" || t === "obsidian") {
            return t;
        }
        return "aurora_dark";
    }

    readonly property string currentTheme: validTheme(ConfigService.theme)

    signal themeChanged(string newTheme)

    onCurrentThemeChanged: {
        Colors.applyTheme(currentTheme);
        themeChanged(currentTheme);
    }

    Component.onCompleted: {
        Colors.applyTheme(currentTheme);
    }

    readonly property var themesList: [
        { "id": "aurora_dark",  "name": "Aurora Dark",  "shortName": "Dark",     "icon": "󰖔" },
        { "id": "aurora_oled",  "name": "Aurora OLED",  "shortName": "OLED",     "icon": "󰽥" },
        { "id": "aurora_light", "name": "Aurora Light", "shortName": "Light",    "icon": "󰖨" },
        { "id": "obsidian",     "name": "Obsidian",     "shortName": "Obsidian", "icon": "󰌁" }
    ]

    readonly property string themeName: {
        for (var i = 0; i < themesList.length; i++) {
            if (themesList[i].id === currentTheme) return themesList[i].name;
        }
        return "Aurora Dark";
    }

    function setTheme(newTheme) {
        var t = (newTheme || "").trim().toLowerCase();
        if (t === "aurora_dark" || t === "aurora_oled" || t === "aurora_light" || t === "obsidian") {
            ConfigService.setTheme(t);
            Colors.applyTheme(t);
        }
    }

    function cycleTheme() {
        var next = "aurora_dark";
        switch (service.currentTheme) {
            case "aurora_dark":  next = "aurora_oled"; break;
            case "aurora_oled":  next = "aurora_light"; break;
            case "aurora_light": next = "obsidian"; break;
            case "obsidian":     next = "aurora_dark"; break;
            default:             next = "aurora_dark"; break;
        }
        service.setTheme(next);
        return service.currentTheme;
    }
}
