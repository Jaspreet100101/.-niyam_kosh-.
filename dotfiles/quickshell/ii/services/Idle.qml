
pragma Singleton

import qs.modules.common
import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Io

Singleton {
    id: root

    property alias inhibit: idleInhibitor.enabled
    inhibit: false

    // System-level idle and sleep inhibitor
    Process {
        id: systemInhibitor

        command: [
            "systemd-inhibit",
            "--what=idle:sleep",
            "--who=Quickshell",
            "--why=Don't Sleep toggle enabled",
            "--mode=block",
            "sleep",
            "infinity"
        ]

        running: root.inhibit
    }

    Connections {
        target: Persistent

        function onReadyChanged() {
            if (!Persistent.isNewHyprlandInstance) {
                root.inhibit = Persistent.states.idle.inhibit;
            } else {
                Persistent.states.idle.inhibit = root.inhibit;
            }
        }
    }

    function toggleInhibit(active = null) {
        if (active !== null) {
            root.inhibit = active;
        } else {
            root.inhibit = !root.inhibit;
        }

        Persistent.states.idle.inhibit = root.inhibit;
    }

    // Original Wayland idle inhibitor
    IdleInhibitor {
        id: idleInhibitor

        window: PanelWindow {
            implicitWidth: 0
            implicitHeight: 0
            color: "transparent"

            anchors {
                right: true
                bottom: true
            }

            mask: Region {
                item: null
            }
        }
    }
}




//
//pragma Singleton
//import qs.modules.common
//import QtQuick
//import Quickshell
//import Quickshell.Wayland
//
///**
// * A nice wrapper for date and time strings.
// */
//Singleton {
//    id: root
//
//    property alias inhibit: idleInhibitor.enabled
//    inhibit: false
//
//    Connections {
//        target: Persistent
//        function onReadyChanged() {
//            if (!Persistent.isNewHyprlandInstance) {
//                root.inhibit = Persistent.states.idle.inhibit;
//            } else {
//                Persistent.states.idle.inhibit = root.inhibit;
//            }
//        }
//    }
//
//    function toggleInhibit(active = null) {
//        if (active !== null) {
//            root.inhibit = active;
//        } else {
//            root.inhibit = !root.inhibit;
//        }
//        Persistent.states.idle.inhibit = root.inhibit;
//    }
//
//    IdleInhibitor {
//        id: idleInhibitor
//        window: PanelWindow {
//            // Inhibitor requires a "visible" surface
//            // Actually not lol
//            implicitWidth: 0
//            implicitHeight: 0
//            color: "transparent"
//            // Just in case...
//            anchors {
//                right: true
//                bottom: true
//            }
//            // Make it not interactable
//            mask: Region {
//                item: null
//            }
//        }
//    }
//}
