import QtQuick
import QtQuick.Layouts

// Frame settings row: the line is at least 48 px high with an optional
// icon slot on the left, the label with an optional description, and the
// control slotted at the right. An optional error line shows underneath.
Item {
  id: root

  property string iconName: ""
  property string label: ""
  property string description: ""
  property bool descriptionMono: false
  property string errorText: ""
  property alias frameItem: rowFrame
  property alias lineItem: line
  property alias titleItem: titleText
  property alias descriptionItem: descriptionText
  property alias controlWidth: slot.width
  default property alias control: slot.data

  width: parent.width
  implicitHeight: body.implicitHeight
  // Full-width block: when hosted in a layout (e.g. Card body), the layout
  // ignores width bindings, so claim the fill explicitly. Ignored outside
  // layouts, where width: parent.width above applies.
  Layout.fillWidth: true

  Rectangle {
    id: rowFrame

    width: parent.width
    implicitHeight: body.implicitHeight
    radius: Tokens.rowRadius
    color: Theme.elevated

    ColumnLayout {
      id: body

      width: parent.width
      spacing: 4

      Item {
        id: line

        Layout.fillWidth: true
        implicitHeight: Tokens.rowHeight
        Layout.preferredHeight: Math.max(Tokens.rowHeight, labels.implicitHeight, slot.height)

        Rectangle {
          id: iconSlot

          visible: root.iconName !== ""
          anchors.left: parent.left
          anchors.leftMargin: 12
          anchors.verticalCenter: parent.verticalCenter
          width: 32
          height: 32
          radius: 16
          color: Theme.border

          Icon {
            anchors.centerIn: parent
            width: 18
            height: 18
            name: root.iconName
            tint: Theme.mutedForeground
          }
        }

        ColumnLayout {
          id: labels

          anchors.left: root.iconName !== "" ? iconSlot.right : parent.left
          anchors.leftMargin: root.iconName !== "" ? 8 : 12
          anchors.right: slot.left
          anchors.rightMargin: 12
          anchors.verticalCenter: parent.verticalCenter
          spacing: 2

          Text {
            id: titleText

            Layout.fillWidth: true
            color: Theme.foreground
            font.family: "Inter"
            font.pixelSize: 14
            lineHeight: 19
            lineHeightMode: Text.FixedHeight
            font.weight: Font.Medium
            text: root.label
            elide: Text.ElideRight
          }

          Text {
            id: descriptionText

            visible: root.description !== ""
            Layout.fillWidth: true
            color: Theme.mutedForeground
            font.family: root.descriptionMono ? "JetBrains Mono" : "Inter"
            font.pixelSize: 12
            lineHeight: 17
            lineHeightMode: Text.FixedHeight
            text: root.description
            elide: Text.ElideRight
          }
        }

        Item {
          id: slot

          anchors.right: parent.right
          anchors.rightMargin: 12
          anchors.verticalCenter: parent.verticalCenter
          width: childrenRect.width
          height: childrenRect.height
        }
      }

      Text {
        visible: root.errorText !== ""
        Layout.fillWidth: true
        leftPadding: 12
        rightPadding: 12
        bottomPadding: 8
        color: Theme.destructive
        font.family: "Inter"
        font.pixelSize: 12
        text: root.errorText
      }
    }
  }
}
