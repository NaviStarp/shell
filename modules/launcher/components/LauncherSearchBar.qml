import QtQuick
import QtQuick.Layouts
import "../../../theme"

Rectangle {
    id: root

    property string currentMode: "apps"
    property bool hasLiveMath: false
    property alias text: searchInput.text

    signal tabPressed()
    signal backtabPressed()
    signal navigateUp()
    signal navigateDown()
    signal navigateLeft()
    signal navigateRight()
    signal pageUp()
    signal pageDown()
    signal pinSelectedRequested()
    signal submitRequested()

    function forceFocus() {
        searchInput.forceActiveFocus();
    }

    height: 38
    radius: Colors.radiusMd
    color: Colors.surfacePill
    border.color: searchInput.activeFocus ? Colors.primary : Colors.border
    border.width: 1

    Behavior on border.color { ColorAnimation { duration: 120 } }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 12
        anchors.rightMargin: 12
        spacing: 10

        Rectangle {
            width: 4
            height: 4
            radius: 2
            color: searchInput.activeFocus ? Colors.primary : Colors.textDim
        }

        Text {
            text: {
                if (root.currentMode === "apps") {
                    var t = searchInput.text.trim().toLowerCase();
                    if (t.startsWith(">")) return "󰞷";
                    if (t.startsWith(":") || t.startsWith("emoji:")) return "󰞅";
                    if (root.hasLiveMath) return "󰃬";
                    return "󱓞";
                }
                if (root.currentMode === "calc") return "󰃬";
                return "󰞅";
            }
            color: searchInput.activeFocus ? Colors.primary : Colors.textMuted
            font.family: Colors.fontMono
            font.pixelSize: 13
        }

        TextInput {
            id: searchInput
            Layout.fillWidth: true
            color: Colors.text
            font.family: (Colors.isAurora && root.currentMode !== "calc") ? Colors.fontSans : Colors.fontMono
            font.pixelSize: 12
            clip: true
            selectByMouse: true

            Text {
                text: {
                    if (root.currentMode === "apps") {
                        return "Buscar apps, =cálculo, :emoji o >comando...";
                    } else if (root.currentMode === "calc") {
                        return "Escriba una operación (ej. 120*1.21, sqrt(144), 15% of 200, 2^8)...";
                    } else {
                        return "Buscar emojis por nombre o categoría (ej. fuego, risa, corazon)...";
                    }
                }
                color: Colors.textDim
                visible: !searchInput.text
                font.family: Colors.isAurora ? Colors.fontSans : Colors.fontMono
                font.pixelSize: 11
                opacity: searchInput.activeFocus ? 0.55 : 0.7
            }

            Keys.onPressed: event => {
                if ((event.modifiers & Qt.ControlModifier) && (event.key === Qt.Key_J || event.key === Qt.Key_N)) {
                    root.navigateDown();
                    event.accepted = true;
                } else if ((event.modifiers & Qt.ControlModifier) && (event.key === Qt.Key_K || event.key === Qt.Key_P)) {
                    root.navigateUp();
                    event.accepted = true;
                } else if ((event.modifiers & Qt.AltModifier) && event.key === Qt.Key_P) {
                    root.pinSelectedRequested();
                    event.accepted = true;
                } else if (event.key === Qt.Key_PageDown) {
                    root.pageDown();
                    event.accepted = true;
                } else if (event.key === Qt.Key_PageUp) {
                    root.pageUp();
                    event.accepted = true;
                }
            }

            Keys.onTabPressed: event => {
                root.tabPressed();
                event.accepted = true;
            }
            Keys.onBacktabPressed: event => {
                root.backtabPressed();
                event.accepted = true;
            }
            Keys.onDownPressed: event => {
                root.navigateDown();
                event.accepted = true;
            }
            Keys.onUpPressed: event => {
                root.navigateUp();
                event.accepted = true;
            }
            Keys.onRightPressed: event => {
                if (root.currentMode === "emojis") {
                    root.navigateRight();
                    event.accepted = true;
                } else {
                    event.accepted = false;
                }
            }
            Keys.onLeftPressed: event => {
                if (root.currentMode === "emojis") {
                    root.navigateLeft();
                    event.accepted = true;
                } else {
                    event.accepted = false;
                }
            }
            Keys.onReturnPressed: root.submitRequested()
            Keys.onEnterPressed: root.submitRequested()
        }

        Rectangle {
            width: 20
            height: 20
            radius: 10
            visible: searchInput.text !== ""
            color: clearMouse.containsMouse ? Colors.hover : "transparent"

            Text {
                anchors.centerIn: parent
                text: "󰅖"
                font.family: Colors.fontMono
                font.pixelSize: 10
                color: Colors.textMuted
            }

            MouseArea {
                id: clearMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    searchInput.text = "";
                    searchInput.forceActiveFocus();
                }
            }
        }
    }
}
