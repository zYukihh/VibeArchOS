import QtQuick
import Quickshell
import qs.services
import qs.components

// Monitor del sistema en vivo: CPU, RAM y temperatura con tarjetas sobrias,
// gráficas de línea ligeras y pie con carga, swap, procesos y núcleos.
PanelCard {
    id: card
    implicitWidth: 452
    spacing: 10

    readonly property color tempColor: SystemInfo.temp >= 80 ? Theme.error
        : (SystemInfo.temp >= 65 ? Theme.warning : Theme.success)

    function fmtUptime(sec) {
        const total = Math.max(0, Math.floor(Number(sec) || 0));
        const d = Math.floor(total / 86400);
        const h = Math.floor((total % 86400) / 3600);
        const m = Math.floor((total % 3600) / 60);
        if (d > 0)
            return d + "d " + h + "h";
        if (h > 0)
            return h + "h " + m + "m";
        return m + "m";
    }

    component StatTile: Rectangle {
        id: tile
        property string glyph: ""
        property string label: ""
        property string value: ""
        property real pct: 0
        property color accentColor: Theme.accent
        width: (card.width - card.padding * 2 - 16) / 3
        height: 86
        radius: Theme.radiusTile
        color: Theme.card
        border.width: 1
        border.color: Theme.line

        Row {
            x: 12
            y: 11
            spacing: 6

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: tile.glyph
                font.family: Theme.fontMono
                font.pixelSize: 10
                color: tile.accentColor
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: tile.label
                font.family: Theme.fontMono
                font.pixelSize: 8
                font.weight: Font.DemiBold
                font.letterSpacing: 1.0
                color: Theme.faint
            }
        }

        Text {
            x: 12
            y: 34
            text: tile.value
            font.family: Theme.fontSans
            font.pixelSize: 23
            font.weight: Font.DemiBold
            color: Theme.fg
        }

        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 12
            anchors.right: parent.right
            anchors.rightMargin: 12
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 10
            height: 2
            radius: 1
            color: Theme.track

            Rectangle {
                width: parent.width * Math.max(0, Math.min(1, tile.pct / 100))
                height: parent.height
                radius: 1
                color: tile.accentColor

                Behavior on width { NumberAnimation { duration: 280; easing.type: Easing.OutCubic } }
            }
        }
    }

    component ChartCard: Rectangle {
        id: chart
        property string title: ""
        property string value: ""
        property color accentColor: Theme.accent
        property var series: []
        width: (card.width - card.padding * 2 - 8) / 2
        height: 140
        radius: Theme.radiusTile
        color: Theme.card
        border.width: 1
        border.color: Theme.line

        onSeriesChanged: chartCanvas.requestPaint()
        onAccentColorChanged: chartCanvas.requestPaint()

        Connections {
            target: Theme
            function onFgChanged() { chartCanvas.requestPaint(); }
        }

        Item {
            x: 11
            y: 9
            width: parent.width - 22
            height: 18

            Text {
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                text: chart.title
                font.family: Theme.fontMono
                font.pixelSize: 8
                font.weight: Font.DemiBold
                font.letterSpacing: 1.0
                color: Theme.faint
            }
            Text {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                text: chart.value
                font.family: Theme.fontMono
                font.pixelSize: 10
                font.weight: Font.DemiBold
                color: chart.accentColor
            }
        }

        Canvas {
            id: chartCanvas
            x: 11
            y: 32
            width: parent.width - 22
            height: parent.height - 42
            antialiasing: true

            onWidthChanged: requestPaint()
            onHeightChanged: requestPaint()
            Component.onCompleted: requestPaint()

            onPaint: {
                const ctx = getContext("2d");
                const w = chartCanvas.width;
                const h = chartCanvas.height;
                const accent = chart.accentColor;
                const fg = Theme.fg;

                function rgba(c, a) {
                    return "rgba(" + Math.round(c.r * 255) + "," + Math.round(c.g * 255) + "," + Math.round(c.b * 255) + "," + a + ")";
                }

                ctx.clearRect(0, 0, w, h);

                // Rejilla horizontal muy tenue (25 / 50 / 75 %).
                ctx.strokeStyle = rgba(fg, 0.055);
                ctx.lineWidth = 1;
                for (let i = 1; i <= 3; i++) {
                    const gy = Math.round(h - (h * i / 4)) + 0.5;
                    ctx.beginPath();
                    ctx.moveTo(0, gy);
                    ctx.lineTo(w, gy);
                    ctx.stroke();
                }

                let values = [];
                const source = chart.series;
                if (source && source.length) {
                    for (let i = 0; i < source.length; i++)
                        values.push(Math.max(0, Math.min(100, Number(source[i]) || 0)));
                }
                if (values.length === 0)
                    values = [0];

                const points = [];
                for (let i = 0; i < values.length; i++) {
                    const px = values.length === 1 ? w : (i * w / (values.length - 1));
                    const py = h - (values[i] / 100) * (h - 6) - 3;
                    points.push({ x: px, y: py });
                }

                // Área degradada bajo la curva.
                const grad = ctx.createLinearGradient(0, 0, 0, h);
                grad.addColorStop(0, rgba(accent, 0.20));
                grad.addColorStop(1, rgba(accent, 0.0));
                ctx.beginPath();
                ctx.moveTo(points[0].x, h);
                for (let i = 0; i < points.length; i++)
                    ctx.lineTo(points[i].x, points[i].y);
                ctx.lineTo(points[points.length - 1].x, h);
                ctx.closePath();
                ctx.fillStyle = grad;
                ctx.fill();

                // Línea fina.
                ctx.beginPath();
                ctx.moveTo(points[0].x, points[0].y);
                for (let i = 1; i < points.length; i++)
                    ctx.lineTo(points[i].x, points[i].y);
                ctx.strokeStyle = rgba(accent, 0.95);
                ctx.lineWidth = 1.5;
                ctx.lineJoin = "round";
                ctx.lineCap = "round";
                ctx.stroke();

                // Punto actual.
                const last = points[points.length - 1];
                ctx.beginPath();
                ctx.arc(last.x, last.y, 2.5, 0, Math.PI * 2);
                ctx.fillStyle = rgba(accent, 1);
                ctx.fill();
            }
        }
    }

    component InfoCell: Rectangle {
        id: cell
        property string label: ""
        property string value: ""
        width: (card.width - card.padding * 2 - 18) / 4
        height: 46
        radius: Theme.radiusTile
        color: "transparent"
        border.width: 1
        border.color: Theme.line

        Text {
            x: 9
            y: 8
            text: cell.label
            font.family: Theme.fontMono
            font.pixelSize: 7
            font.weight: Font.DemiBold
            font.letterSpacing: 0.8
            color: Theme.faint
        }
        Text {
            x: 9
            y: 23
            text: cell.value
            font.family: Theme.fontSans
            font.pixelSize: 12
            font.weight: Font.Medium
            color: Theme.fgDim
        }
    }

    // ------------------------------- CABECERA -------------------------------
    Item {
        width: parent.width
        height: 38

        Rectangle {
            width: 34
            height: 34
            radius: Theme.radiusTile
            color: Theme.accentSoftBg
            border.width: 1
            border.color: Theme.accentBorder

            Text {
                anchors.centerIn: parent
                text: Icons.cpu
                font.family: Theme.fontMono
                font.pixelSize: 13
                color: Theme.accent
            }
        }

        Column {
            anchors.left: parent.left
            anchors.leftMargin: 44
            anchors.right: livePill.left
            anchors.rightMargin: 8
            anchors.verticalCenter: parent.verticalCenter
            spacing: 1

            Text {
                width: parent.width
                text: I18n.t("Monitor del sistema")
                elide: Text.ElideRight
                font.family: Theme.fontSans
                font.pixelSize: 15
                font.weight: Font.DemiBold
                color: Theme.fg
            }
            Text {
                width: parent.width
                text: (SystemInfo.host !== "" ? SystemInfo.host : (Quickshell.env("HOSTNAME") || "equipo"))
                    + " · " + I18n.t("encendido %1", card.fmtUptime(SystemInfo.uptime))
                elide: Text.ElideRight
                font.family: Theme.fontSans
                font.pixelSize: 10
                color: Theme.muted
            }
        }

        Rectangle {
            id: livePill
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            width: liveRow.implicitWidth + 16
            height: 22
            radius: Theme.radiusChip
            color: Theme.successSoft
            border.width: 1
            border.color: Theme.alpha(Theme.success, 0.28)

            Row {
                id: liveRow
                anchors.centerIn: parent
                spacing: 5

                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: 5
                    height: 5
                    radius: 2.5
                    color: Theme.success

                    SequentialAnimation on opacity {
                        loops: Animation.Infinite
                        running: true
                        NumberAnimation { from: 1.0; to: 0.3; duration: 950; easing.type: Easing.InOutSine }
                        NumberAnimation { from: 0.3; to: 1.0; duration: 950; easing.type: Easing.InOutSine }
                    }
                }
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: I18n.t("EN VIVO")
                    font.family: Theme.fontMono
                    font.pixelSize: 8
                    font.weight: Font.DemiBold
                    font.letterSpacing: 0.9
                    color: Theme.success
                }
            }
        }
    }

    // --------------------------------- TARJETAS --------------------------------
    Row {
        width: parent.width
        spacing: 8

        StatTile {
            glyph: Icons.cpu
            label: I18n.t("CPU")
            value: Math.round(SystemInfo.cpu) + "%"
            pct: SystemInfo.cpu
            accentColor: Theme.accent
        }
        StatTile {
            glyph: Icons.ram
            label: I18n.t("MEMORIA")
            value: Math.round(SystemInfo.ram) + "%"
            pct: SystemInfo.ram
            accentColor: Theme.secondary
        }
        StatTile {
            glyph: Icons.temp
            label: I18n.t("TEMPERATURA")
            value: (SystemInfo.temp > 0 ? SystemInfo.temp : "--") + "°C"
            pct: SystemInfo.temp
            accentColor: card.tempColor
        }
    }

    // --------------------------------- GRÁFICAS --------------------------------
    Row {
        width: parent.width
        spacing: 8

        ChartCard {
            title: I18n.t("CPU · 70 S")
            value: Math.round(SystemInfo.cpu) + "%"
            accentColor: Theme.accent
            series: SystemInfo.cpuHistory
        }

        ChartCard {
            title: I18n.t("RAM · 70 S")
            value: Math.round(SystemInfo.ram) + "%"
            accentColor: Theme.secondary
            series: SystemInfo.ramHistory
        }
    }

    // ----------------------------------- PIE ----------------------------------
    Row {
        width: parent.width
        spacing: 6

        InfoCell {
            label: I18n.t("CARGA 1 MIN")
            value: Number(SystemInfo.load1 || 0).toFixed(2)
        }
        InfoCell {
            label: I18n.t("SWAP")
            value: Math.round(SystemInfo.swap) + "%"
        }
        InfoCell {
            label: I18n.t("PROCESOS")
            value: String(SystemInfo.procs)
        }
        InfoCell {
            label: I18n.t("NÚCLEOS")
            value: SystemInfo.cores > 0 ? String(SystemInfo.cores) : "--"
        }
    }
}
