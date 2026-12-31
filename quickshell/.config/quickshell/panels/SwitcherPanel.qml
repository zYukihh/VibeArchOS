import QtQuick
import Quickshell
import Quickshell.Hyprland
import qs.services
import qs.components

PanelCard {
    id: card
    implicitWidth: 520
    spacing: 8
    focus: true

    property int selected: 0
    readonly property var windows: {
        const list = Hyprland.toplevels.values || [];
        const out = [];
        for (let i = 0; i < list.length; i++) {
            if (list[i])
                out.push(list[i]);
        }
        out.sort((a, b) => {
            if (a.activated !== b.activated)
                return a.activated ? -1 : 1;
            return Number(a.workspace?.id || 0) - Number(b.workspace?.id || 0);
        });
        return out;
    }

    function initialFocus() {
        card.forceActiveFocus();
    }

    function focusWindow(t) {
        if (!t)
            return;
        const addr = String(t.address || "");
        if (addr === "")
            return;
        const full = addr.startsWith("0x") ? addr : "0x" + addr;
        ShellState.closePanel();
        Hyprland.dispatch('hl.dsp.focus({ window = "address:' + full + '" })');
    }

    Keys.onEscapePressed: event => {
        ShellState.closePanel();
        event.accepted = true;
    }
    Keys.onDownPressed: event => {
        if (card.windows.length > 0)
            card.selected = Math.min(card.windows.length - 1, card.selected + 1);
        event.accepted = true;
    }
    Keys.onUpPressed: event => {
        if (card.windows.length > 0)
            card.selected = Math.max(0, card.selected - 1);
        event.accepted = true;
    }
    Keys.onReturnPressed: event => {
        card.focusWindow(card.windows[card.selected]);
        event.accepted = true;
    }
    Keys.onEnterPressed: event => {
        card.focusWindow(card.windows[card.selected]);
        event.accepted = true;
    }

    // Cabecera
    Item {
        width: parent.width
        height: 24

        Text {
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            text: I18n.t("Ventanas")
            font.family: Theme.fontSans
            font.pixelSize: 15
            font.weight: Font.DemiBold
            color: Theme.fg
        }
        Text {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            text: I18n.t("↑ ↓ MOVER  ·  INTRO ENFOCAR  ·  ESC CERRAR")
            font.family: Theme.fontMono
            font.pixelSize: 8
            font.letterSpacing: 0.7
            color: Theme.faint
        }
    }

    Item {
        visible: card.windows.length === 0
        width: parent.width
        height: 90

        Text {
            anchors.centerIn: parent
            text: I18n.t("No hay ventanas abiertas")
            font.family: Theme.fontSans
            font.pixelSize: 12
            color: Theme.muted
        }
    }

    Flickable {
        id: flick
        visible: card.windows.length > 0
        width: parent.width
        height: Math.min(contentHeight, 420)
        contentWidth: width
        contentHeight: winCol.implicitHeight
        interactive: contentHeight > height
        boundsBehavior: Flickable.StopAtBounds
        clip: true

        Column {
            id: winCol
            width: flick.width
            spacing: 4

            Repeater {
                model: card.windows

                delegate: Rectangle {
                    id: winRow
                    required property var modelData
                    required property int index
                    readonly property bool selected: card.selected === winRow.index
                    readonly property bool active: winRow.modelData.activated === true
                    width: winCol.width
                    height: 44
                    radius: Theme.radiusControl
                    color: winRow.selected ? Theme.accentSoftBg
                        : (winMouse.containsMouse ? Theme.hoverStrong : Theme.card)
                    border.width: 1
                    border.color: winRow.selected ? Theme.accentBorder : Theme.line

                    Behavior on color { ColorAnimation { duration: Theme.motionFast } }
                    Behavior on border.color { ColorAnimation { duration: Theme.motionFast } }

                    Row {
                        anchors.fill: parent
                        anchors.leftMargin: 8
                        anchors.rightMargin: 11
                        spacing: 9

                        Rectangle {
                            anchors.verticalCenter: parent.verticalCenter
                            width: 26
                            height: 26
                            radius: Theme.radiusChip
                            color: winRow.active ? Theme.accentSoftBg : Theme.alpha(Theme.fg, 0.04)

                            Text {
                                anchors.centerIn: parent
                                text: winRow.active ? Icons.apps : Icons.terminal
                                font.family: Theme.fontMono
                                font.pixelSize: 11
                                color: winRow.active ? Theme.accent : Theme.muted
                            }
                        }

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            width: parent.width - 26 - 54 - 18
                            text: String(winRow.modelData.title || I18n.t("Sin título"))
                            elide: Text.ElideRight
                            font.family: Theme.fontSans
                            font.pixelSize: 12
                            font.weight: winRow.active ? Font.DemiBold : Font.Normal
                            color: winRow.active ? Theme.fg : Theme.fgDim
                        }

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            width: 54
                            horizontalAlignment: Text.AlignRight
                            text: "WS " + String(winRow.modelData.workspace?.id ?? "?")
                            font.family: Theme.fontMono
                            font.pixelSize: 8
                            color: winRow.selected ? Theme.accent : Theme.faint
                        }
                    }

                    MouseArea {
                        id: winMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onEntered: card.selected = winRow.index
                        onClicked: card.focusWindow(winRow.modelData)
                    }
                }
            }
        }
    }
}
