import QtQuick
import QtQuick.Controls as Controls
import QtQuick.Layouts

// Frame pill action: 28 px (sm) or 32 px (md), border fill at rest and a
// 2 px primary ring on focus. Selected tints the fill with primary;
// primary fills with it. Icon-only buttons are circular.
Controls.AbstractButton {
  id: root

  property string variant: "default"
  property string size: "sm"
  property string iconName: ""
  property color iconTint: root.textColor
  property string label: ""
  property string accessibleName: root.label
  property alias textItem: labelText
  property alias iconItem: buttonIcon

  readonly property bool isPrimary: root.variant === "primary"
  readonly property bool isSelected: root.variant === "selected"
  readonly property bool isGhost: root.variant === "ghost"
  readonly property color restColor: root.isPrimary ? Theme.primary
    : root.isSelected ? Qt.alpha(Theme.primary, 0.18) : Theme.border
  readonly property color hoverColor: root.isPrimary
    ? Qt.tint(Theme.primary, Qt.alpha(Theme.foreground, 0.12))
    : root.isSelected ? Qt.alpha(Theme.primary, 0.26)
    : Qt.tint(Theme.border, Qt.alpha(Theme.foreground, 0.1))
  readonly property color textColor: root.isPrimary ? Theme.primaryForeground
    : root.isSelected ? Theme.primary : Theme.foreground

  leftPadding: root.label === "" ? 0 : 12
  rightPadding: root.label === "" ? 0 : 12
  topPadding: 0
  bottomPadding: 0
  implicitWidth: root.label === "" ? root.implicitHeight : implicitContentWidth + leftPadding + rightPadding
  implicitHeight: root.size === "md" || root.isPrimary ? 32 : 28
  focusPolicy: Qt.StrongFocus
  hoverEnabled: true
  opacity: root.enabled ? 1 : 0.45

  Accessible.role: Accessible.Button
  Accessible.name: root.accessibleName

  HoverHandler {
    cursorShape: root.enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
  }

  Keys.onPressed: event => {
    if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
      root.clicked();
      event.accepted = true;
    }
  }

  contentItem: RowLayout {
    spacing: 6

    Icon {
      id: buttonIcon

      visible: root.iconName !== ""
      Layout.alignment: Qt.AlignVCenter | Qt.AlignHCenter
      Layout.preferredWidth: 14
      Layout.preferredHeight: 14
      name: root.iconName
      tint: root.iconTint
    }

    Text {
      id: labelText

      visible: root.label !== ""
      Layout.alignment: Qt.AlignVCenter
      color: root.textColor
      font.family: "Inter"
      font.pixelSize: 12
      font.weight: root.isSelected || root.isPrimary ? Font.DemiBold : Font.Medium
      textFormat: Text.PlainText
      text: root.label
      verticalAlignment: Text.AlignVCenter
    }
  }

  background: Rectangle {
    radius: Tokens.radiusPill
    color: root.down ? Theme.neutral : root.hovered ? root.hoverColor
      : root.isGhost ? "transparent" : root.restColor
    border.width: root.visualFocus ? 2 : 0
    border.color: Theme.primary

    EaseColor {
      id: buttonHoverEase

      objectName: "buttonHover"
      kind: "hover"
      surface: "panel"
    }

    Behavior on color {
      animation: buttonHoverEase
    }
  }
}
