import QtQuick
import QtQuick.Layouts

// Frame settings card: a raised surface with a title, an optional header
// action, and a default column of rows spaced 8 px apart.
Item {
  id: root

  property string title: ""
  property alias frameItem: frame
  property alias titleItem: titleText
  property alias bodyItem: body
  property alias headerAction: headerSlot.data
  default property alias rows: body.data

  width: parent.width
  implicitHeight: frame.implicitHeight
  // Same full-width contract as Row: survive layout parents (Row, Column
  // or body slots). Harmless under positioners, where width above applies.
  Layout.fillWidth: true

  Rectangle {
    id: frame

    width: root.width
    implicitHeight: content.implicitHeight + Tokens.cardPadding * 2
    color: Theme.surface
    radius: Tokens.radiusCard

    ColumnLayout {
      id: content

      anchors.left: parent.left
      anchors.right: parent.right
      anchors.top: parent.top
      anchors.leftMargin: Tokens.cardPadding
      anchors.rightMargin: Tokens.cardPadding
      anchors.topMargin: Tokens.cardPadding
      anchors.bottomMargin: Tokens.cardPadding
      spacing: Tokens.cardSpacing

      Item {
        Layout.fillWidth: true
        implicitHeight: Math.max(titleText.implicitHeight, headerSlot.childrenRect.height)

        Text {
          id: titleText

          anchors.left: parent.left
          anchors.right: headerSlot.left
          anchors.rightMargin: headerSlot.children.length > 0 ? 8 : 0
          anchors.verticalCenter: parent.verticalCenter
          color: Theme.foreground
          font.family: "Inter"
          font.pixelSize: 18
          lineHeight: 24
          lineHeightMode: Text.FixedHeight
          font.weight: Font.DemiBold
          text: root.title
          elide: Text.ElideRight
        }

        RowLayout {
          id: headerSlot

          anchors.right: parent.right
          anchors.verticalCenter: parent.verticalCenter
          spacing: 8
        }
      }

      // A Column, not a ColumnLayout: pages size children with
      // width: parent.width (Grid, Flow, plain Items), which layouts ignore.
      Column {
        id: body

        Layout.fillWidth: true
        spacing: Tokens.cardSpacing
      }
    }
  }
}
