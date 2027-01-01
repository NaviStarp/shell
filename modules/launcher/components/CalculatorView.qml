import QtQuick
import QtQuick.Layouts
import "../../../theme"
import "../MathEngine.js" as MathEngine

ColumnLayout {
    id: root

    property string expression: ""
    property var history: []
    readonly property var liveResult: MathEngine.evaluateMath(expression)

    signal copyRequested(string value, string formula)
    signal chipInserted(string value)
    signal historySelected(string formula, string result)

    function evaluate(rawText) {
        return MathEngine.evaluateMath(rawText);
    }

    function addToHistory(formula, result) {
        var hist = root.history.slice();
        hist.unshift({
            "formula": formula,
            "result": result
        });
        if (hist.length > 8) hist.pop();
        root.history = hist;
    }

    spacing: 10

    // Pantalla Hero de Resultado
    Rectangle {
        Layout.fillWidth: true
        height: 84
        radius: Colors.radiusMd
        color: Colors.surfacePill
        border.color: root.liveResult ? Colors.primary : Colors.border
        border.width: 1

        Behavior on border.color { ColorAnimation { duration: 140 } }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 12
            spacing: 4

            RowLayout {
                Layout.fillWidth: true

                Text {
                    text: root.liveResult ? (root.liveResult.formula + " =") : (Colors.isAurora ? "Fórmula" : "FÓRMULA MATEMÁTICA")
                    color: Colors.textDim
                    font.family: (Colors.isAurora && !root.liveResult) ? Colors.fontSans : Colors.fontMono
                    font.pixelSize: 10
                    Layout.fillWidth: true
                    elide: Text.ElideRight
                }

                Rectangle {
                    height: 22
                    width: copyBtnRow.implicitWidth + 14
                    radius: 11
                    color: copyBtnMouse.containsMouse ? Colors.hover : Colors.primaryGlow
                    border.color: Colors.primary
                    border.width: 1
                    visible: root.liveResult !== null

                    scale: copyBtnMouse.pressed ? 0.92 : 1.0
                    Behavior on scale { NumberAnimation { duration: 80 } }

                    Row {
                        id: copyBtnRow
                        anchors.centerIn: parent
                        spacing: 4

                        Text {
                            text: "󰆏"
                            color: Colors.primary
                            font.family: Colors.fontMono
                            font.pixelSize: 10
                            anchors.verticalCenter: parent.verticalCenter
                        }

                        Text {
                            text: Colors.isAurora ? "Copiar" : "COPIAR"
                            color: Colors.primary
                            font.family: Colors.isAurora ? Colors.fontSans : Colors.fontMono
                            font.pixelSize: 9
                            font.bold: true
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }

                    MouseArea {
                        id: copyBtnMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            if (root.liveResult) {
                                root.copyRequested(root.liveResult.formatted, root.expression.trim());
                            }
                        }
                    }
                }
            }

            Text {
                text: root.liveResult ? root.liveResult.formatted : (root.expression === "" ? "0" : (Colors.isAurora ? "Expresión incompleta" : "[ Expresión incompleta ]"))
                color: root.liveResult ? Colors.primary : (root.expression === "" ? Colors.textDim : Colors.textMuted)
                font.family: (Colors.isAurora && !root.liveResult && root.expression !== "") ? Colors.fontSans : Colors.fontMono
                font.pixelSize: (!root.liveResult && root.expression !== "" && Colors.isAurora) ? 18 : 26
                font.bold: true
                Layout.fillWidth: true
                elide: Text.ElideRight
            }
        }
    }

    // Barra de Botones de Acceso Rápido Matemático (Chips)
    RowLayout {
        Layout.fillWidth: true
        spacing: 6

        component CalcChip: Rectangle {
            id: chip
            property string symbol: ""
            property string insertValue: symbol

            height: 26
            Layout.fillWidth: true
            radius: Colors.radiusSm
            color: chipMouse.containsMouse ? Colors.hover : Colors.surfacePill
            border.color: chipMouse.containsMouse ? Colors.borderEmerald : Colors.border
            border.width: 1

            scale: chipMouse.pressed ? 0.90 : (chipMouse.containsMouse ? 1.05 : 1.0)
            Behavior on scale { NumberAnimation { duration: 90; easing.type: Easing.OutBack } }

            Text {
                anchors.centerIn: parent
                text: chip.symbol
                color: chipMouse.containsMouse ? Colors.primary : Colors.text
                font.family: Colors.fontMono
                font.pixelSize: 11
                font.bold: true
            }

            MouseArea {
                id: chipMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.chipInserted(chip.insertValue)
            }
        }

        CalcChip { symbol: "+"; insertValue: " + " }
        CalcChip { symbol: "−"; insertValue: " - " }
        CalcChip { symbol: "×"; insertValue: " * " }
        CalcChip { symbol: "÷"; insertValue: " / " }
        CalcChip { symbol: "^"; insertValue: "^" }
        CalcChip { symbol: "√"; insertValue: "sqrt(" }
        CalcChip { symbol: "%"; insertValue: "%" }
        CalcChip { symbol: "( )"; insertValue: "(" }
        CalcChip { symbol: "π"; insertValue: "pi" }
        CalcChip { symbol: "e"; insertValue: "e" }
        CalcChip { symbol: "C"; insertValue: "C" }
    }

    Text {
        text: Colors.isAurora ? "Historial reciente" : "HISTORIAL DE CÁLCULOS"
        color: Colors.textDim
        font.family: Colors.isAurora ? Colors.fontSans : Colors.fontMono
        font.pixelSize: 10
        font.bold: true
        font.letterSpacing: Colors.isAurora ? 0.0 : 0.8
    }

    ListView {
        id: historyList
        Layout.fillWidth: true
        Layout.fillHeight: true
        clip: true
        spacing: 3
        model: root.history

        delegate: Rectangle {
            required property var modelData
            required property int index

            width: historyList.width
            height: 32
            radius: Colors.radiusSm
            color: hMouse.containsMouse ? Colors.surfaceElevated : Colors.surfacePill
            border.color: hMouse.containsMouse ? Colors.borderEmerald : Colors.border
            border.width: 1

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 10
                anchors.rightMargin: 10

                Text {
                    text: modelData.formula
                    color: Colors.textMuted
                    font.family: Colors.fontMono
                    font.pixelSize: 11
                    Layout.fillWidth: true
                    elide: Text.ElideRight
                }

                Text {
                    text: "= " + modelData.result
                    color: Colors.primary
                    font.family: Colors.fontMono
                    font.pixelSize: 12
                    font.bold: true
                }
            }

            MouseArea {
                id: hMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.historySelected(modelData.formula, modelData.result)
            }
        }

        Item {
            anchors.centerIn: parent
            visible: root.history.length === 0

            Text {
                anchors.centerIn: parent
                text: "No hay cálculos recientes. Escriba una operación para calcular."
                color: Colors.textDim
                font.family: Colors.isAurora ? Colors.fontSans : Colors.fontMono
                font.pixelSize: 10
            }
        }
    }
}
