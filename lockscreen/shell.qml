import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import "theme"
import "components"

Scope {
    id: root

    // ==========================================
    // ESTADO DE LA PANTALLA DE BLOQUEO
    // ==========================================
    property bool entered: false
    property bool showAuth: false
    property bool isAuthenticating: false
    property bool authError: false
    property bool authSuccess: false
    property string activePassword: ""
    property string submittedPass: ""
    property bool capsLockOn: false

    onShowAuthChanged: {
        if (!showAuth) {
            root.activePassword = "";
            root.authError = false;
        }
    }

    // Timer de inactividad: regresa al reloj ambiental tras 20s sin actividad
    Timer {
        id: idleTimer
        interval: 20000
        repeat: false
        running: root.showAuth && root.activePassword.length === 0 && !root.isAuthenticating
        onTriggered: root.showAuth = false
    }

    // Disparador de la animación de entrada suave
    Timer {
        interval: 35
        running: true
        repeat: false
        onTriggered: root.entered = true
    }

    // Monitor de Bloqueo de Mayúsculas (Caps Lock)
    Process {
        id: capsProc
        command: ["sh", "-c", "cat /sys/class/leds/*::capslock/brightness 2>/dev/null | grep -q '1' && echo 1 || echo 0"]
        stdout: SplitParser {
            splitMarker: "\n"
            onRead: line => {
                root.capsLockOn = (line.trim() === "1");
            }
        }
    }

    Timer {
        interval: 400
        running: true
        repeat: true
        onTriggered: if (!capsProc.running) capsProc.running = true
    }

    // Proceso de autenticación seguro
    Process {
        id: authProc
        command: ["bash", Quickshell.shellDir + "/auth.sh"]
        stdinEnabled: true

        onStarted: write(root.submittedPass + "\n")

        onExited: (code, status) => {
            root.submittedPass = "";
            root.isAuthenticating = false;
            if (code === 0) {
                root.handleSuccess();
            } else {
                root.handleFailure();
            }
        }
    }

    // Comandos de energía del sistema
    Process {
        id: sysPower
        function exec(cmd) {
            command = ["sh", "-c", cmd];
            running = true;
        }
    }

    function submitAuth(pass) {
        if (root.isAuthenticating || root.authSuccess) return;
        if (!pass || pass.length === 0) return;

        root.authError = false;
        root.isAuthenticating = true;
        root.submittedPass = pass;
        authProc.running = true;
    }

    function handleSuccess() {
        root.authSuccess = true;
        root.authError = false;
        unlockTimer.restart();
    }

    function handleFailure() {
        root.authError = true;
        root.activePassword = "";
        idleTimer.restart();
        errorTimer.restart();
    }

    Timer {
        id: errorTimer
        interval: 1600
        repeat: false
        onTriggered: root.authError = false
    }

    Timer {
        id: unlockTimer
        interval: 240
        repeat: false
        onTriggered: {
            sessionLock.locked = false;
            killProc.terminate();
        }
    }

    Process {
        id: killProc
        function terminate() {
            command = ["kill", "-9", Quickshell.processId.toString()];
            running = true;
        }
    }

    // ==========================================
    // WAYLAND SESSION LOCK (ext-session-lock-v1)
    // ==========================================
    WlSessionLock {
        id: sessionLock
        locked: true

        surface: Component {
            WlSessionLockSurface {
                id: lockSurface
                color: Colors.backgroundPure

                FocusScope {
                    id: screenScope
                    anchors.fill: parent
                    focus: true

                    Component.onCompleted: passInput.forceActiveFocus()

                    Connections {
                        target: root
                        function onShowAuthChanged() {
                            if (root.showAuth) {
                                passInput.forceActiveFocus();
                                idleTimer.restart();
                            } else {
                                passInput.text = "";
                            }
                        }
                        function onAuthErrorChanged() {
                            if (root.authError) {
                                passInput.text = "";
                            }
                        }
                    }

                    // Interceptor invisible de teclado
                    TextInput {
                        id: passInput
                        anchors.fill: parent
                        opacity: 0
                        focus: true
                        text: root.activePassword

                        onTextChanged: {
                            if (root.activePassword !== text) {
                                root.activePassword = text;
                            }
                            if (text.length > 0 && !root.showAuth) {
                                root.showAuth = true;
                            }
                            idleTimer.restart();
                        }

                        Keys.onPressed: event => {
                            idleTimer.restart();
                            if (!root.showAuth) {
                                root.showAuth = true;
                                if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                                    event.accepted = true;
                                    return;
                                }
                                if (event.key === Qt.Key_Space && root.activePassword.length === 0) {
                                    event.accepted = true;
                                    return;
                                }
                            }
                        }

                        Keys.onReturnPressed: {
                            idleTimer.restart();
                            if (root.showAuth) {
                                root.submitAuth(root.activePassword);
                            } else {
                                root.showAuth = true;
                            }
                        }

                        Keys.onEnterPressed: {
                            idleTimer.restart();
                            if (root.showAuth) {
                                root.submitAuth(root.activePassword);
                            } else {
                                root.showAuth = true;
                            }
                        }

                        Keys.onEscapePressed: event => {
                            idleTimer.restart();
                            if (root.activePassword.length > 0) {
                                root.activePassword = "";
                                text = "";
                                root.authError = false;
                            } else {
                                root.showAuth = false;
                            }
                            event.accepted = true;
                        }
                    }

                    // Detector táctil / clic en pantalla completa
                    MouseArea {
                        id: screenMouseArea
                        anchors.fill: parent
                        z: 1
                        hoverEnabled: true

                        property real lastX: -1
                        property real lastY: -1

                        onClicked: {
                            idleTimer.restart();
                            if (!root.showAuth) {
                                root.showAuth = true;
                            }
                            passInput.forceActiveFocus();
                        }

                        onPositionChanged: mouse => {
                            if (!root.showAuth) {
                                if (lastX >= 0 && lastY >= 0) {
                                    var dx = mouse.x - lastX;
                                    var dy = mouse.y - lastY;
                                    if ((dx * dx + dy * dy) > 3600) {
                                        root.showAuth = true;
                                        idleTimer.restart();
                                        passInput.forceActiveFocus();
                                    }
                                }
                                lastX = mouse.x;
                                lastY = mouse.y;
                            } else {
                                idleTimer.restart();
                            }
                        }

                        onWheel: wheel => {
                            idleTimer.restart();
                            if (!root.showAuth) {
                                root.showAuth = true;
                                passInput.forceActiveFocus();
                            }
                        }
                    }

                    LockBackground {
                        entered: root.entered
                        showAuth: root.showAuth
                    }

                    LockStatusIndicators {
                        showAuth: root.showAuth
                        entered: root.entered
                        onPowerCommandRequested: cmd => sysPower.exec(cmd)
                    }

                    Item {
                        id: heroContainer
                        anchors.fill: parent
                        z: 2

                        LockClock {
                            id: lockClock
                            showAuth: root.showAuth
                            entered: root.entered
                            onUnlockRequested: {
                                idleTimer.restart();
                                root.showAuth = true;
                                passInput.forceActiveFocus();
                            }
                        }

                        LockPasswordCard {
                            anchors.top: lockClock.bottom
                            anchors.topMargin: root.showAuth ? 20 : 45
                            showAuth: root.showAuth
                            entered: root.entered
                            isAuthenticating: root.isAuthenticating
                            authError: root.authError
                            authSuccess: root.authSuccess
                            inputFocused: passInput.activeFocus
                            password: root.activePassword
                            capsLockOn: root.capsLockOn
                            onFocusInputRequested: passInput.forceActiveFocus()
                            onSubmitRequested: root.submitAuth(root.activePassword)
                        }
                    }
                }
            }
        }
    }
}
