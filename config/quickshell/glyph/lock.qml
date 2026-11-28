import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Services.Pam
import Quickshell.Wayland
import "lock"
import "settings"

// блокировка — отдельный процесс, как в demonshot: qs -p …/glyph/lock.qml (его зовёт `rice lock`). Разблокировались — выходим.
// Упал шелл — лок живёт; упал лок — Hyprland держит экран закрытым, SUPER+ALT+L поднимает его заново
ShellRoot {
    id: shell
    // hot-reload пересоздаёт WlSessionLock: старый умирает, процесс висит без экрана
    settings.watchFiles: false

    function resetIdle() {
        if (gate.leaving) return;
        if (lockSleepTimer.running) {
            Quickshell.execDetached(["hyprctl", "dispatch", "dpms", "on"]);
        }
        lockSleepTimer.stop();
        lockDpmsTimer.restart();
    }

    Timer {
        id: lockDpmsTimer
        interval: 20000 // 20s of inactivity on lock screen -> turn screen off
        running: true
        repeat: false
        onTriggered: {
            if (gate.leaving) return;
            Quickshell.execDetached(["hyprctl", "dispatch", "dpms", "off"]);
            lockSleepTimer.start();
        }
    }

    Timer {
        id: lockSleepTimer
        interval: 40000 // 40s after screen turned off (60s total) -> suspend PC
        running: false
        repeat: false
        onTriggered: {
            if (gate.leaving) return;
            var sleepCmd = (typeof Rules !== "undefined" && Rules.hibernateOn) ? "suspend-then-hibernate" : "suspend";
            Quickshell.execDetached(["systemctl", sleepCmd]);
        }
    }

    property real lastTick: Date.now()
    Timer {
        interval: 1000
        repeat: true
        running: true
        onTriggered: {
            var now = Date.now();
            if (now - shell.lastTick > 4000) {
                // System was suspended/sleeping and just resumed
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
                lockSleepTimer.stop();
                unlockT.start();
            } else {
                gate.fail = true;
                shell.resetIdle();
            }
        }
    }
    Timer { id: unlockT; interval: 470; onTriggered: lock.locked = false }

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
        // ponytail: lockedChanged после locked = false не приходит (quickshell 0.3.2), а secure падает — выходим по нему
        onSecureChanged: if (!secure) Qt.quit()

        LockSurface { auth: gate; layout: shell.layout }
    }
}
