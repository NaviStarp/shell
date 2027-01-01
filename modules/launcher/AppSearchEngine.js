.pragma library

// ==============================================================================
// AppSearchEngine.js - Motor de indexado, búsqueda fuzzy/sin acentos y ranking
// ==============================================================================

function normalizeText(str) {
    return String(str || "")
        .toLowerCase()
        .normalize("NFD")
        .replace(/[\u0300-\u036f]/g, "")
        .trim();
}

function appendUniqueAliases(kwList, aliases) {
    for (var i = 0; i < aliases.length; i++) {
        if (kwList.indexOf(aliases[i]) === -1) {
            kwList.push(aliases[i]);
        }
    }
}

function buildAppList(rawApps) {
    if (!rawApps || rawApps.length === 0) return [];

    var list = [];
    try {
        for (var i = 0; i < rawApps.length; i++) {
            var app = rawApps[i];
            if (!app || app.noDisplay) continue;

            var appName = (app.name || app.id || "").trim();
            if (appName === "") continue;

            var idLow = (app.id || "").toLowerCase();
            var nameLow = appName.toLowerCase();
            var execLow = (app.execString || "").toLowerCase();

            var kwList = [];
            try {
                if (app.keywords) {
                    for (var k = 0; k < app.keywords.length; k++) {
                        var kw = (app.keywords[k] || "").toString().trim().toLowerCase();
                        if (kw && kwList.indexOf(kw) === -1) kwList.push(kw);
                    }
                }
            } catch (e) {}

            if (idLow.indexOf("vesktop") !== -1 || nameLow.indexOf("vesktop") !== -1 || execLow.indexOf("vesktop") !== -1) {
                appendUniqueAliases(kwList, ["discord", "disc", "vencord", "chat", "discord-desktop", "voip"]);
            }
            if (idLow.indexOf("brave") !== -1 || idLow.indexOf("zen") !== -1 || idLow.indexOf("firefox") !== -1 || idLow.indexOf("chromium") !== -1) {
                appendUniqueAliases(kwList, ["browser", "navegador", "internet", "web"]);
            }
            if (idLow.indexOf("ghostty") !== -1 || idLow.indexOf("foot") !== -1 || idLow.indexOf("kitty") !== -1 || idLow.indexOf("alacritty") !== -1 || idLow.indexOf("xterm") !== -1) {
                appendUniqueAliases(kwList, ["terminal", "consola", "shell", "bash"]);
            }
            if (idLow.indexOf("thunar") !== -1 || idLow.indexOf("nautilus") !== -1 || idLow.indexOf("dolphin") !== -1 || idLow.indexOf("yazi") !== -1) {
                appendUniqueAliases(kwList, ["files", "archivos", "explorador", "carpetas", "file manager"]);
            }
            if (idLow.indexOf("pavucontrol") !== -1) {
                appendUniqueAliases(kwList, ["audio", "volumen", "sound", "sonido", "pulseaudio", "pipewire"]);
            }
            if (idLow.indexOf("btop") !== -1 || idLow.indexOf("htop") !== -1) {
                appendUniqueAliases(kwList, ["task manager", "system monitor", "procesos", "ram", "cpu"]);
            }
            if (idLow.indexOf("nvim") !== -1 || idLow.indexOf("antigravity") !== -1 || idLow.indexOf("code") !== -1) {
                appendUniqueAliases(kwList, ["editor", "codigo", "code", "ide", "text editor"]);
            }

            var genericName = (app.genericName || "").trim();
            var comment = (app.comment || "").trim();
            var kwNormList = [];
            for (var kn = 0; kn < kwList.length; kn++) {
                var normKw = normalizeText(kwList[kn]);
                if (normKw) kwNormList.push(normKw);
            }

            list.push({
                "id": app.id,
                "name": appName,
                "genericName": genericName,
                "comment": comment,
                "icon": app.icon || "",
                "entry": app,
                "isCommand": false,
                "isCalculation": false,
                "isEmoji": false,
                "isPinned": false,
                "isRecent": false,
                "keywordList": kwList,
                "displayAlias": (idLow.indexOf("vesktop") !== -1) ? "Discord Client" : "",
                "_nameNorm": normalizeText(appName),
                "_idNorm": normalizeText(app.id),
                "_genericNorm": normalizeText(genericName),
                "_commentNorm": normalizeText(comment),
                "_kwNormList": kwNormList
            });
        }

        list.sort(function(a, b) {
            return a.name.localeCompare(b.name, undefined, { sensitivity: "base" });
        });
    } catch (e) {}

    return list;
}

