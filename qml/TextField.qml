import QtQuick
import QtQuick.Controls as Controls

// Single-line text input in the frame style: elevated fill, 1 px outline
// at rest and a 2 px primary ring on focus. The embedded variant drops
// the rest border and shows a leading icon; it backs search fields.
Controls.TextField {
  id: root

  property string variant: "outlined"
  property string iconName: ""
  property bool error: false
  property bool clearable: false
  property alias backgroundItem: fieldBackground
  property alias iconItem: leadingIcon
  property alias clearItem: clearButton

  implicitHeight: 32
  leftPadding: root.iconName !== "" ? 30 : 10
  rightPadding: root.clearable && root.text !== "" ? 30 : 10
  color: Theme.foreground
  placeholderTextColor: Theme.mutedForeground
  selectionColor: Theme.primary
  selectedTextColor: Theme.primaryForeground
  font.family: "Inter"
  font.pixelSize: 13

  Accessible.name: root.placeholderText

  background: Rectangle {
    id: fieldBackground

    radius: root.variant === "embedded" ? 16 : 8
    color: Theme.elevated
    border.width: {
      if (root.activeFocus) {
        return 2;
      }
      if (root.variant === "embedded") {
        return 0;
      }
      return 1;
    }
    border.color: {
      if (root.error && !root.activeFocus) {
        return Theme.destructive;
      }
      if (root.activeFocus) {
        return Theme.primary;
      }
      if (root.variant === "embedded") {
        return "transparent";
      }
      return Theme.outline;
    }

    Icon {
      id: leadingIcon

      visible: root.iconName !== ""
      anchors.left: parent.left
      anchors.leftMargin: 10
      anchors.verticalCenter: parent.verticalCenter
      width: 14
      height: 14
      name: root.iconName
      tint: Theme.mutedForeground
    }

  }

  MouseArea {
    id: clearButton

    visible: root.clearable && root.text !== ""
    anchors.right: parent.right
    anchors.rightMargin: 6
    anchors.verticalCenter: parent.verticalCenter
    width: 20
    height: 20
    cursorShape: Qt.PointingHandCursor
    onClicked: {
      root.text = "";
      root.forceActiveFocus();
    }

    Icon {
      anchors.centerIn: parent
      width: 12
      height: 12
      name: "x"
      tint: Theme.mutedForeground
    }
  }
}
