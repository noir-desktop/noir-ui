import QtQuick
import QtQuick.Controls as Controls
import "ui" as Ui

// Gallery chrome text field in Theme colors.

Controls.TextField {
  id: field

  implicitHeight: 32
  leftPadding: 10
  rightPadding: 10
  color: Ui.Theme.foreground
  placeholderTextColor: Ui.Theme.mutedForeground
  font.family: "Inter"
  font.pixelSize: 12

  background: Rectangle {
    radius: 8
    color: Ui.Theme.elevated
    border.width: field.activeFocus ? 2 : 1
    border.color: field.activeFocus ? Ui.Theme.primary : Ui.Theme.border
  }
}
