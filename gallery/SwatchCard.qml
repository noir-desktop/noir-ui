import QtQuick
import QtQuick.Layouts
import "ui" as Ui

// One styleguide swatch: color block, name and hex.

ColumnLayout {
  id: swatch

  property string swatchName: ""
  property string swatchHex: ""
  property color swatchColor: "transparent"

  property int swatchHeight: 66

  spacing: 6

  Rectangle {
    Layout.fillWidth: true
    Layout.preferredHeight: swatch.swatchHeight
    radius: 8
    color: swatch.swatchColor
    border.width: 1
    border.color: Ui.Theme.border
  }

  Text {
    text: swatch.swatchName.charAt(0).toUpperCase() + swatch.swatchName.slice(1)
    color: Ui.Theme.foreground
    font.family: "Inter"
    font.pixelSize: 13
  }

  Text {
    text: swatch.swatchHex
    color: Ui.Theme.mutedForeground
    font.family: "JetBrains Mono"
    font.pixelSize: 12
  }
}
