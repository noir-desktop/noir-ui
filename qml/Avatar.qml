import QtQuick
import Qt5Compat.GraphicalEffects

// Circular user avatar with an amber Terminal Noir border, cropped image
// mask, and initial-letter or icon fallback when no image is ready.
Item {
  id: root

  property int size: 56
  property url source: ""
  property string fallbackName: ""
  property string fallbackIcon: ""
  property int fallbackPixelSize: Math.max(12, Math.round(root.size * 0.36))
  property int borderWidth: root.size >= 48 ? 2 : 1
  property color borderColor: Theme.primary
  property color fallbackBackground: Theme.border
  property bool cache: false
  readonly property bool ready: avatarImage.status === Image.Ready

  signal imageError

  implicitWidth: root.size
  implicitHeight: root.size
  width: root.size
  height: root.size

  function initialLetter(name): string {
    if (typeof name !== "string") {
      return "?";
    }
    const trimmed = name.trim();
    return trimmed.length > 0 ? trimmed.charAt(0).toUpperCase() : "?";
  }

  Image {
    id: avatarImage

    anchors.fill: parent
    fillMode: Image.PreserveAspectCrop
    asynchronous: true
    smooth: true
    cache: root.cache
    source: root.source
    visible: false
    onStatusChanged: {
      if (status === Image.Error) {
        root.imageError();
      }
    }
  }

  Rectangle {
    id: avatarMask

    anchors.fill: parent
    radius: root.size / 2
    visible: false
  }

  OpacityMask {
    anchors.fill: parent
    source: avatarImage
    maskSource: avatarMask
    visible: root.ready
  }

  Rectangle {
    id: fallbackCircle

    anchors.fill: parent
    radius: root.size / 2
    color: root.fallbackBackground
    border.width: root.borderWidth
    border.color: root.borderColor
    visible: !root.ready

    Icon {
      visible: root.fallbackIcon !== ""
      anchors.centerIn: parent
      width: root.fallbackPixelSize
      height: root.fallbackPixelSize
      name: root.fallbackIcon
      tint: Theme.mutedForeground
    }

    Text {
      visible: root.fallbackIcon === ""
      anchors.centerIn: parent
      color: Theme.foreground
      font.family: "Inter"
      font.pixelSize: root.fallbackPixelSize
      font.weight: Font.DemiBold
      text: root.initialLetter(root.fallbackName)
    }
  }

  Rectangle {
    id: photoBorder

    anchors.fill: parent
    radius: root.size / 2
    color: "transparent"
    border.width: root.borderWidth
    border.color: root.borderColor
    visible: root.ready
  }
}
