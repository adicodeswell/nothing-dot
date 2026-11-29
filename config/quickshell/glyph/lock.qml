import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Services.Pam
import Quickshell.Wayland
import "lock"

// блокировка — отдельный процесс, как в demonshot: qs -p …/glyph/lock.qml (его зовёт `rice lock`). Разблокировались — выходим.
// Упал шелл — лок живёт; упал лок — Hyprland держит экран закрытым, SUPER+ALT+L поднимает его заново
ShellRoot {
    id: shell
    // hot-reload пересоздаёт WlSessionLock: старый умирает, процесс висит без экрана
    settings.watchFiles: false

    property bool dpmsOff: false
    property bool wasSecured: false

    function resetIdle() {
        if (gate.leaving) return;
        if (shell.dpmsOff) {
            shell.dpmsOff = false;
            Quickshell.execDetached(["hyprctl", "dispatch", 'hl.dsp.dpms("on")']);
        }
        if (lock.secure) lockDpmsTimer.restart();
    }

    // Only turn display off after 20s inactivity while lock screen is actually active;
    // system suspend is handled cleanly by hypridle (rules.json) so idle inhibitors are respected.
    Timer {
        id: lockDpmsTimer
        interval: 20000
        running: lock.secure && !gate.leaving
        repeat: false
        onTriggered: {
            if (gate.leaving || !lock.secure) return;
            shell.dpmsOff = true;
            Quickshell.execDetached(["hyprctl", "dispatch", 'hl.dsp.dpms("off")']);
        }
    }

    // Exit cleanly if session lock could not be acquired (prevents headless zombie lock timers)
    Timer {
        id: secureGuard
        interval: 3000
        running: !lock.secure && !shell.wasSecured && !gate.leaving
        repeat: false
        onTriggered: if (!lock.secure) Qt.quit()
    }

    property real lastTick: Date.now()
    Timer {
        interval: 1000
        repeat: true
        running: lock.secure && !gate.leaving
        onTriggered: {
            var now = Date.now();
            if (now - shell.lastTick > 4000) {
                shell.resetIdle();
            }
            shell.lastTick = now;
        }
    }

    QtObject {
        id: gate
        property string buffer: ""
        property bool fail: false
        property bool leaving: false // пароль принят: поверхность доигрывает уход, потом unlockT снимает лок
        property string note: ""     // что PAM сказал, кроме вопроса: faillock — «account is locked… minutes left», иначе пусто
        readonly property bool busy: pam.active
        function resetIdle() { shell.resetIdle(); }
        onBufferChanged: shell.resetIdle()
        function submit() {
            shell.resetIdle();
            if (!buffer || pam.active || leaving) return;
            note = "";
            pam.start();
        }
    }

    PamContext {
        id: pam
        configDirectory: Quickshell.shellPath("pam")
        config: "lock"
        onResponseRequiredChanged: if (responseRequired) respond(gate.buffer)
        onPamMessage: if (!responseRequired) gate.note = (gate.note + " " + message).trim()
        onCompleted: res => {
            gate.buffer = "";
            if (res === PamResult.Success) {
                gate.leaving = true;
                lockDpmsTimer.stop();
                if (shell.dpmsOff) {
                    shell.dpmsOff = false;
                    Quickshell.execDetached(["hyprctl", "dispatch", 'hl.dsp.dpms("on")']);
                }
                unlockT.start();
            } else {
                gate.fail = true;
                shell.resetIdle();
            }
        }
    }
    Timer {
        id: unlockT
        interval: 470
        onTriggered: {
            lock.locked = false;
            forceQuitT.start();
        }
    }
    Timer { id: forceQuitT; interval: 300; onTriggered: Qt.quit() }

    property string layout: "en"
    function short(name) { return name.slice(0, 2).toLowerCase(); }
    Process {
        running: true
        command: ["sh", "-c", "hyprctl devices -j | jq -r '.keyboards[] | select(.main) | .active_keymap'"]
        stdout: StdioCollector { onStreamFinished: if (text.trim()) shell.layout = shell.short(text.trim()) }
    }
    Connections {
        target: Hyprland
        function onRawEvent(e) { if (e.name === "activelayout") shell.layout = shell.short(e.data.split(",").pop()); }
    }

    WlSessionLock {
        id: lock
        locked: true
        onSecureChanged: {
            if (secure) shell.wasSecured = true;
            else if (shell.wasSecured) Qt.quit();
        }

        LockSurface { auth: gate; layout: shell.layout }
    }
}
