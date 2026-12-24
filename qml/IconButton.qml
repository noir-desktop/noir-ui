import QtQuick
import QtQuick.Controls as Controls

// Circular icon-only action: 28 px (sm) or 32 px (md), same frame fill
// as Button without a label, with a 2 px primary ring on focus.
Controls.AbstractButton {
  id: root

  required property string accessibleName
  property string iconName: ""
  property string size: "sm"
  property alias iconItem: buttonIcon
  // The button has no text, so it names itself on hover. `tooltipText`
  // defaults to `accessibleName`; `tooltipEnabled: false` turns it off.
  property string tooltipText: ""
  property string tooltipPlacement: "bottom"
  property bool tooltipEnabled: true
  property int tooltipDelay: 400
  property alias tooltipItem: nameTip

  implicitWidth: root.size === "md" ? 32 : 28
  implicitHeight: root.size === "md" ? 32 : 28
  focusPolicy: Qt.StrongFocus
  hoverEnabled: true
  opacity: root.enabled ? 1 : 0.45
  padding: 0

  Accessible.role: Accessible.Button
  Accessible.name: root.accessibleName

  Tooltip {
    id: nameTip

    text: root.tooltipText !== "" ? root.tooltipText : root.accessibleName
    placement: root.tooltipPlacement
    active: root.tooltipEnabled
    delay: root.tooltipDelay
  }

  HoverHandler {
    cursorShape: root.enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
  }

  Keys.onPressed: event => {
    if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
      root.clicked();
      event.accepted = true;
    }
  }

  contentItem: Item {
    Icon {
      id: buttonIcon

      anchors.centerIn: parent
      width: 14
      height: 14
      name: root.iconName
      tint: Theme.foreground
    }
  }

  background: Rectangle {
    radius: Tokens.radiusPill
    color: root.down ? Theme.neutral
      : root.hovered ? Qt.tint(Theme.border, Qt.alpha(Theme.foreground, 0.1)) : Theme.border
    border.width: root.visualFocus ? 2 : 0
    border.color: Theme.primary

    EaseColor {
      id: iconButtonHoverEase

      objectName: "iconButtonHover"
      kind: "hover"
      surface: "panel"
    }

    Behavior on color {
      animation: iconButtonHoverEase
    }
  }
}
