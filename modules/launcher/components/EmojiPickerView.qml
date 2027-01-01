import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import "../../../theme"
import "../EmojiData.js" as EmojiData
import "../AppSearchEngine.js" as SearchEngine

ColumnLayout {
    id: root

    property string query: ""
    property string selectedCategory: "all"
    property var filteredEmojis: []
    property int selectedIndex: 0
    readonly property int count: filteredEmojis.length

    signal emojiSelected(var emojiItem)

    function searchEmojis(q, category, limit) {
        var all = EmojiData.list || [];
        var matches = [];
        var maxItems = limit || 200;
        var qNorm = SearchEngine.normalizeText(q);

        for (var i = 0; i < all.length; i++) {
            var e = all[i];
            if (category && category !== "all" && e.cat !== category) continue;

            if (!qNorm || qNorm === "") {
                matches.push(e);
            } else {
                var match = false;
                if (SearchEngine.normalizeText(e.name).indexOf(qNorm) !== -1) match = true;
                else if (e.code.toLowerCase().indexOf(qNorm) !== -1) match = true;
                else if (e.char === q.trim()) match = true;
                else {
                    for (var k = 0; k < e.kw.length; k++) {
                        if (SearchEngine.normalizeText(e.kw[k]).indexOf(qNorm) !== -1) {
                            match = true;
                            break;
                        }
                    }
                }
                if (match) matches.push(e);
            }

            if (matches.length >= maxItems) break;
        }
        return matches;
    }

    function filterEmojis(q) {
        root.filteredEmojis = searchEmojis(q, root.selectedCategory, 200);
        root.selectedIndex = 0;
        if (emojiGrid.count > 0) {
            emojiGrid.positionViewAtIndex(0, GridView.Beginning);
        }
    }

    function resetState() {
        root.selectedCategory = "all";
        root.selectedIndex = 0;
        filterEmojis("");
    }

    function moveSelection(delta) {
        var len = root.filteredEmojis.length;
        if (len === 0) return;

        var next = root.selectedIndex;
        if (delta === 8) {
            if (next < len - 1) next = Math.min(next + 8, len - 1);
        } else if (delta === -8) {
            if (next >= 8) next -= 8;
        } else if (delta === 1) {
            next = (next + 1) % len;
        } else if (delta === -1) {
            next = (next - 1 + len) % len;
        }

        if (next !== root.selectedIndex) {
            root.selectedIndex = next;
            emojiGrid.positionViewAtIndex(root.selectedIndex, GridView.Contain);
        }
    }

    function activateSelected() {
        if (root.selectedIndex >= 0 && root.selectedIndex < root.filteredEmojis.length) {
            root.emojiSelected(root.filteredEmojis[root.selectedIndex]);
        }
    }

    spacing: 8

    // Selector de Categorías (Chips horizontales)
    ScrollView {
        Layout.fillWidth: true
        height: 28
        ScrollBar.horizontal.policy: ScrollBar.AlwaysOff
        ScrollBar.vertical.policy: ScrollBar.AlwaysOff

        Row {
            spacing: 6

            component CatChip: Rectangle {
                id: catChip
                property string catId: "all"
                property string emoji: ""
                property string label: ""
                property bool isSelected: root.selectedCategory === catId

                height: 24
                width: chipRow.implicitWidth + 16
                radius: 12
                color: isSelected ? Colors.primaryGlow : (catMouse.containsMouse ? Colors.hover : Colors.surfacePill)
                border.color: isSelected ? Colors.primary : Colors.border
                border.width: 1

                Row {
                    id: chipRow
                    anchors.centerIn: parent
                    spacing: 4

                    Text {
                        visible: catChip.emoji !== ""
                        text: catChip.emoji
                        font.family: Colors.fontEmoji
                        font.pixelSize: 11
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    Text {
                        text: catChip.label
                        color: catChip.isSelected ? Colors.primary : (catMouse.containsMouse ? Colors.text : Colors.textMuted)
                        font.family: Colors.fontSans
                        font.pixelSize: 10
                        font.bold: catChip.isSelected
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }

                MouseArea {
                    id: catMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        root.selectedCategory = catChip.catId;
                        root.filterEmojis(root.query.trim().toLowerCase());
                    }
                }
            }

            CatChip { catId: "all"; label: "Todos" }
            CatChip { catId: "smileys"; emoji: "😀"; label: "Caras" }
            CatChip { catId: "people"; emoji: "👍"; label: "Gestos" }
            CatChip { catId: "animals"; emoji: "🐶"; label: "Animales" }
            CatChip { catId: "food"; emoji: "🍔"; label: "Comida" }
            CatChip { catId: "travel"; emoji: "🚀"; label: "Viajes" }
            CatChip { catId: "objects"; emoji: "💡"; label: "Objetos" }
            CatChip { catId: "symbols"; emoji: "❤️"; label: "Símbolos" }
        }
    }

    // GridView de Emojis
    GridView {
        id: emojiGrid
        Layout.fillWidth: true
        Layout.fillHeight: true
        clip: true
        cellWidth: Math.floor(emojiGrid.width / 8)
        cellHeight: 46

        model: root.filteredEmojis

        delegate: Item {
            id: emojiCell
            required property var modelData
            required property int index

            readonly property bool isSelected: root.selectedIndex === index
            readonly property bool isHovered: cellMouse.containsMouse

            width: emojiGrid.cellWidth
            height: emojiGrid.cellHeight

            Rectangle {
                anchors.centerIn: parent
                width: parent.width - 4
                height: parent.height - 4
                radius: Colors.radiusSm
                color: emojiCell.isSelected ? Colors.surfaceElevated : (emojiCell.isHovered ? Colors.hover : Colors.surfacePill)
                border.color: emojiCell.isSelected ? Colors.primary : (emojiCell.isHovered ? Colors.borderHover : Colors.border)
                border.width: 1

                scale: cellMouse.pressed ? 0.90 : (emojiCell.isHovered ? 1.15 : 1.0)
                Behavior on scale { NumberAnimation { duration: 100; easing.type: Easing.OutBack; easing.overshoot: 1.15 } }

                Text {
                    anchors.centerIn: parent
                    text: emojiCell.modelData ? emojiCell.modelData.char : ""
                    font.family: Colors.fontEmoji
                    font.pixelSize: 24
                }
            }

            MouseArea {
                id: cellMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onEntered: root.selectedIndex = emojiCell.index
                onClicked: root.emojiSelected(emojiCell.modelData)
            }
        }
    }

    // Barra inferior con información del emoji seleccionado
    Rectangle {
        Layout.fillWidth: true
        height: 28
        radius: Colors.radiusSm
        color: Colors.surfacePill
        border.color: Colors.border
        border.width: 1

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 10
            anchors.rightMargin: 10

            readonly property var currentEmoji: {
                if (root.selectedIndex >= 0 && root.selectedIndex < root.filteredEmojis.length) {
                    return root.filteredEmojis[root.selectedIndex];
                }
                return null;
            }

            Text {
                text: parent.currentEmoji ? parent.currentEmoji.char : "󰞅"
                font.family: parent.currentEmoji ? Colors.fontEmoji : Colors.fontMono
                font.pixelSize: 18
                Layout.alignment: Qt.AlignVCenter
            }

            Text {
                text: parent.currentEmoji ? (parent.currentEmoji.name + " (" + parent.currentEmoji.code + ")") : "Seleccione o busque un emoji"
                color: Colors.text
                font.family: Colors.fontSans
                font.pixelSize: 10
                font.bold: true
                Layout.fillWidth: true
                elide: Text.ElideRight
            }

            Text {
                text: "Clic o Enter para copiar"
                color: Colors.primary
                font.family: Colors.isAurora ? Colors.fontSans : Colors.fontMono
                font.pixelSize: 9
            }
        }
    }
}
