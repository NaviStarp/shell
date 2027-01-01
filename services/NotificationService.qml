pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Notifications
import "."

Item {
    id: service

    // ==========================================
    // NOTIFICATION STATE & SIGNALS
    // ==========================================
    // NOTA CLAVE: notificationList contiene ÚNICAMENTE objetos JavaScript con tipos primitivos
    // (strings, números, arrays de strings). NUNCA contiene punteros a QObjects C++ (notif, actions),
    // previniendo de raíz fallos de segmentación (SIGSEGV) cuando Quickshell libera memoria.
    property var notificationList: []
    property var incomingNotification: null
    property bool dndEnabled: false

    // Registro interno de notificaciones vivas para invocar acciones o descartar en D-Bus
    property var _activeNotifs: ({})

    signal notificationActivated(var notificationItem)

    function toggleDnd() {
        service.dndEnabled = !service.dndEnabled;
    }

    function pauseIncomingTimer() {
        incomingNotifTimer.stop();
    }

    function resumeIncomingTimer() {
        if (service.incomingNotification !== null) {
            incomingNotifTimer.restart();
        }
    }

    function dismissNotificationById(notifId) {
        if (service.incomingNotification && service.incomingNotification.id === notifId) {
            service.incomingNotification = null;
        }

        // Si la notificación C++ sigue viva en el servidor D-Bus, llamamos a dismiss()
        var liveNotif = service._activeNotifs[notifId];
        if (liveNotif) {
            try {
                if (typeof liveNotif.dismiss === "function") {
                    liveNotif.dismiss();
                }
            } catch(e) {}
            var copyMap = Object.assign({}, service._activeNotifs);
            delete copyMap[notifId];
            service._activeNotifs = copyMap;
        }

        // Eliminar del historial de la lista
        var copy = [];
        for (var i = 0; i < service.notificationList.length; i++) {
            if (service.notificationList[i].id !== notifId) {
                copy.push(service.notificationList[i]);
            }
        }
        service.notificationList = copy;
    }

    function dismissNotification(index) {
        if (index >= 0 && index < service.notificationList.length) {
            var item = service.notificationList[index];
            if (item && item.id !== undefined) {
                service.dismissNotificationById(item.id);
            }
        }
    }

    function invokeAction(notifId, actionIdentifier) {
        var liveNotif = service._activeNotifs[notifId];
        if (liveNotif && liveNotif.actions) {
            try {
                for (var a = 0; a < liveNotif.actions.length; a++) {
                    var act = liveNotif.actions[a];
                    if (act && act.identifier === actionIdentifier) {
                        if (typeof act.invoke === "function") {
                            act.invoke();
                        }
                        break;
                    }
                }
            } catch(e) {
                console.log("Error al invocar acción de notificación:", e);
            }
        }
        service.dismissNotificationById(notifId);
    }

    function activateNotification(notifItem) {
        if (!notifItem) return;

        var notifId = notifItem.id;
        var actionInvoked = false;

        // 1. Invocar acción por defecto si existe
        if (notifItem.actions && notifItem.actions.length > 0) {
            for (var a = 0; a < notifItem.actions.length; a++) {
                var act = notifItem.actions[a];
                if (act && (act.identifier === "default" || act.identifier === "open" || act.identifier === "activate")) {
                    service.invokeAction(notifId, act.identifier);
                    actionInvoked = true;
                    break;
                }
            }
            if (!actionInvoked && notifItem.actions.length > 0) {
                service.invokeAction(notifId, notifItem.actions[0].identifier);
                actionInvoked = true;
            }
        }

        // 2. Enfocar la ventana de la aplicación correspondiente en Sway
        var app = (notifItem.appName || notifItem.appIcon || "").toLowerCase().trim();
        var summary = (notifItem.summary || "").toLowerCase();

        if (app.includes("discord") || app.includes("vesktop") || summary.includes("discord")) {
            SwayService.exec("swaymsg '[app_id=\"(?i).*(vesktop|discord).*\"] focus' 2>/dev/null || swaymsg '[title=\"(?i).*discord.*\"] focus' 2>/dev/null");
        } else if (app.includes("zen") || app.includes("firefox") || app.includes("browser")) {
            SwayService.exec("swaymsg '[app_id=\"(?i).*(zen|firefox|chromium|chrome).*\"] focus' 2>/dev/null");
        } else if (app.includes("ghostty") || app.includes("terminal") || app.includes("kitty") || app.includes("alacritty")) {
            SwayService.exec("swaymsg '[app_id=\"(?i).*(ghostty|kitty|alacritty|foot).*\"] focus' 2>/dev/null");
        } else if (app.includes("spotify")) {
            SwayService.exec("swaymsg '[app_id=\"(?i).*spotify.*\"] focus' 2>/dev/null || swaymsg '[class=\"(?i).*spotify.*\"] focus' 2>/dev/null");
        } else if (app.includes("thunar") || app.includes("nautilus") || app.includes("file")) {
            SwayService.exec("swaymsg '[app_id=\"(?i).*(thunar|nautilus).*\"] focus' 2>/dev/null");
        } else if (app !== "" && app !== "sistema") {
            var cleanApp = app.replace(/[^a-z0-9_-]/g, "");
            SwayService.exec("swaymsg '[app_id=\"(?i).*" + cleanApp + ".*\"] focus' 2>/dev/null || swaymsg '[class=\"(?i).*" + cleanApp + ".*\"] focus' 2>/dev/null || swaymsg '[title=\"(?i).*" + cleanApp + ".*\"] focus' 2>/dev/null");
        }

        // 3. Descartar la notificación
        service.dismissNotificationById(notifId);

        // 4. Notificar a observadores para cerrar el panel si corresponde
        service.notificationActivated(notifItem);
    }

    function clearAllNotifications() {
        for (var id in service._activeNotifs) {
            var live = service._activeNotifs[id];
            if (live && typeof live.dismiss === "function") {
                try { live.dismiss(); } catch(e) {}
            }
        }
        service._activeNotifs = {};
        service.notificationList = [];
        service.incomingNotification = null;
    }

    Timer {
        id: incomingNotifTimer
        interval: 5000
        repeat: false
        onTriggered: service.incomingNotification = null
    }

    Process {
        id: notifSound
        command: ["canberra-gtk-play", "-i", "message", "-V", "-20", "-d", "quickshell-notification"]
    }

    // ==========================================
    // SERVIDOR D-BUS DE NOTIFICACIONES
    // ==========================================
    NotificationServer {
        id: notifServer
        actionsSupported: true
        imageSupported: true
        bodySupported: true
        bodyMarkupSupported: true
        persistenceSupported: true
        keepOnReload: true

        onNotification: notif => {
            if (!notif) return;

            notif.tracked = true;

            var notifId = notif.id;
            var appName = notif.appName ? String(notif.appName) : "Sistema";
            var summary = notif.summary ? String(notif.summary) : "";
            var body = notif.body ? String(notif.body) : "";
            var rawImage = notif.image ? String(notif.image) : "";
            var rawIcon = (notif.appIcon || notif.desktopEntry) ? String(notif.appIcon || notif.desktopEntry) : "";
            var timeout = notif.expireTimeout > 0 ? notif.expireTimeout : 4000;

            // Extraer acciones en objetos JavaScript puros y desacoplados del ciclo de vida C++
            var safeActions = [];
            if (notif.actions && notif.actions.length > 0) {
                for (var a = 0; a < notif.actions.length; a++) {
                    var act = notif.actions[a];
                    if (act) {
                        safeActions.push({
                            "identifier": act.identifier ? String(act.identifier) : "",
                            "text": act.text ? String(act.text) : "Ejecutar"
                        });
                    }
                }
            }

            var attachedImage = "";

            // Procesar icono vs imagen (soluciona iconos de aplicaciones Electron/Discord)
            if (rawImage.startsWith("image://icon/")) {
                var stripped = rawImage.replace("image://icon/", "");
                if (stripped.startsWith("/") && /\.(png|jpg|jpeg|webp|gif|bmp)$/i.test(stripped)) {
                    attachedImage = stripped;
                    rawImage = "";
                } else {
                    if (rawIcon === "") rawIcon = stripped;
                    rawImage = "";
                }
            } else if (rawIcon === "" && (appName.toLowerCase() === "discord" || appName.toLowerCase() === "vesktop")) {
                rawIcon = "discord";
            }

            if (attachedImage === "" && rawImage !== "") {
                var cleanPath = rawImage.replace(/^file:\/\//, "");
                if (cleanPath.startsWith("/") && /\.(png|jpg|jpeg|webp|gif|bmp)$/i.test(cleanPath)) {
                    attachedImage = cleanPath;
                }
            }

            // Registrar objeto C++ temporalmente para invocar acciones o descarte mientras viva
            service._activeNotifs[notifId] = notif;

            // Objeto 100% JavaScript seguro para los modelos de lista QML
            var notifItem = {
                "id": notifId,
                "appName": appName,
                "appIcon": rawIcon,
                "summary": summary,
                "body": body,
                "image": attachedImage,
                "actions": safeActions,
                "time": Qt.formatDateTime(new Date(), "hh:mm"),
                "timeout": timeout
            };

            // Detectar capturas externas
            if (attachedImage !== "" && (appName.toLowerCase().includes("captura") || summary.toLowerCase().includes("captura"))) {
                ScreenshotService.showToast(attachedImage);
            }

            // Insertar en historial de notificaciones
            var listCopy = service.notificationList.slice();
            listCopy.unshift(notifItem);
            // Limitar el historial a un máximo razonable (ej. 50 notificaciones)
            if (listCopy.length > 50) {
                listCopy = listCopy.slice(0, 50);
            }
            service.notificationList = listCopy;

            // Mostrar en Dynamic Island (Píldora Central) si DND no está activo
            if (!service.dndEnabled) {
                service.incomingNotification = notifItem;
                notifSound.running = true;
                incomingNotifTimer.interval = timeout;
                incomingNotifTimer.restart();
            }

            // Al cerrarse en el servidor D-Bus, limpiar referencia activa de forma segura
            notif.closed.connect(function() {
                var copyMap = Object.assign({}, service._activeNotifs);
                delete copyMap[notifId];
                service._activeNotifs = copyMap;

                if (service.incomingNotification && service.incomingNotification.id === notifId) {
                    service.incomingNotification = null;
                }
            });
        }
    }
}
