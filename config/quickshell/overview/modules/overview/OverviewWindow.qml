import QtQuick
import Quickshell
import Quickshell.Wayland
import "../../common"
import "../../common/functions"
import "../../services"

Item {
    id: root
    property var toplevel
    property var windowData
    property var monitorData
    property var scale
    property var availableWorkspaceWidth
    property var availableWorkspaceHeight
    property bool restrictToWorkspace: true
    property real initX: Math.max(((windowData?.at[0] ?? 0) - (monitorData?.x ?? 0) - (monitorData?.reserved?.[0] ?? 0)) * root.scale, 0) + xOffset
    property real initY: Math.max(((windowData?.at[1] ?? 0) - (monitorData?.y ?? 0) - (monitorData?.reserved?.[1] ?? 0)) * root.scale, 0) + yOffset
    property real xOffset: 0
    property real yOffset: 0
    property int widgetMonitorId: 0

    property var targetWindowWidth: (windowData?.size[0] ?? 100) * scale
    property var targetWindowHeight: (windowData?.size[1] ?? 100) * scale
    property bool hovered: false
    property bool pressed: false

    property var iconToWindowRatio: 0.24
    property var iconToWindowRatioCompact: 0.42
    property var entry: DesktopEntries.heuristicLookup(windowData?.class)
    property var iconPath: Quickshell.iconPath(entry?.icon ?? windowData?.class ?? "application-x-executable", "image-missing")
    property bool compactMode: targetWindowHeight < 68 || targetWindowWidth < 96

    x: initX
    y: initY
    width: Math.min((windowData?.size[0] ?? 100) * root.scale, availableWorkspaceWidth)
    height: Math.min((windowData?.size[1] ?? 100) * root.scale, availableWorkspaceHeight)
    opacity: (windowData?.monitor ?? -1) == widgetMonitorId ? 1 : 0.4

    layer.enabled: true
    layer.smooth: true
    layer.mipmap: true

    Behavior on x {
        enabled: !root.pressed
        animation: Appearance.animation.elementMoveEnter.numberAnimation.createObject(this)
    }
    Behavior on y {
        enabled: !root.pressed
        animation: Appearance.animation.elementMoveEnter.numberAnimation.createObject(this)
    }
    Behavior on width {
        animation: Appearance.animation.elementMoveEnter.numberAnimation.createObject(this)
    }
    Behavior on height {
        animation: Appearance.animation.elementMoveEnter.numberAnimation.createObject(this)
    }

    Rectangle {
        id: clipContainer
        anchors.fill: parent
        radius: Appearance.corner(6)
        clip: true
        color: Appearance.s1

        ScreencopyView {
            id: windowPreview
            anchors.fill: parent
            captureSource: GlobalStates.overviewOpen ? root.toplevel : null
            live: true

            Rectangle {
                anchors.fill: parent
                radius: Appearance.corner(6)
                color: pressed ? ColorUtils.transparentize(Appearance.bg, 0.45)
                     : hovered ? ColorUtils.transparentize(Appearance.bg, 0.85)
                     : ColorUtils.transparentize(Appearance.bg, 0.72)
                border.width: pressed || hovered ? 1.5 : 1
                border.color: (pressed || hovered) ? Appearance.fg : Appearance.s3
            }

            Image {
                id: windowIcon
                anchors.centerIn: parent
                property real iconSize: Math.min(48, Math.min(targetWindowWidth, targetWindowHeight) * (root.compactMode ? root.iconToWindowRatioCompact : root.iconToWindowRatio) / (root.monitorData?.scale ?? 1))
                source: root.iconPath
                width: iconSize
                height: iconSize
                sourceSize: Qt.size(iconSize, iconSize)
                opacity: hovered ? 1.0 : 0.88
            }
        }
    }
}
