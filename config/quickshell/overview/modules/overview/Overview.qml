import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland
import "../../common"
import "../../services"
import "."

Scope {
    id: overviewScope
    Variants {
        id: overviewVariants
        model: Quickshell.screens
        PanelWindow {
            id: root
            required property var modelData
            readonly property HyprlandMonitor monitor: Hyprland.monitorFor(root.screen)
            property bool monitorIsFocused: (Hyprland.focusedMonitor?.id == monitor?.id)
            screen: modelData
            visible: GlobalStates.overviewOpen

            WlrLayershell.namespace: "quickshell:overview"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
            exclusionMode: ExclusionMode.Ignore
            color: "transparent"

            mask: Region {
                item: GlobalStates.overviewOpen ? keyHandler : null
            }

            anchors {
                top: true
                bottom: true
                left: true
                right: true
            }

            HyprlandFocusGrab {
                id: grab
                windows: [root]
                property bool canBeActive: root.monitorIsFocused
                active: false
                onCleared: () => {
                    if (!active)
                        GlobalStates.overviewOpen = false;
                }
            }

            Connections {
                target: GlobalStates
                function onOverviewOpenChanged() {
                    if (GlobalStates.overviewOpen) {
                        delayedGrabTimer.start();
                    }
                }
            }

            Timer {
                id: delayedGrabTimer
                interval: Config.options.hacks.arbitraryRaceConditionDelay
                repeat: false
                onTriggered: {
                    if (!grab.canBeActive)
                        return;
                    grab.active = GlobalStates.overviewOpen;
                }
            }

            Item {
                id: keyHandler
                anchors.fill: parent
                visible: GlobalStates.overviewOpen
                focus: GlobalStates.overviewOpen

                Rectangle {
                    anchors.fill: parent
                    color: Qt.rgba(Appearance.bg.r, Appearance.bg.g, Appearance.bg.b, Appearance.light ? 0.80 : 0.74)
                    MouseArea {
                        anchors.fill: parent
                        onClicked: GlobalStates.overviewOpen = false
                    }
                }

                Keys.onPressed: event => {
                    if (event.key === Qt.Key_Escape || event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                        GlobalStates.overviewOpen = false;
                        event.accepted = true;
                    } else if (event.key === Qt.Key_Left || event.key === Qt.Key_Right
                               || event.key === Qt.Key_Up || event.key === Qt.Key_Down
                               || event.key === Qt.Key_Tab || event.key === Qt.Key_Backtab) {
                        const workspacesPerGroup = Config.options.overview.rows * Config.options.overview.columns;
                        const currentId = Hyprland.focusedMonitor?.activeWorkspace?.id ?? 1;
                        const currentGroup = Math.floor((currentId - 1) / workspacesPerGroup);
                        const minWorkspaceId = currentGroup * workspacesPerGroup + 1;
                        const maxWorkspaceId = minWorkspaceId + workspacesPerGroup - 1;

                        let targetId;
                        if (event.key === Qt.Key_Left || event.key === Qt.Key_Backtab) {
                            targetId = currentId - 1;
                            if (targetId < minWorkspaceId) targetId = maxWorkspaceId;
                        } else if (event.key === Qt.Key_Right || event.key === Qt.Key_Tab) {
                            targetId = currentId + 1;
                            if (targetId > maxWorkspaceId) targetId = minWorkspaceId;
                        } else if (event.key === Qt.Key_Up) {
                            targetId = currentId - Config.options.overview.columns;
                            if (targetId < minWorkspaceId) targetId += workspacesPerGroup;
                        } else {
                            targetId = currentId + Config.options.overview.columns;
                            if (targetId > maxWorkspaceId) targetId -= workspacesPerGroup;
                        }

                        Hyprland.dispatch(`hl.dsp.focus({ workspace = ${targetId} })`);
                        event.accepted = true;
                    }
                }

                Loader {
                    id: overviewLoader
                    anchors.centerIn: parent
                    width: item ? item.implicitWidth : 0
                    height: item ? item.implicitHeight : 0
                    active: GlobalStates.overviewOpen && (Config?.options.overview.enable ?? true)
                    sourceComponent: OverviewWidget {
                        panelWindow: root
                        visible: true
                    }
                }
            }
        }
    }

    IpcHandler {
        target: "overview"

        function toggle() {
            GlobalStates.overviewOpen = !GlobalStates.overviewOpen;
        }
        function close() {
            GlobalStates.overviewOpen = false;
        }
        function open() {
            GlobalStates.overviewOpen = true;
        }
    }
}
