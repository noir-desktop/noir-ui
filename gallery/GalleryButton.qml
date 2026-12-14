import QtQuick
import QtQuick.Controls as Controls
import QtQuick.Layouts
import "ui" as Ui

Controls.AbstractButton {
  id: button

  property string iconName: ""
  property bool navigation: false
  property bool flat: false
  property bool selected: checked
  readonly property bool filled: selected && !navigation && !flat
  readonly property color textColor: filled ? Ui.Theme.background
    : flat && selected ? Ui.Theme.primary
    : navigation && !selected ? Ui.Theme.mutedForeground : Ui.Theme.foreground

  hoverEnabled: true
  implicitWidth: implicitContentWidth + leftPadding + rightPadding
  implicitHeight: navigation ? 36 : 34
  leftPadding: flat ? 0 : navigation ? 10 : 12
  rightPadding: leftPadding
  focusPolicy: Qt.StrongFocus
  opacity: enabled ? 1 : 0.5

  Accessible.name: text
  Accessible.selected: navigation && selected

  Keys.onReturnPressed: button.clicked()

  HoverHandler {
    cursorShape: button.enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
  }

  contentItem: RowLayout {
    spacing: navigation ? 10 : 8

    Ui.Icon {
      visible: button.iconName !== ""
      Layout.preferredWidth: button.navigation ? 16 : 14
      Layout.preferredHeight: Layout.preferredWidth
      name: button.iconName
      tint: button.navigation && button.selected ? Ui.Theme.primary : button.textColor
    }

    Text {
      Layout.fillWidth: button.navigation
      Layout.alignment: Qt.AlignVCenter
      text: button.text
      textFormat: Text.PlainText
      color: button.textColor
      font.family: "Inter"
      font.pixelSize: button.navigation ? 14 : 13
      font.weight: button.selected ? Font.DemiBold : Font.Medium
      elide: Text.ElideRight
    }
  }

  background: Rectangle {
    radius: 6
    color: button.filled ? Ui.Theme.primary
      : button.selected && button.navigation || button.hovered ? Ui.Theme.elevated
      : button.navigation || button.flat ? "transparent" : Ui.Theme.surface
    border.width: button.visualFocus ? 2 : button.navigation || button.flat ? 0 : 1
    border.color: button.visualFocus || button.filled ? Ui.Theme.primary : Ui.Theme.border
  }
}
