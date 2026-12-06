pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import "functions"

Singleton {
    id: root

    // Sync light mode & corner scale from Glyph's live state (~/.local/state/rice/glyph.json)
    readonly property string riceState: (Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state") + "/rice"
    Component.onCompleted: stateFile.waitForJob()

    FileView {
        id: stateFile
        path: root.riceState + "/glyph.json"
        blockLoading: true
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        JsonAdapter {
            id: st
            property bool light: false
            property int corners: 100
        }
    }

    readonly property bool light: st.light
    readonly property var greys: light
        ? ["#E9E9E9", "#FFFFFF", "#F1F1F1", "#D9D9D9", "#B8B8B8", "#6E6E6E", "#0B0B0B"]
        : ["#000000", "#0E0E0E", "#1A1A1A", "#2A2A2A", "#4A4A4A", "#8C8C8C", "#F2F2F2"]

    readonly property color bg: greys[0]
    readonly property color s1: greys[1]
    readonly property color s2: greys[2]
    readonly property color s3: greys[3]
    readonly property color mute: greys[4]
    readonly property color grey: greys[5]
    readonly property color fg: greys[6]
    readonly property color accent: "#D71921"

    function corner(px) { return px * st.corners / 100; }

    property QtObject m3colors: QtObject {
        property bool darkmode: !root.light
        property color m3primary: root.accent
        property color m3onPrimary: "#F2F2F2"
        property color m3primaryContainer: root.s2
        property color m3onPrimaryContainer: root.fg
        property color m3secondary: root.accent
        property color m3onSecondary: "#F2F2F2"
        property color m3secondaryContainer: root.s2
        property color m3onSecondaryContainer: root.fg
        property color m3background: root.bg
        property color m3onBackground: root.fg
        property color m3surface: root.s1
        property color m3surfaceContainerLow: root.bg
        property color m3surfaceContainer: root.s1
        property color m3surfaceContainerHigh: root.s2
        property color m3surfaceContainerHighest: root.s3
        property color m3onSurface: root.fg
        property color m3surfaceVariant: root.s2
        property color m3onSurfaceVariant: root.grey
        property color m3inverseSurface: root.s1
        property color m3inverseOnSurface: root.fg
        property color m3outline: root.s3
        property color m3outlineVariant: root.s3
        property color m3shadow: "#000000"
    }

    property QtObject colors: QtObject {
        property color colSubtext: root.grey
        property color colLayer0: root.s1
        property color colOnLayer0: root.fg
        property color colLayer0Border: root.s3
        property color colLayer1: root.bg
        property color colOnLayer1: root.grey
        property color colOnLayer1Inactive: root.mute
        property color colLayer1Hover: root.s2
        property color colLayer1Active: root.s2
        property color colLayer2: root.s1
        property color colOnLayer2: root.fg
        property color colLayer2Hover: root.s2
        property color colLayer2Active: root.s3
        property color colPrimary: root.accent
        property color colOnPrimary: "#F2F2F2"
        property color colSecondary: root.accent
        property color colSecondaryContainer: root.s2
        property color colOnSecondaryContainer: root.fg
        property color colTooltip: root.s1
        property color colOnTooltip: root.fg
        property color colShadow: ColorUtils.transparentize("#000000", 0.5)
        property color colOutline: root.s3
    }

    property QtObject rounding: QtObject {
        property int unsharpen: root.corner(2)
        property int verysmall: root.corner(6)
        property int small: root.corner(10)
        property int normal: root.corner(14)
        property int large: root.corner(20)
        property int full: 9999
        property int screenRounding: root.corner(12)
        property int windowRounding: root.corner(8)
    }

    property QtObject font: QtObject {
        property QtObject family: QtObject {
            property string main: "Space Grotesk"
            property string title: "Space Mono"
            property string expressive: "Doto"
        }
        property QtObject pixelSize: QtObject {
            property int smaller: 11
            property int small: 13
            property int normal: 14
            property int larger: 18
            property int huge: 22
        }
    }

    property QtObject animationCurves: QtObject {
        // Matches Glyph Theme.glide (ease-out-quart)
        readonly property list<real> expressiveDefaultSpatial: [0.25, 1, 0.5, 1, 1, 1]
        readonly property list<real> expressiveEffects: [0.25, 1, 0.5, 1, 1, 1]
        readonly property list<real> emphasizedDecel: [0.25, 1, 0.5, 1, 1, 1]
        readonly property real expressiveDefaultSpatialDuration: 280
        readonly property real expressiveEffectsDuration: 180
    }

    property QtObject animation: QtObject {
        property QtObject elementMove: QtObject {
            property int duration: animationCurves.expressiveDefaultSpatialDuration
            property int type: Easing.BezierSpline
            property list<real> bezierCurve: animationCurves.expressiveDefaultSpatial
            property Component numberAnimation: Component {
                NumberAnimation {
                    duration: root.animation.elementMove.duration
                    easing.type: root.animation.elementMove.type
                    easing.bezierCurve: root.animation.elementMove.bezierCurve
                }
            }
        }

        property QtObject elementMoveEnter: QtObject {
            property int duration: 240
            property int type: Easing.BezierSpline
            property list<real> bezierCurve: animationCurves.emphasizedDecel
            property Component numberAnimation: Component {
                NumberAnimation {
                    duration: root.animation.elementMoveEnter.duration
                    easing.type: root.animation.elementMoveEnter.type
                    easing.bezierCurve: root.animation.elementMoveEnter.bezierCurve
                }
            }
        }

        property QtObject elementMoveFast: QtObject {
            property int duration: animationCurves.expressiveEffectsDuration
            property int type: Easing.BezierSpline
            property list<real> bezierCurve: animationCurves.expressiveEffects
            property Component numberAnimation: Component {
                NumberAnimation {
                    duration: root.animation.elementMoveFast.duration
                    easing.type: root.animation.elementMoveFast.type
                    easing.bezierCurve: root.animation.elementMoveFast.bezierCurve
                }
            }
        }
    }

    property QtObject sizes: QtObject {
        property real elevationMargin: 0
    }
}
