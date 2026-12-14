import QtQuick
import QtQuick.Window

// Plain Qt entry for the Noir UI. No Quickshell needed.

Window {
  title: "Noir UI"
  minimumWidth: 960
  minimumHeight: 640
  width: 1440
  height: 900
  visible: true

  GalleryView {
    anchors.fill: parent
  }
}