function fuzzySubsequenceScore(qNorm, targetNorm) {
    if (!qNorm || !targetNorm || qNorm.length < 2 || qNorm.length > targetNorm.length) {
        return 0;
    }

    var qi = 0;
    var firstMatch = -1;
    var prevMatch = -1;
    var consecutive = 0;
    var boundaryHits = 0;

    for (var ti = 0; ti < targetNorm.length && qi < qNorm.length; ti++) {
        if (targetNorm.charCodeAt(ti) === qNorm.charCodeAt(qi)) {
            if (firstMatch === -1) firstMatch = ti;
            if (prevMatch !== -1 && ti === prevMatch + 1) consecutive++;
            if (ti === 0) {
                boundaryHits++;
            } else {
                var prevCh = targetNorm.charAt(ti - 1);
                if (prevCh === " " || prevCh === "-" || prevCh === "_" || prevCh === "/" || prevCh === ".") {
                    boundaryHits++;
                }
            }
            prevMatch = ti;
            qi++;
        }
    }

    if (qi < qNorm.length) return 0;

    var span = (prevMatch - firstMatch) + 1;
    var gapPenalty = Math.max(0, span - qNorm.length);
    var score = 190 + (consecutive * 28) + (boundaryHits * 24) + (firstMatch === 0 ? 35 : 0) - (gapPenalty * 8);
    if (score < 120) score = 120;
    if (score > 380) score = 380;
    return score;
}

function computeFrecencyBonus(appId, usageMap, recentIndex) {
    var entry = usageMap && appId ? usageMap[appId] : null;
    var countBoost = entry ? Math.min((entry.count || 0) * 14, 140) : 0;
    var recencyBoost = (recentIndex !== undefined && recentIndex >= 0) ? Math.max(0, 60 - (recentIndex * 3)) : 0;
    return countBoost + recencyBoost;
}

function scoreApp(app, qNorm, pinnedSet, usageMap, recentIndexMap) {
    var score = 0;
    var nameNorm = app._nameNorm || "";
    var idNorm = app._idNorm || "";
    var genericNorm = app._genericNorm || "";
    var commentNorm = app._commentNorm || "";
    var kwNormList = app._kwNormList || [];

    if (nameNorm === qNorm) {
        score = 1000;
    } else if (nameNorm.startsWith(qNorm)) {
        score = 850;
    } else if ((" " + nameNorm).indexOf(" " + qNorm) !== -1) {
        score = 760;
    } else {
        for (var k = 0; k < kwNormList.length; k++) {
            var kw = kwNormList[k];
            if (kw === qNorm) {
                score = Math.max(score, 740);
            } else if (kw.startsWith(qNorm)) {
                score = Math.max(score, 680);
            } else if (kw.indexOf(qNorm) !== -1) {
                score = Math.max(score, 460);
            }
        }
    }

    if (score === 0 && nameNorm.indexOf(qNorm) !== -1) score = 540;
    if (score === 0 && genericNorm.startsWith(qNorm)) score = 420;
    else if (score === 0 && genericNorm.indexOf(qNorm) !== -1) score = 320;
    if (score === 0 && idNorm.indexOf(qNorm) !== -1) score = 260;
    if (score === 0 && commentNorm.indexOf(qNorm) !== -1) score = 160;

    if (score === 0 && qNorm.length >= 2) {
        var fuzzyBest = fuzzySubsequenceScore(qNorm, nameNorm);
        for (var fk = 0; fk < kwNormList.length; fk++) {
            var kwFuzzy = fuzzySubsequenceScore(qNorm, kwNormList[fk]);
            if (kwFuzzy > fuzzyBest) fuzzyBest = kwFuzzy;
        }
        score = fuzzyBest;
    }

    if (score === 0) return 0;

    var pinBoost = (pinnedSet && pinnedSet[app.id]) ? 90 : 0;
    var recentIdx = recentIndexMap && recentIndexMap.hasOwnProperty(app.id) ? recentIndexMap[app.id] : -1;
    var frecencyBoost = computeFrecencyBonus(app.id, usageMap, recentIdx);

    return score + pinBoost + frecencyBoost;
}

