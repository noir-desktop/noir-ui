import Quickshell
import QtQuick
import QtQuick.Controls as Controls

// Quickshell entry for the Noir UI. Hot reloads on file save.
// Plain Qt contributors use gallery/main.qml instead.

ShellRoot {
  FloatingWindow {
    title: "Noir UI"
    implicitWidth: 1440
    implicitHeight: 900

    GalleryView {
      anchors.fill: parent
    }
  }
}
