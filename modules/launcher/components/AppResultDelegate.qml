import QtQuick
import Quickshell
import "../../../theme"

Rectangle {
    id: itemRoot

    required property var modelData
    required property int index
    property bool isSelected: false

    signal hovered(int idx)
    signal activated(int idx)
    signal pinToggled(int idx)

    function resolveIconSource(ico) {
        if (!ico) return "";
        var s = ico.trim();
        if (!s) return "";
        if (s.startsWith("/") || s.startsWith("file://")) {
            return s.startsWith("file://") ? s : ("file://" + s);
        }
        try {
            var p = Quickshell.iconPath(s);
            if (p && p.trim() !== "") return p;
        } catch(e) {}
        return "image://icon/" + s;
    }

    readonly property bool isHovered: itemMouse.containsMouse || pinMouse.containsMouse
    readonly property bool isCalc: itemRoot.modelData && itemRoot.modelData.isCalculation === true
    readonly property bool isEm: itemRoot.modelData && itemRoot.modelData.isEmoji === true
    readonly property bool isCmd: itemRoot.modelData && itemRoot.modelData.isCommand === true
    readonly property bool isPinned: itemRoot.modelData && itemRoot.modelData.isPinned === true
    readonly property bool isRecent: itemRoot.modelData && itemRoot.modelData.isRecent === true
    readonly property bool isApp: !isCalc && !isEm && !isCmd
    readonly property bool showPinBtn: isApp && (isPinned || isHovered || isSelected)
    readonly property string iconSrc: resolveIconSource((itemRoot.modelData && itemRoot.modelData.icon) ? itemRoot.modelData.icon : "")

    height: isCalc ? 50 : 44
    radius: Colors.radiusSm
    color: isSelected
        ? (isCalc ? Colors.primaryGlow : Colors.surfaceElevated)
        : (isHovered ? Colors.hover : (isCalc ? Colors.primarySubtle : "transparent"))

    border.color: isSelected
        ? Colors.primary
        : (isHovered ? Colors.borderHover : (isCalc ? Colors.borderEmerald : "transparent"))
    border.width: 1

    scale: itemMouse.pressed ? 0.985 : 1.0
    Behavior on scale { NumberAnimation { duration: itemMouse.pressed ? 50 : 120; easing.type: Easing.OutBack } }
    Behavior on color { ColorAnimation { duration: 80 } }
    Behavior on border.color { ColorAnimation { duration: 80 } }

    Rectangle {
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.margins: 6
        width: 2.5
        radius: 1
        color: Colors.primary
        visible: itemRoot.isSelected
    }

    Item {
        id: iconBox
        anchors.left: parent.left
        anchors.leftMargin: 12
        anchors.verticalCenter: parent.verticalCenter
        width: isCalc ? 30 : 26
        height: isCalc ? 30 : 26

        Rectangle {
            anchors.fill: parent
            radius: 6
            color: Colors.primaryGlow
            border.color: Colors.borderEmerald
            border.width: 1
            visible: itemRoot.isCalc

            Text {
                anchors.centerIn: parent
                text: "󰃬"
                font.family: Colors.fontMono
                font.pixelSize: 16
                color: Colors.primary
            }
        }

        Text {
            anchors.centerIn: parent
            visible: itemRoot.isEm
            text: (itemRoot.modelData && itemRoot.modelData.emojiChar) ? itemRoot.modelData.emojiChar : ""
            font.family: Colors.fontEmoji
            font.pixelSize: 22
        }

        Image {
            id: appImg
            anchors.fill: parent
            source: itemRoot.iconSrc
            sourceSize.width: 26
            sourceSize.height: 26
            fillMode: Image.PreserveAspectFit
            asynchronous: true
            visible: !itemRoot.isCalc && !itemRoot.isEm && status === Image.Ready
        }

        Text {
            anchors.centerIn: parent
            visible: !itemRoot.isCalc && !itemRoot.isEm && !appImg.visible
            text: (itemRoot.modelData && itemRoot.modelData.isCommand) ? "󰞷" : "󰣆"
            font.family: Colors.fontMono
            font.pixelSize: 15
            color: itemRoot.isSelected ? Colors.primary : Colors.textDim
        }
    }

    Column {
        id: textCol
        anchors.left: iconBox.right
        anchors.leftMargin: 12
        anchors.right: itemRoot.showPinBtn ? pinBtn.left : (recentBadge.visible ? recentBadge.left : actionTag.left)
        anchors.rightMargin: 10
        anchors.verticalCenter: parent.verticalCenter
        spacing: 2

        Row {
            width: parent.width
            spacing: 8

            Text {
                text: (itemRoot.modelData && itemRoot.modelData.name) ? itemRoot.modelData.name : ""
                textFormat: Text.PlainText
                color: itemRoot.isCalc ? Colors.primary : (itemRoot.isSelected ? Colors.text : Colors.textMuted)
                font.family: itemRoot.isCalc ? Colors.fontMono : Colors.fontSans
                font.pixelSize: itemRoot.isCalc ? 14 : 12
                font.bold: itemRoot.isSelected || itemRoot.isCalc
                elide: Text.ElideRight
            }

            Text {
                visible: itemRoot.modelData && ((itemRoot.modelData.displayAlias && itemRoot.modelData.displayAlias !== "") || (itemRoot.modelData.genericName && itemRoot.modelData.genericName !== ""))
                textFormat: Text.PlainText
                text: {
                    if (!itemRoot.modelData) return "";
                    var prefix = Colors.isAurora ? "· " : "// ";
                    if (itemRoot.modelData.displayAlias) return prefix + itemRoot.modelData.displayAlias;
                    if (itemRoot.modelData.genericName) return prefix + itemRoot.modelData.genericName;
                    return "";
                }
                color: (itemRoot.modelData && itemRoot.modelData.displayAlias) ? Colors.primary : Colors.textDim
                font.family: Colors.isAurora ? Colors.fontSans : Colors.fontMono
                font.pixelSize: 10
                elide: Text.ElideRight
                anchors.verticalCenter: parent.verticalCenter
            }
        }

        Text {
            width: parent.width
            visible: itemRoot.modelData && itemRoot.modelData.comment && itemRoot.modelData.comment !== ""
            textFormat: Text.PlainText
            text: (itemRoot.modelData && itemRoot.modelData.comment) ? itemRoot.modelData.comment : ""
            color: itemRoot.isCalc ? Colors.text : Colors.textDim
            font.family: (Colors.isAurora && !itemRoot.isCalc) ? Colors.fontSans : Colors.fontMono
            font.pixelSize: Colors.isAurora ? 10 : 9
            elide: Text.ElideRight
            maximumLineCount: 1
        }
    }

    Rectangle {
        id: recentBadge
        anchors.right: itemRoot.showPinBtn ? pinBtn.left : actionTag.left
        anchors.rightMargin: 6
        anchors.verticalCenter: parent.verticalCenter
        visible: itemRoot.isApp && itemRoot.isRecent && !itemRoot.isPinned
        width: recentTxt.implicitWidth + 10
        height: 18
        radius: Colors.radiusXs
        color: Colors.surfacePill
        border.color: Colors.border
        border.width: 1

        Text {
            id: recentTxt
            anchors.centerIn: parent
            text: Colors.isAurora ? "Reciente" : "RECIENTE"
            font.family: Colors.isAurora ? Colors.fontSans : Colors.fontMono
            font.pixelSize: Colors.isAurora ? 8 : 7
            font.letterSpacing: Colors.isAurora ? 0.0 : 0.5
            color: Colors.textDim
        }
    }

    Rectangle {
        id: pinBtn
        anchors.right: actionTag.left
        anchors.rightMargin: 6
        anchors.verticalCenter: parent.verticalCenter
        width: 22
        height: 20
        radius: Colors.radiusSm
        visible: itemRoot.showPinBtn
        z: 2
        color: itemRoot.isPinned
            ? Colors.primaryGlow
            : (pinMouse.containsMouse ? Colors.hover : "transparent")
        border.color: itemRoot.isPinned
            ? Colors.primary
            : (pinMouse.containsMouse ? Colors.borderHover : Colors.border)
        border.width: 1

        scale: pinMouse.pressed ? 0.90 : 1.0
        Behavior on scale { NumberAnimation { duration: 70 } }

        Text {
            anchors.centerIn: parent
            text: "󰐃"
            font.family: Colors.fontMono
            font.pixelSize: 10
            color: itemRoot.isPinned ? Colors.primary : (pinMouse.containsMouse ? Colors.text : Colors.textDim)
        }

        MouseArea {
            id: pinMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onEntered: itemRoot.hovered(itemRoot.index)
            onClicked: itemRoot.pinToggled(itemRoot.index)
        }
    }

    Rectangle {
        id: actionTag
        anchors.right: parent.right
        anchors.rightMargin: 12
        anchors.verticalCenter: parent.verticalCenter
        width: (itemRoot.isCalc || itemRoot.isEm) ? 68 : 58
        height: 20
        radius: Colors.radiusSm
        color: itemRoot.isSelected ? Colors.primaryGlow : "transparent"
        border.color: itemRoot.isSelected ? Colors.primary : Colors.border
        border.width: 1

        Text {
            anchors.centerIn: parent
            text: {
                if (itemRoot.isCalc || itemRoot.isEm) return Colors.isAurora ? "Copiar" : "COPIAR";
                if (itemRoot.isCmd) return Colors.isAurora ? "Ejecutar" : "RUN";
                return Colors.isAurora ? "Abrir" : "ABRIR";
            }
            font.family: Colors.isAurora ? Colors.fontSans : Colors.fontMono
            font.pixelSize: Colors.isAurora ? 9 : 8
            font.letterSpacing: Colors.isAurora ? 0.0 : 0.8
            font.weight: Font.DemiBold
            color: itemRoot.isSelected ? Colors.primary : Colors.textDim
        }
    }

    MouseArea {
        id: itemMouse
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        cursorShape: Qt.PointingHandCursor
        onEntered: itemRoot.hovered(itemRoot.index)
        onClicked: mouse => {
            if (mouse.button === Qt.RightButton) {
                if (itemRoot.isApp) itemRoot.pinToggled(itemRoot.index);
            } else {
                itemRoot.activated(itemRoot.index);
            }
        }
    }
}