function cloneWithFlags(app, isPinned, isRecent) {
    return {
        "id": app.id,
        "name": app.name,
        "genericName": app.genericName,
        "comment": app.comment,
        "icon": app.icon,
        "entry": app.entry,
        "isCommand": false,
        "isCalculation": false,
        "isEmoji": false,
        "isPinned": !!isPinned,
        "isRecent": !!isRecent,
        "keywordList": app.keywordList,
        "displayAlias": app.displayAlias
    };
}

function buildAppsViewResults(params) {
    var rawText = (params && params.rawText) ? String(params.rawText) : "";
    var allApps = (params && params.allApps) ? params.allApps : [];
    var liveMathResult = (params && params.liveMathResult !== undefined) ? params.liveMathResult : null;
    var pinnedApps = (params && params.pinnedApps) ? params.pinnedApps : [];
    var recentApps = (params && params.recentApps) ? params.recentApps : [];
    var usageMap = (params && params.usageMap) ? params.usageMap : {};
    var searchEmojisFn = (params && typeof params.searchEmojisFn === "function") ? params.searchEmojisFn : null;

    var trimmed = rawText.trim();
    var qLower = trimmed.toLowerCase();
    var qNorm = normalizeText(rawText);

    // 1. Prefijo explícito de comando: ">comando"
    if (trimmed.startsWith(">")) {
        var cmd = trimmed.substring(1).trim();
        return [{
            "id": "cmd-explicit",
            "name": cmd !== "" ? cmd : "Escribe un comando...",
            "cmdExec": cmd,
            "genericName": "Comando de sistema",
            "comment": cmd !== "" ? ("Enter para ejecutar '" + cmd + "' en segundo plano") : "Ej: >btop, >pkill firefox",
            "icon": "",
            "entry": null,
            "isCommand": true,
            "isCalculation": false,
            "isEmoji": false,
            "isPinned": false,
            "isRecent": false,
            "keywordList": [],
            "displayAlias": ""
        }];
    }

    var appById = {};
    for (var ai = 0; ai < allApps.length; ai++) {
        appById[allApps[ai].id] = allApps[ai];
    }

    var pinnedSet = {};
    for (var pi = 0; pi < pinnedApps.length; pi++) {
        if (pinnedApps[pi]) pinnedSet[pinnedApps[pi]] = true;
    }

    var recentIndexMap = {};
    for (var ri = 0; ri < recentApps.length; ri++) {
        if (recentApps[ri] && !recentIndexMap.hasOwnProperty(recentApps[ri])) {
            recentIndexMap[recentApps[ri]] = ri;
        }
    }

    var res = [];

    // 2. Búsqueda vacía: Fijadas -> Recientes (hasta 6) -> Resto alfabético
    if (qNorm === "") {
        var added = {};

        for (var p = 0; p < pinnedApps.length; p++) {
            var pId = pinnedApps[p];
            if (appById[pId] && !added[pId]) {
                res.push(cloneWithFlags(appById[pId], true, false));
                added[pId] = true;
            }
        }

        var recentCount = 0;
        for (var r = 0; r < recentApps.length && recentCount < 6; r++) {
            var rId = recentApps[r];
            if (appById[rId] && !added[rId]) {
                res.push(cloneWithFlags(appById[rId], false, true));
                added[rId] = true;
                recentCount++;
            }
        }

        for (var a0 = 0; a0 < allApps.length; a0++) {
            var baseApp = allApps[a0];
            if (!added[baseApp.id]) {
                res.push(cloneWithFlags(baseApp, false, false));
            }
        }

        return res;
    }

    // 3. Resultado matemático en vivo (ej. "15*8" o "=15*8")
    if (liveMathResult !== null) {
        res.push({
            "id": "calc-result",
            "name": "= " + liveMathResult.formatted,
            "genericName": "Cálculo Matemático",
            "comment": liveMathResult.formula + "  // Enter para copiar al portapapeles",
            "icon": "",
            "isCalculation": true,
            "isCommand": false,
            "isEmoji": false,
            "isPinned": false,
            "isRecent": false,
            "calcValue": liveMathResult.formatted,
            "formula": liveMathResult.formula
        });
    }

    // 4. Prefijo explícito de emoji: ":fuego" o "emoji:fuego"
    if (qLower.startsWith(":") || qLower.startsWith("emoji:")) {
        if (searchEmojisFn) {
            var eq = qNorm.replace(/^emoji:/, "").replace(/^:/, "").replace(/:$/, "").trim();
            var emMatches = searchEmojisFn(eq, "all", 10);
            for (var em = 0; em < emMatches.length; em++) {
                var emItem = emMatches[em];
                res.push({
                    "id": "emoji-" + emItem.code,
                    "name": emItem.name,
                    "genericName": emItem.code,
                    "comment": "Copiar emoji '" + emItem.char + "' al portapapeles",
                    "icon": "",
                    "isEmoji": true,
                    "isCalculation": false,
                    "isCommand": false,
                    "isPinned": false,
                    "isRecent": false,
                    "emojiChar": emItem.char,
                    "emojiName": emItem.name
                });
            }
        }
        return res;
    }

    // 5. Ranking de aplicaciones con acentos normalizados, fuzzy, fijadas y frecencia
    var scoredList = [];
    for (var i = 0; i < allApps.length; i++) {
        var it = allApps[i];
        var score = scoreApp(it, qNorm, pinnedSet, usageMap, recentIndexMap);
        if (score > 0) {
            scoredList.push({ "item": it, "score": score });
        }
    }

    scoredList.sort(function(a, b) {
        if (b.score !== a.score) return b.score - a.score;
        return a.item.name.localeCompare(b.item.name);
    });

    for (var s = 0; s < scoredList.length; s++) {
        var matched = scoredList[s].item;
        var isPin = !!pinnedSet[matched.id];
        var isRec = !isPin && recentIndexMap.hasOwnProperty(matched.id);
        res.push(cloneWithFlags(matched, isPin, isRec));
    }

    // 6. Emojis rápidos inline si la búsqueda tiene >= 2 caracteres y no es matemática
    if (qNorm.length >= 2 && !liveMathResult && searchEmojisFn) {
        var quickEmojis = searchEmojisFn(qNorm, "all", 3);
        for (var qe = 0; qe < quickEmojis.length; qe++) {
            var qeItem = quickEmojis[qe];
            res.push({
                "id": "emoji-" + qeItem.code,
                "name": qeItem.name,
                "genericName": qeItem.code,
                "comment": "Copiar emoji '" + qeItem.char + "' al portapapeles",
                "icon": "",
                "isEmoji": true,
                "isCalculation": false,
                "isCommand": false,
                "isPinned": false,
                "isRecent": false,
                "emojiChar": qeItem.char,
                "emojiName": qeItem.name
            });
        }
    }

    // 7. Comando directo fallback al final (si no hay cálculo activo)
    if (!liveMathResult) {
        res.push({
            "id": "cmd-" + qLower,
            "name": trimmed,
            "cmdExec": trimmed,
            "genericName": "Comando directo de sistema",
            "comment": "Enter para ejecutar '" + trimmed + "' en segundo plano",
            "icon": "",
            "entry": null,
            "isCommand": true,
            "isCalculation": false,
            "isEmoji": false,
            "isPinned": false,
            "isRecent": false,
            "keywordList": [],
            "displayAlias": ""
        });
    }

    return res;
}
