import QtQuick
import qs.services
import qs.components

PanelCard {
    id: card
    implicitWidth: 328
    spacing: 10

    property int viewYear: new Date().getFullYear()
    property int viewMonth: new Date().getMonth()
    property date today: new Date()

    Timer {
        interval: 60000
        repeat: true
        running: true
        onTriggered: card.today = new Date()
    }

    readonly property int dim: new Date(card.viewYear, card.viewMonth + 1, 0).getDate()
    readonly property int firstOffset: (new Date(card.viewYear, card.viewMonth, 1).getDay() + 6) % 7
    readonly property real colWidth: card.width - card.padding * 2

    function monthTitle(y, m) {
        return I18n.monthYear(y, m);
    }

    function todayLabel() {
        return I18n.dateFooter(card.today);
    }

    function shiftMonth(delta) {
        let m = card.viewMonth + delta;
        let y = card.viewYear;
        while (m < 0) {
            m += 12;
            y -= 1;
        }
        while (m > 11) {
            m -= 12;
            y += 1;
        }
        card.viewYear = y;
        card.viewMonth = m;
    }

    function goToday() {
        const n = new Date();
        card.viewYear = n.getFullYear();
        card.viewMonth = n.getMonth();
        card.today = n;
    }

    // Cabecera: mes + navegación
    Item {
        width: parent.width
        height: 28

        Column {
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            spacing: 0

            Text {
                text: card.monthTitle(card.viewYear, card.viewMonth)
                font.family: Theme.fontSans
                font.pixelSize: 15
                font.weight: Font.DemiBold
                color: Theme.fg
            }
            Text {
                text: I18n.t("CALENDARIO")
                font.family: Theme.fontMono
                font.pixelSize: 8
                font.letterSpacing: 1.2
                color: Theme.faint
            }
        }

        Row {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            spacing: 2

            IconButton {
                glyph: Icons.chevronLeft
                size: 24
                iconSize: 11
                tint: Theme.muted
                onClicked: card.shiftMonth(-1)
            }
            TextButton {
                compact: true
                outlined: true
                label: I18n.t("Hoy")
                onClicked: card.goToday()
            }
            IconButton {
                glyph: Icons.chevronRight
                size: 24
                iconSize: 11
                tint: Theme.muted
                onClicked: card.shiftMonth(1)
            }
        }
    }

    Rectangle {
        width: parent.width
        height: 1
        color: Theme.line
    }

    // Días de la semana (lunes primero)
    Row {
        width: parent.width
        height: 18

        Repeater {
            model: I18n.weekInitials
            delegate: Text {
                required property string modelData
                width: card.colWidth / 7
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                height: 18
                text: modelData
                font.family: Theme.fontMono
                font.pixelSize: 8
                font.weight: Font.DemiBold
                color: Theme.faint
            }
        }
    }

    // Rejilla de 6 semanas
    Grid {
        id: grid
        width: parent.width
        columns: 7
        spacing: 0

        Repeater {
            model: 42

            delegate: Item {
                id: cell
                required property int index
                readonly property int rawDay: index - card.firstOffset + 1
                readonly property bool inMonth: rawDay >= 1 && rawDay <= card.dim
                readonly property int dayNumber: inMonth ? rawDay
                    : (rawDay < 1 ? new Date(card.viewYear, card.viewMonth, 0).getDate() + rawDay
                        : rawDay - card.dim)
                readonly property bool isToday: inMonth
                    && card.viewYear === card.today.getFullYear()
                    && card.viewMonth === card.today.getMonth()
                    && dayNumber === card.today.getDate()

                width: grid.width / 7
                height: 34

                Rectangle {
                    anchors.centerIn: parent
                    width: 28
                    height: 28
                    radius: Theme.radiusSmall
                    color: cell.isToday ? Theme.accent : (dayMouse.containsMouse && cell.inMonth ? Theme.hover : "transparent")

                    Behavior on color { ColorAnimation { duration: Theme.motionFast } }

                    Text {
                        anchors.centerIn: parent
                        text: String(cell.dayNumber)
                        font.family: Theme.fontSans
                        font.pixelSize: 11
                        font.weight: cell.isToday ? Font.DemiBold : Font.Normal
                        color: cell.isToday ? Theme.accentFg : (cell.inMonth ? Theme.fgDim : Theme.alpha(Theme.fg, 0.22))
                    }
                }

                MouseArea {
                    id: dayMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: cell.inMonth ? Qt.PointingHandCursor : Qt.ArrowCursor
                    onClicked: {
                        if (!cell.inMonth)
                            card.shiftMonth(cell.rawDay < 1 ? -1 : 1);
                    }
                }
            }
        }
    }

    Rectangle {
        width: parent.width
        height: 1
        color: Theme.line
    }

    Text {
        width: parent.width
        horizontalAlignment: Text.AlignHCenter
        text: card.todayLabel()
        font.family: Theme.fontSans
        font.pixelSize: 10
        color: Theme.muted
    }
}
