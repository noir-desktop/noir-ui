import QtQuick
import Qt5Compat.GraphicalEffects

// Lucide SVG icon tinted with a Theme color. Renders nothing and logs one
// warning per missing name. The mask renderer keeps the tint visible in
// the SDDM greeter on X11.
Item {
  id: root

  property string name: ""
  property color tint: Theme.foreground
  property alias imageStatus: sourceImage.status

  implicitWidth: 16
  implicitHeight: 16

  property bool warned: false
  onNameChanged: warned = false

  Image {
    id: sourceImage

    anchors.fill: parent
    fillMode: Image.PreserveAspectFit
    // Rasterize the SVG above its display size: without this Qt caches a
    // small bitmap and upscales it, which blurs large icons.
    sourceSize.width: Math.max(48, Math.ceil(root.width * 3))
    sourceSize.height: Math.max(48, Math.ceil(root.height * 3))
    source: root.name ? Qt.resolvedUrl("icons/" + root.name + ".svg") : ""
    visible: false

    onStatusChanged: {
      if (status === Image.Error && root.name !== "" && !root.warned) {
        root.warned = true;
        console.warn("noir-ui: icon " + root.name + " not found");
      }
    }
  }

  Rectangle {
    id: tintRect

    anchors.fill: parent
    color: root.tint
    visible: false
  }

  OpacityMask {
    anchors.fill: parent
    source: tintRect
    maskSource: sourceImage
    visible: sourceImage.status === Image.Ready
  }
}
