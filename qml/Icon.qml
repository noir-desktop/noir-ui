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
    // Rasterize at the logical display size. Qt applies the screen DPR.
    // Oversampling here loses SVG edge coverage when OpacityMask samples
    // the texture down to the item's size.
    sourceSize.width: Math.max(1, Math.ceil(root.width))
    sourceSize.height: Math.max(1, Math.ceil(root.height))
    smooth: true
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
