import QtQuick
import QtMultimedia
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs
import qs.components

// подложка дома, отдельным окном на слое background: сетка точек, полутоновый шар, обои или видео. Сам дом (часы, бенто) — слоем
// выше, прозрачный: он перерисовывается часто (двоеточие, кольца, крутящаяся обложка), а обои — полноэкранный шейдер,
// и в одном окне считались бы на каждый его кадр. Здесь кадр — только на волну, смену вида и дыхание шара.
// Видео ставится на паузу, когда воркспейс занят окнами (root.home === false), для экономии батареи и GPU
PanelWindow {
    id: root

    anchors { left: true; right: true; top: true; bottom: true }
    exclusionMode: ExclusionMode.Ignore
    color: Theme.bg
    WlrLayershell.layer: WlrLayer.Background
    WlrLayershell.namespace: "glyph-back"

    readonly property bool home: (Hyprland.monitorFor(screen)?.activeWorkspace?.toplevels.values.length ?? 0) === 0 // пуст свой экран
    property real phase: 0
    Timer { running: root.home && orb.visible && !root.isVideo; interval: 100; repeat: true; onTriggered: root.phase += 0.1 }

    readonly property string wallPath: Theme.scr(root.screen?.name, "wall")
    readonly property bool isVideo: /\.(mp4|webm|mkv|mov|avi)$/i.test(wallPath)
    readonly property bool shouldPlay: isVideo && home && !Sys.wallOpen

    MediaPlayer {
        id: player
        source: root.isVideo ? Theme.url(root.wallPath) : ""
        loops: MediaPlayer.Infinite
        audioOutput: AudioOutput { muted: true; volume: 0 }
        videoOutput: videoOut
    }

    onShouldPlayChanged: {
        if (shouldPlay) player.play();
        else player.pause();
    }

    onWallPathChanged: {
        if (isVideo) {
            if (shouldPlay) player.play();
        } else {
            player.stop();
        }
    }

    VideoOutput {
        id: videoOut
        anchors.fill: parent
        fillMode: VideoOutput.PreserveAspectCrop
        visible: root.isVideo && player.playbackState === MediaPlayer.PlayingState
    }

    Wall {
        id: wall
        anchors.fill: parent
        visible: !root.isVideo || player.playbackState !== MediaPlayer.PlayingState
        path: Theme.wallSrc(root.wallPath)
        animate: !Sys.wallOpen
    }

    Stage {
        id: stage

        Image {
            visible: !root.isVideo && Theme.state.grid && !wall.opaque
            anchors.fill: parent
            fillMode: Image.Tile
            source: "data:image/svg+xml," + encodeURIComponent(`<svg xmlns="http://www.w3.org/2000/svg" width="32" height="32"><circle cx="16" cy="16" r="1.5" fill="#${Theme.hex(Theme.s2)}"/></svg>`)
        }
        Orb { id: orb; visible: !root.isVideo && Theme.state.orb && !wall.opaque; x: stage.width - 720; y: stage.height - 580; phase: root.phase }
    }
}
