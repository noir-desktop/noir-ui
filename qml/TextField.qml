import QtQuick
import QtQuick.Controls as Controls

// Single-line text input in the frame style: elevated fill, 1 px outline
// at rest and a 2 px primary ring on focus. The embedded variant drops
// the rest border and shows a leading icon; it backs search fields. The
// pill variant is the 44 px sign-in field: a 1 px border that turns
// primary on focus (destructive on error), a leading icon and an optional
// 28 px round action (actionIcon) that stays dim until actionEnabled.
Controls.TextField {
  id: root

  property string variant: "outlined"
  property string iconName: ""
  property bool error: false
  property bool clearable: false
  property string actionIcon: ""
  property bool actionEnabled: false
  property string actionName: ""
  property alias backgroundItem: fieldBackground
  property alias iconItem: leadingIcon
  property alias clearItem: clearButton
  property alias actionItem: actionCircle
  property alias actionIconItem: actionGlyph

  readonly property bool isPill: root.variant === "pill"
  readonly property bool hasAction: root.isPill && root.actionIcon !== ""

  signal actionTriggered

  implicitHeight: root.isPill ? 44 : 32
  leftPadding: root.isPill ? (root.iconName !== "" ? 40 : 14)
    : root.iconName !== "" ? 30 : 10
  rightPadding: root.hasAction ? 51
    : root.isPill ? 14
    : root.clearable && root.text !== "" ? 30 : 10
  color: Theme.foreground
  placeholderTextColor: Theme.mutedForeground
  selectionColor: Theme.primary
  selectedTextColor: Theme.primaryForeground
  font.family: "Inter"
  font.pixelSize: root.isPill ? 14 : 13

  Accessible.name: root.placeholderText

  background: Rectangle {
    id: fieldBackground

    radius: root.isPill ? height / 2 : root.variant === "embedded" ? 16 : 8
    color: Theme.elevated
    border.width: {
      if (root.isPill) {
        return 1;
      }
      if (root.activeFocus) {
        return 2;
      }
      if (root.variant === "embedded") {
        return 0;
      }
      return 1;
    }
    border.color: {
      if (root.error) {
        return Theme.destructive;
      }
      if (root.activeFocus) {
        return Theme.primary;
      }
      if (root.variant === "embedded") {
        return "transparent";
      }
      if (root.isPill) {
        return Theme.border;
      }
      return Theme.outline;
    }

    Icon {
      id: leadingIcon

      visible: root.iconName !== ""
      anchors.left: parent.left
      anchors.leftMargin: root.isPill ? 14 : 10
      anchors.verticalCenter: parent.verticalCenter
      width: root.isPill ? 16 : 14
      height: root.isPill ? 16 : 14
      name: root.iconName
      tint: Theme.mutedForeground
    }

  }

  Rectangle {
    id: actionCircle

    visible: root.hasAction
    anchors.right: parent.right
    anchors.rightMargin: 13
    anchors.verticalCenter: parent.verticalCenter
    width: 28
    height: 28
    radius: 14
    color: root.actionEnabled ? Theme.primary : Theme.border

    Accessible.role: Accessible.Button
    Accessible.name: root.actionName

    Icon {
      id: actionGlyph

      anchors.centerIn: parent
      width: 16
      height: 16
      name: root.actionIcon
      tint: root.actionEnabled ? Theme.primaryForeground : Theme.faintForeground
    }

    MouseArea {
      anchors.fill: parent
      enabled: root.actionEnabled
      cursorShape: root.actionEnabled ? Qt.PointingHandCursor : Qt.ArrowCursor
      onClicked: root.actionTriggered()
    }
  }

  IconButton {
    id: clearButton

    visible: root.clearable && root.text !== ""
    anchors.right: parent.right
    anchors.rightMargin: 2
    anchors.verticalCenter: parent.verticalCenter
    iconName: "x"
    accessibleName: "Clear text"
    onClicked: {
      root.text = "";
      root.forceActiveFocus();
    }
  }
}
