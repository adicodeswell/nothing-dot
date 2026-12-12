import QtQuick
import QtQuick.Effects
import QtQuick.Shapes
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Hyprland
import Quickshell.Networking
import Quickshell.Services.UPower
import Quickshell.Wayland
import qs
import qs.components
import qs.services
import qs.settings

// бар: пилюля у левого края или сверху — Theme.state.barAt. Первым знак (кольцо из 16 точек) — лаунчер, центр краснеет,
// пока запись или микрофон. Воркспейсы точками, заголовок окна, часы Doto по центру, трей последним — клик открывает быстрые настройки.
// Сбоку всё столбиком, сверху — строкой. Что в трее и в каком порядке, есть ли заголовок — Theme.state (настройки, раздел BAR)
PanelWindow {
    id: root

    signal markClicked
    signal trayClicked
    signal powerClicked
    signal clockClicked

    readonly property bool vert: Theme.state.barAt !== "top" // всё, кроме top (и неизвестное), — слева
    anchors { left: true; right: !vert; top: true; bottom: vert }
    implicitWidth: Math.ceil(62 * Theme.s)  // сбоку (4 + 54 + 4, symmetric)
    implicitHeight: Math.ceil(76 * Theme.s) // сверху
    color: "transparent"
    WlrLayershell.namespace: "glyph-bar"
    WlrLayershell.layer: WlrLayer.Top
    exclusiveZone: root.locked ? (root.vert ? root.implicitWidth : root.implicitHeight) : 0

    readonly property bool locked: Theme.state.barLocked !== false
    onLockedChanged: {
        if (!locked) {
            dwellTimer.stop();
            leaveTimer.stop();
            root.hoveredBar = false;
        }
    }
    property bool hoveredBar: false
    readonly property bool barHovered: (topHov?.hovered ?? false) || (pillHov?.hovered ?? false)
    onBarHoveredChanged: {
        if (barHovered) {
            leaveTimer.stop();
            if (!root.hoveredBar && !root.locked && !root.vert) dwellTimer.restart();
        } else {
            dwellTimer.stop();
            if (root.hoveredBar && !root.locked) leaveTimer.restart();
        }
    }

    readonly property bool revealed: root.vert ? root.locked : (root.locked || hoveredBar || pop.visible)
    property real t: root.revealed ? 1 : 0
    Behavior on t { NumberAnimation { duration: 250; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.glide } }

    Timer { id: dwellTimer; interval: 100; onTriggered: if (!root.vert) root.hoveredBar = true }
    Timer { id: leaveTimer; interval: 600; onTriggered: if (!root.locked) root.hoveredBar = false }

    readonly property real sW: (pill.width + 48) * Theme.s
    readonly property real sX: Math.max(0, (root.width - sW) / 2)
    readonly property real sH: Math.ceil((pill.y + pill.height + 20) * Theme.s)

    mask: Region {
        x: root.vert ? 0 : (root.revealed ? root.sX : 0)
        y: 0
        width: root.vert ? (root.locked ? root.width : 0) : (root.revealed ? root.sW : root.width)
        height: root.vert ? (root.locked ? root.height : 0) : (root.revealed ? root.sH : 12)
    }

    readonly property int active: Hyprland.focusedWorkspace?.id ?? 0
    // шесть точек, больше — если занят или открыт дальний
    readonly property int count: Math.min(10, Math.max(6, active, ...Hyprland.workspaces.values.filter(w => w.toplevels.values.length).map(w => w.id)))
    readonly property var top: ToplevelManager.activeToplevel
    readonly property var bat: UPower.displayDevice
    readonly property var wifi: Networking.devices.values.find(d => d.type === DeviceType.Wifi) ?? null

    // hyprland 0.56 с lua: dispatch принимает lua-выражение
    function go(ws) {
        const num = Number(ws);
        if (!isNaN(num)) {
            Hyprland.dispatch(`hl.dsp.focus({ workspace = ${Math.round(num)} })`);
        } else {
            Hyprland.dispatch(`hl.dsp.focus({ workspace = "${ws}" })`);
        }
    }

    function stepWs(delta) {
        const current = root.active || 1;
        const target = Math.max(1, Math.min(root.count, current + delta));
        if (target !== current) {
            root.go(target);
        }
    }

    property real scrollAcc: 0
    Timer { id: wheelResetT; interval: 350; onTriggered: root.scrollAcc = 0 }
    function onBarWheel(e) {
        wheelResetT.restart();
        let dy = e.angleDelta.y;
        let dx = e.angleDelta.x;
        if (dy === 0 && dx === 0) {
            dy = e.pixelDelta.y;
            dx = e.pixelDelta.x;
        }
        if (e.inverted) {
            dy = -dy;
            dx = -dx;
        }
        let val = 0;
        if (Math.abs(dy) >= Math.abs(dx)) {
            val = -dy; // scrolling down/away: dy < 0 -> val > 0 (+1, next ws); dy > 0 -> val < 0 (-1, prev ws)
        } else {
            val = dx;  // scrolling right: dx > 0 -> val > 0 (+1, next ws); dx < 0 -> val < 0 (-1, prev ws)
        }
        if (val === 0) return;
        if (root.scrollAcc * val < 0) root.scrollAcc = 0;
        root.scrollAcc += val;
        if (Math.abs(root.scrollAcc) >= 50) {
            root.stepWs(Math.sign(root.scrollAcc));
            root.scrollAcc = 0;
        }
    }

    property string activeSpecial: Hyprland.focusedMonitor?.lastIpcObject?.specialWorkspace?.name ?? ""
    Connections {
        target: Hyprland
        function onRawEvent(e) {
            if (e.name === "activespecial") {
                const parts = e.data.split(",");
                const mon = parts[1] ?? "";
                if (!mon || mon === (root.screen?.name ?? Hyprland.focusedMonitor?.name ?? "")) {
                    root.activeSpecial = parts[0] ?? "";
                }
            }
        }
    }

    readonly property bool musicVisible: root.activeSpecial === "special:music"
    readonly property bool musicHasWin: {
        const ws = Hyprland.workspaces.values.find(w => w.name === "special:music");
        if (ws && ws.toplevels.values.length > 0) return true;
        return Hyprland.toplevels.values.some(t => t.workspace?.name === "special:music");
    }
    readonly property bool spotifyPlaying: Media.playing && String(Media.player?.identity ?? "").toLowerCase().includes("spotify")

    function toggleMusic() {
        Hyprland.dispatch("require('hyprland.functions').toggle_special('music')");
    }

    function getWorkspaceToplevels(wsId) {
        const ws = Hyprland.workspaces.values.find(w => w.id === wsId);
        if (ws && ws.toplevels && ws.toplevels.values.length > 0) {
            return ws.toplevels.values;
        }
        return Hyprland.toplevels.values.filter(t => t.workspace?.id === wsId);
    }

    function getClientIcon(t) {
        if (!t) return "\uf2d0";
        const ipc = t.lastIpcObject;
        const c = String(ipc?.class ?? ipc?.initialClass ?? t.appId ?? t.title ?? "").toLowerCase();
        if (c.includes("zen")) return "\ueefe";
        if (c.includes("firefox") || c.includes("browser") || c.includes("floorp") || c.includes("librewolf")) return "\uf269";
        if (c.includes("chrome") || c.includes("chromium") || c.includes("brave")) return "\uf268";
        if (c.includes("kitty") || c.includes("term") || c.includes("foot") || c.includes("ghostty") || c.includes("alacritty") || c.includes("wezterm") || c.includes("console")) return "\uf120";
        if (c.includes("thunar") || c.includes("nautilus") || c.includes("file") || c.includes("dolphin") || c.includes("nemo")) return "\uf07b";
        if (c.includes("code") || c.includes("codium") || c.includes("antigravity") || c.includes("dev") || c.includes("vim") || c.includes("neovim")) return "\uf121";
        if (c.includes("spotify") || c.includes("music") || c.includes("rhythmbox")) return "\uf1bc";
        if (c.includes("telegram") || c.includes("tg")) return "\uf2c6";
        if (c.includes("discord") || c.includes("vesktop") || c.includes("vencord") || c.includes("webcord")) return "\uf392";
        if (c.includes("steam") || c.includes("game") || c.includes("lutris") || c.includes("heroic")) return "\uf1b6";
        if (c.includes("pavucontrol") || c.includes("audio") || c.includes("volume") || c.includes("mixer")) return "\uf028";
        if (c.includes("mpv") || c.includes("vlc") || c.includes("video") || c.includes("media")) return "\uf144";
        if (c.includes("obs") || c.includes("record")) return "\uf03d";
        if (c.includes("gimp") || c.includes("inkscape") || c.includes("paint") || c.includes("photo")) return "\uf1fc";
        if (c.includes("pdf") || c.includes("zathura") || c.includes("evince")) return "\uf1c1";
        if (c.includes("calc")) return "\uf1ec";
        if (c.includes("setting") || c.includes("pref")) return "\uf013";
        return "\uf2d0";
    }

    SystemClock { id: clock; precision: SystemClock.Minutes }

    Stage {
        // чувствительная полоса сверху для вызова скрытого бара
        Item {
            id: topSensor
            visible: !root.vert && !root.locked
            anchors { left: parent.left; right: parent.right; top: parent.top }
            height: 10

            HoverHandler { id: topHov }
        }

        Rectangle {
            id: pill
            x: root.vert ? ((1 - root.t) * (-width - 20) + 4) : (parent.width - width) / 2
            y: root.vert ? 4 : ((1 - root.t) * (-height - 18) + 8)
            width: root.vert ? 54 : (topRow.width + (pillHov.hovered ? 40 : 28))
            height: root.vert ? parent.height - 8 : 46
            radius: root.vert ? Theme.corner(27) : 23
            color: root.vert ? Theme.s1 : Qt.rgba(Theme.s1.r, Theme.s1.g, Theme.s1.b, 0.78)
            border { width: 1; color: Qt.rgba(Theme.fg.r, Theme.fg.g, Theme.fg.b, pillHov.hovered ? 0.16 : 0.1) }
            opacity: root.vert ? root.t : (0.15 + 0.85 * root.t)

            Behavior on width { NumberAnimation { duration: Theme.t; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.glide } }
            Behavior on border.color { ColorAnimation { duration: 200 } }

            HoverHandler { id: pillHov }

            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.NoButton
                scrollGestureEnabled: true
                onWheel: wheel => root.onBarWheel(wheel)
            }

            // вертикальный вид (слева)
            Item {
                id: vertContent
                visible: root.vert
                anchors.fill: parent

                // знак: кольцо из точек, центр — красный, пока что-то пишет
                Item {
                    id: mark
                    x: (parent.width - width) / 2
                    y: 18
                    width: 34
                    height: 34
                    Ring { anchors.fill: parent; n: 16; dot: 3 }
                    Rectangle {
                        anchors.centerIn: parent
                        width: 9
                        height: 9
                        radius: 4.5
                        color: !Sys.live ? Theme.fg : Qt.colorEqual(Theme.accent, Theme.fg) ? Theme.red : Theme.accent
                    }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.markClicked() }
                }

                // воркспейсы: текущий вытягивается в белую пилюлю, занятые серые, пустые — линия
                Pile {
                    id: ws
                    x: (parent.width - width) / 2
                    y: mark.y + mark.height + 24
                    spacing: 8

                    Repeater {
                        model: root.count

                        Rectangle {
                            required property int index
                            readonly property int n: index + 1
                            readonly property bool occ: (Hyprland.workspaces.values.find(w => w.id === n)?.toplevels.values.length ?? 0) > 0
                            readonly property bool on: root.active === n
                            property real len: on ? 28 : 8
                            width: 8
                            height: len
                            radius: 4
                            color: on ? Theme.fg : occ ? Theme.grey : Theme.s3
                            Behavior on len { NumberAnimation { duration: Theme.t; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.glide } }
                            Behavior on color { ColorAnimation { duration: Theme.t } }
                            MouseArea {
                                anchors.fill: parent; anchors.margins: -6
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.go(parent.n)
                                onWheel: wheel => root.onBarWheel(wheel)
                            }
                        }
                    }
                }

                // заголовок окна: от воркспейсов до часов, сбоку — повёрнутый
                Item {
                    id: title
                    x: (parent.width - width) / 2
                    y: ws.y + ws.height + 24
                    width: 20
                    height: Math.max(0, clk.y - 24 - y)
                    clip: true
                    visible: Theme.state.barTitle
                    Lb {
                        x: (parent.width - width) / 2
                        y: (parent.height - height) / 2
                        width: parent.height
                        rotation: 90
                        elide: Text.ElideRight
                        visible: (Hyprland.focusedWorkspace?.toplevels.values.length ?? 0) > 0
                        text: root.top ? `${root.top.appId.split(".").pop()} · ${root.top.title}` : ""
                        px: 11
                    }
                }

                // часы: сбоку столбиком 14 над 32 и день. Клик — календарь и фокус-таймер
                Pile {
                    id: clk
                    anchors.centerIn: parent
                    TapHandler { onTapped: root.clockClicked() }
                    HoverHandler { cursorShape: Qt.PointingHandCursor }
                    Num { text: Theme.hh(clock.date); font.pixelSize: 30 }
                    Num { text: Qt.formatTime(clock.date, "mm"); font.pixelSize: 30 }
                    Lb {
                        topPadding: 8
                        text: Qt.locale("en_US").toString(clock.date, "ddd d")
                        px: 10
                    }
                }

                // трей слева
                Pile {
                    x: (parent.width - width) / 2
                    y: parent.height - height - 22
                    spacing: 20

                    Repeater {
                        model: Theme.state.bar
                        Loader {
                            id: part
                            required property string modelData
                            readonly property bool quick: modelData !== "mode" && modelData !== "power"
                            sourceComponent: root.parts[modelData] ?? null
                            visible: !!sourceComponent && (modelData !== "battery" || root.bat.isLaptopBattery)
                            TapHandler { enabled: part.quick; onTapped: root.trayClicked() }
                            HoverHandler { enabled: part.quick; cursorShape: Qt.PointingHandCursor }
                        }
                    }
                }
            }

            // компактный остров сверху — воркспейсы с логотипами в стиле Nothing OS / Glyph Rice
            Row {
                id: topRow
                visible: !root.vert
                anchors.centerIn: parent
                spacing: pillHov.hovered ? 20 : 14

                Behavior on spacing { NumberAnimation { duration: Theme.t; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.glide } }

                // 1. Spotify / special:music (Super + `) — бесшовная пилюля в стиле воркспейсов
                Rectangle {
                    id: musicBtn
                    anchors.verticalCenter: parent.verticalCenter
                    width: 32
                    height: 32
                    radius: 16

                    readonly property bool hov: musicArea.containsMouse

                    color: root.musicVisible ? Theme.fg
                         : root.musicHasWin ? (hov ? Qt.rgba(Theme.s2.r, Theme.s2.g, Theme.s2.b, 0.85) : Qt.rgba(Theme.s2.r, Theme.s2.g, Theme.s2.b, 0.5))
                         : (hov ? Qt.rgba(Theme.s2.r, Theme.s2.g, Theme.s2.b, 0.55) : "transparent")

                    border.width: !root.musicVisible && root.musicHasWin ? 1 : 0
                    border.color: hov ? Qt.rgba(Theme.fg.r, Theme.fg.g, Theme.fg.b, 0.3) : Qt.rgba(Theme.fg.r, Theme.fg.g, Theme.fg.b, 0.1)

                    Behavior on color { ColorAnimation { duration: Theme.t } }
                    Behavior on scale { NumberAnimation { duration: 150 } }

                    Icon {
                        anchors.centerIn: parent
                        text: "\uf1bc" // Spotify
                        font.pixelSize: 15
                        color: root.musicVisible ? Theme.ink
                             : (root.spotifyPlaying || musicBtn.hov) ? Theme.fg
                             : Theme.grey
                        Behavior on color { ColorAnimation { duration: Theme.t } }
                    }

                    MouseArea {
                        id: musicArea
                        anchors.fill: parent
                        anchors.margins: -4
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onPressed: musicBtn.scale = 0.88
                        onReleased: musicBtn.scale = 1.0
                        onCanceled: musicBtn.scale = 1.0
                        onClicked: root.toggleMusic()
                        onWheel: wheel => root.onBarWheel(wheel)
                    }
                }

                // 2. Воркспейсы: переключатель в стиле Nothing OS / Glyph
                Row {
                    id: wsRow
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: pillHov.hovered ? 14 : 10

                    Behavior on spacing { NumberAnimation { duration: Theme.t; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.glide } }

                    Repeater {
                        model: root.count

                        Rectangle {
                            id: wsCapsule
                            required property int index
                            readonly property int n: index + 1
                            readonly property var wins: root.getWorkspaceToplevels(n)
                            readonly property bool hasWins: wins.length > 0
                            readonly property bool on: root.active === n
                            readonly property bool hov: wsArea.containsMouse

                            anchors.verticalCenter: parent.verticalCenter

                            // Активный или занятый — высота 32px, пустой — 10px (при наведении расширяется до 26px)
                            height: (on || hasWins) ? 32 : (hov ? 26 : 10)
                            radius: height / 2

                            // Ширина:
                            // Если активный с окнами: ширина иконок + отступы
                            // Если активный пустой: вытянутая белая пилюля (как len: 28 в левом баре!)
                            // Если занятый неактивный: полупрозрачная пилюля с иконками приложений
                            // Если пустой: аккуратная пилюля 18px -> при наведении 36px с номером
                            width: on ? (hasWins ? (iconsRow.implicitWidth + (hov ? 32 : 26)) : (hov ? 52 : 44))
                                 : hasWins ? (iconsRow.implicitWidth + (hov ? 28 : 22))
                                 : (hov ? 36 : 18)

                            // Полупрозрачные цвета в стиле Nothing OS
                            color: on ? Theme.fg
                                 : hasWins ? (hov ? Qt.rgba(Theme.s2.r, Theme.s2.g, Theme.s2.b, 0.85) : Qt.rgba(Theme.s2.r, Theme.s2.g, Theme.s2.b, 0.5))
                                 : (hov ? Qt.rgba(Theme.s3.r, Theme.s3.g, Theme.s3.b, 0.8) : Qt.rgba(Theme.s3.r, Theme.s3.g, Theme.s3.b, 0.45))

                            border.width: !on && (hasWins || hov) ? 1 : 0
                            border.color: hov ? Qt.rgba(Theme.fg.r, Theme.fg.g, Theme.fg.b, 0.3) : Qt.rgba(Theme.fg.r, Theme.fg.g, Theme.fg.b, 0.1)

                            Behavior on width { NumberAnimation { duration: Theme.t; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.glide } }
                            Behavior on height { NumberAnimation { duration: Theme.t; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.glide } }
                            Behavior on color { ColorAnimation { duration: Theme.t } }

                            // Иконки приложений для занятых воркспейсов
                            Row {
                                id: iconsRow
                                anchors.centerIn: parent
                                spacing: wsCapsule.hov ? 8 : 6
                                visible: wsCapsule.hasWins

                                Behavior on spacing { NumberAnimation { duration: 150 } }

                                Repeater {
                                    model: wsCapsule.wins

                                    Icon {
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: root.getClientIcon(modelData)
                                        font.pixelSize: wsCapsule.on ? 15 : (wsCapsule.hov ? 15 : 14)
                                        color: wsCapsule.on ? Theme.ink : (wsCapsule.hov ? Theme.fg : Theme.grey)
                                    }
                                }
                            }

                            // Номер воркспейса шрифтом Doto для пустого при наведении или для пустого активного
                            Num {
                                anchors.centerIn: parent
                                visible: !wsCapsule.hasWins && (wsCapsule.on || wsCapsule.hov)
                                text: wsCapsule.n
                                font.pixelSize: 13
                                color: wsCapsule.on ? Theme.ink : Theme.fg
                            }

                            MouseArea {
                                id: wsArea
                                anchors.centerIn: parent
                                width: Math.max(parent.width + 10, 32)
                                height: 38
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.go(wsCapsule.n)
                                onWheel: wheel => root.onBarWheel(wheel)
                            }
                        }
                    }
                }

                // 3. Кнопка режима (Lock / Unlock Auto-Hide)
                Rectangle {
                    id: lockBtn
                    anchors.verticalCenter: parent.verticalCenter
                    width: 32
                    height: 32
                    radius: 16

                    readonly property bool hov: lockArea.containsMouse

                    color: !root.locked ? (hov ? Qt.rgba(Theme.s2.r, Theme.s2.g, Theme.s2.b, 0.85) : Qt.rgba(Theme.s2.r, Theme.s2.g, Theme.s2.b, 0.5))
                         : (hov ? Qt.rgba(Theme.s2.r, Theme.s2.g, Theme.s2.b, 0.55) : "transparent")
                    border.width: 0

                    Behavior on color { ColorAnimation { duration: Theme.t } }
                    Behavior on scale { NumberAnimation { duration: 150 } }

                    Icon {
                        anchors.centerIn: parent
                        text: root.locked ? "\u{F033E}" : "\u{F0340}"
                        font.pixelSize: 14
                        color: (!root.locked || lockBtn.hov) ? Theme.fg : Theme.grey
                        Behavior on color { ColorAnimation { duration: Theme.t } }
                    }

                    MouseArea {
                        id: lockArea
                        anchors.fill: parent
                        anchors.margins: -4
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onPressed: lockBtn.scale = 0.88
                        onReleased: lockBtn.scale = 1.0
                        onCanceled: lockBtn.scale = 1.0
                        onClicked: {
                            Theme.state.barLocked = !root.locked;
                        }
                        onWheel: wheel => root.onBarWheel(wheel)
                    }
                }
            }
        }
    }
    readonly property var parts: ({ layout: layoutC, wifi: wifiC, bluetooth: btC, sound: soundC, notes: notesC, battery: batC, mode: modeC, power: powerC, cat: catC })
    Component { id: layoutC; Lb { text: Sys.layout; px: 10 } }
    // кот RunCat: чем больше cpu, тем быстрее бежит (250 мс на кадр в простое, 50 на полной). cpu опрашивается, пока он в трее;
    // Binding не в делегате — уничтоженный значение не возвращает. Серый как есть, в светлой теме на белом теряется — чёрный, как buds
    Component {
        id: catC
        AnimatedImage {
            width: 44
            height: 26
            source: "runcat.gif"
            mipmap: true
            speed: 1 + 4 * SysStats.cpu
            layer.enabled: Theme.light
            layer.effect: MultiEffect { brightness: -1 }
        }
    }
    Binding { target: SysStats; property: "cat"; value: Theme.state.bar.includes("cat") }
    // сеть: две дуги и точка, концы круглые, как у батареи; выключен — косая черта
    Component {
        id: wifiC
        Shape {
            id: wf
            width: 20
            height: 18
            preferredRendererType: Shape.CurveRenderer
            readonly property color ink: root.wifi?.connected ? Theme.fg : Theme.grey
            ShapePath {
                strokeColor: wf.ink; strokeWidth: 2.2; capStyle: ShapePath.RoundCap; fillColor: "transparent"
                PathAngleArc { centerX: 10; centerY: 15; radiusX: 5.5; radiusY: 5.5; startAngle: 220; sweepAngle: 100 }
                PathAngleArc { centerX: 10; centerY: 15; radiusX: 10.5; radiusY: 10.5; startAngle: 220; sweepAngle: 100 }
            }
            ShapePath {
                strokeColor: Networking.wifiEnabled ? "transparent" : wf.ink; strokeWidth: 2.2; capStyle: ShapePath.RoundCap
                startX: 3; startY: 2
                PathLine { x: 17; y: 17 }
            }
            ShapePath {
                strokeWidth: -1; fillColor: wf.ink
                PathAngleArc { centerX: 10; centerY: 15; radiusX: 1.9; radiusY: 1.9; startAngle: 0; sweepAngle: 360 }
            }
        }
    }
    Component {
        id: btC
        Icon {
            text: Bluetooth.defaultAdapter?.enabled ? "\u{F00AF}" : "\u{F00B2}"
            color: Bluetooth.devices.values.some(d => d.connected) ? Theme.fg : Theme.grey
        }
    }
    Component {
        id: soundC
        Icon {
            text: Sys.muted ? "\u{F075F}" : "\u{F057E}"
            Notch { onNotch: d => Sys.setVol(Sys.vol + d * 0.05) }
        }
    }
    Component {
        id: notesC
        Icon {
            text: Theme.state.dnd ? "\u{F009B}" : "\u{F009A}"
            color: Notes.list.length ? Theme.fg : Theme.grey
        }
    }
    // слева батарея стоит, заряд растёт снизу; сверху — лежит, растёт слева. На зарядке — молния первой, заливка дышит, пока заряжается
    Component {
        id: batC
        Pile {
            id: batc
            HoverHandler { onHoveredChanged: { root.batHot = hovered; root.peek(batc); } Component.onDestruction: root.batHot = false }
            spacing: 8
            readonly property bool ac: !UPower.onBattery
            readonly property bool charging: root.bat.state === UPowerDeviceState.Charging
            // дыхание шагом 20 кадров/с, как шар в home/Back: анимация гнала бы бар на каждом vsync (120 Гц) все часы
            // зарядки. Косинус с периодом 2,2 с — те же два InOutSine по 1,1 с
            property real phase: 0
            readonly property real pulse: charging ? 0.675 + 0.325 * Math.cos(phase * Math.PI / 1.1) : 1
            Timer { running: batc.charging; interval: 50; repeat: true; onTriggered: batc.phase = (batc.phase + 0.05) % 2.2; onRunningChanged: batc.phase = 0 }
            Icon { visible: batc.ac; text: "\u{F140B}"; font.pixelSize: 14 }
            Rectangle {
                width: root.vert ? 14 : 26
                height: root.vert ? 26 : 14
                radius: 7
                color: "transparent"
                border { width: 1.5; color: Theme.grey }
                Rectangle {
                    x: 3
                    y: parent.height - 3 - height
                    width: root.vert ? parent.width - 6 : (parent.width - 6) * root.bat.percentage
                    height: root.vert ? (parent.height - 6) * root.bat.percentage : parent.height - 6
                    radius: 4
                    color: root.batLow ? Theme.red : Theme.fg
                    opacity: batc.pulse
                }
            }
            // ширина — под «100»: сверху трей прижат вправо, 99 → 100 сдвигал бы всё левее
            Lb { width: full.implicitWidth; horizontalAlignment: Text.AlignHCenter; text: Math.round(root.bat.percentage * 100); px: 10 }
            Lb { id: full; visible: false; text: "100"; px: 10 }
        }
    }
    // режим питания засечками (Rules.modes): ultra — одна, performance — все; клик — следующий,
    // наведение (и на батарею) — карточка с выбором
    Component {
        id: modeC
        Item {
            id: ticks
            width: 40
            height: 22
            Row {
                anchors.centerIn: parent
                spacing: 2
                Repeater {
                    model: Rules.modeCount
                    Rectangle {
                        required property int index
                        anchors.bottom: parent.bottom
                        width: 3
                        height: 5 + index * 3
                        radius: 1.5
                        color: index <= Rules.mode ? Theme.fg : Theme.s3
                    }
                }
            }
            HoverHandler { cursorShape: Qt.PointingHandCursor; onHoveredChanged: { root.tickHot = hovered; root.peek(ticks); } Component.onDestruction: root.tickHot = false }
            TapHandler { onTapped: Rules.setMode((Rules.mode + 1) % Rules.modeCount) }
        }
    }
    Component {
        id: powerC
        Icon {
            text: "\u{F0425}"
            color: pwr.hovered ? Theme.fg : Theme.grey
            HoverHandler { id: pwr; cursorShape: Qt.PointingHandCursor }
            TapHandler { onTapped: root.powerClicked() }
        }
    }

    // ---- батарея и режим питания: навёл на батарею или засечки — карточка сбоку от бара (со стороны экрана), как поповер caelestia.
    // Заряд Doto, статус, шкала; ниже режимы кругами с засечками — клик выбирает, под курсором — что он делает.
    // Ушёл и с бара, и с карточки — гаснет ----
    property bool batHot: false
    property bool tickHot: false
    readonly property bool powHot: batHot || tickHot || popHov.hovered
    readonly property bool batLow: UPower.onBattery && root.bat.percentage < 0.15
    // карточка встаёт по тому, на что навели (батарея или засечки): сбоку — низом к его низу, сверху — правым краем к его правому;
    // пока видна — не прыгает
    property point popAt
    function peek(it) { if (!pop.visible) popAt = it.mapToItem(pill, it.width, it.height); }
    property bool powOpen: false
    property int powPeek: -1
    onPowHotChanged: powHot ? powOpenT.restart() : powCloseT.restart()
    Timer { id: powOpenT; interval: 180; onTriggered: if (root.powHot) root.powOpen = true }
    Timer { id: powCloseT; interval: 300; onTriggered: if (!root.powHot) root.powOpen = false }
    function hm(sec) { const m = Math.round(sec / 60); return m >= 60 ? `${Math.floor(m / 60)} h ${m % 60} m` : `${m} m`; }
    readonly property string batState: root.bat.state === UPowerDeviceState.Charging
        ? "charging" + (root.bat.timeToFull ? ` · full in ${hm(root.bat.timeToFull)}` : "")
        : !UPower.onBattery ? "on ac · full"
        : "on battery" + (root.bat.timeToEmpty ? ` · ${hm(root.bat.timeToEmpty)} left` : "")

    PopupWindow {
        id: pop
        property real t: root.powOpen ? 1 : 0
        Behavior on t { NumberAnimation { duration: Theme.t; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.glide } }
        visible: t > 0
        // от внутреннего края пилюли бара с зазором 14; сбоку растёт вверх от popAt, сверху — вниз и влево
        anchor.item: pill
        anchor.rect: root.vert ? Qt.rect(pill.width + 14, root.popAt.y, 1, 1) : Qt.rect(root.popAt.x, pill.height + 14, 1, 1)
        anchor.edges: Edges.Top | Edges.Left
        anchor.gravity: root.vert ? Edges.Top | Edges.Right : Edges.Bottom | Edges.Left
        implicitWidth: Math.ceil(440 * Theme.s)
        implicitHeight: Math.ceil(card.height * Theme.s)
        color: "transparent"

        Stage {
            Rectangle {
                id: card
                width: 440
                height: body.height + 52
                radius: Theme.corner(36)
                color: Theme.s1
                border { width: 1; color: Theme.s2 }
                opacity: pop.t
                transform: Translate { x: root.vert ? -16 * (1 - pop.t) : 0; y: root.vert ? 0 : -16 * (1 - pop.t) }
                HoverHandler { id: popHov }

                Column {
                    id: body
                    x: 26
                    y: 26
                    width: parent.width - 52
                    spacing: 18

                    Row {
                        spacing: 14
                        Num { text: Math.round(root.bat.percentage * 100); font.pixelSize: 72 }
                        Column {
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 6
                            Lb { text: "% battery"; color: Theme.fg }
                            Lb { text: root.batState }
                        }
                    }
                    Seg { width: parent.width; height: 6; n: 24; f: root.bat.percentage; on: root.batLow ? Theme.red : Theme.fg }

                    Lb { topPadding: 6; text: "power mode" }
                    Row {
                        spacing: (body.width - Rules.modeCount * 80) / Math.max(1, Rules.modeCount - 1)
                        Repeater {
                            model: Rules.modeCount
                            Column {
                                id: mo
                                required property int index
                                readonly property bool on: Rules.mode === index
                                spacing: 10
                                Rectangle {
                                    width: 80
                                    height: 80
                                    radius: 40
                                    color: mo.on ? Theme.fg : moHov.hovered ? Theme.s3 : Theme.s2
                                    Behavior on color { ColorAnimation { duration: Theme.t } }
                                    // засечки: сколько горит — такая сила
                                    Row {
                                        anchors.centerIn: parent
                                        spacing: 4
                                        Repeater {
                                            model: 4
                                            Rectangle {
                                                required property int index
                                                anchors.bottom: parent.bottom
                                                width: 5
                                                height: 8 + index * 6
                                                radius: 2.5
                                                color: index <= mo.index ? (mo.on ? Theme.ink : Theme.fg) : (mo.on ? Theme.mute : Theme.s3)
                                            }
                                        }
                                    }
                                    HoverHandler {
                                        id: moHov
                                        cursorShape: Qt.PointingHandCursor
                                        onHoveredChanged: if (hovered) root.powPeek = mo.index; else if (root.powPeek === mo.index) root.powPeek = -1
                                    }
                                    TapHandler { onTapped: Rules.setMode(mo.index) }
                                }
                                Lb { anchors.horizontalCenter: parent.horizontalCenter; text: mo.index === 3 ? "max" : Rules.modes[mo.index].name; color: mo.on ? Theme.fg : Theme.grey }
                            }
                        }
                    }
                    Lb {
                        readonly property int i: root.powPeek >= 0 ? root.powPeek : Rules.mode
                        width: parent.width
                        elide: Text.ElideRight
                        text: `${Rules.modes[i].what} · ${i === 0 ? Rules.rates[0] : Rules.refreshHz} hz`
                    }
                }
            }
        }
    }
}
