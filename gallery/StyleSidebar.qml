import QtQuick
import QtQuick.Layouts
import "ui" as Ui
import "pages.js" as GalleryPages

Rectangle {
  id: sidebar

  property int currentIndex: 0
  signal select(int index)

  color: Ui.Theme.surface

  ColumnLayout {
    anchors.fill: parent
    anchors.leftMargin: 16
    anchors.rightMargin: 16
    anchors.topMargin: 30
    spacing: 18

    Repeater {
      model: GalleryPages.GROUPS

      ColumnLayout {
        required property var modelData

        Layout.fillWidth: true
        spacing: 5

        Text {
          Layout.leftMargin: 10
          text: modelData.label
          color: Ui.Theme.mutedForeground
          font.family: "Inter"
          font.pixelSize: 12
          font.weight: Font.DemiBold
        }

        Repeater {
          model: modelData.pages

          GalleryButton {
            id: entry

            required property string modelData
            readonly property int pageIndex: GalleryPages.PAGES.findIndex(page => page.id === modelData)
            readonly property var page: GalleryPages.PAGES[pageIndex]

            Layout.fillWidth: true
            objectName: "gallery-nav-" + modelData
            navigation: true
            text: page.label
            iconName: page.icon
            selected: sidebar.currentIndex === pageIndex
            onClicked: sidebar.select(pageIndex)
          }
        }
      }
    }

    Item {
      Layout.fillHeight: true
    }
  }

  Rectangle {
    anchors.right: parent.right
    height: parent.height
    width: 1
    color: Ui.Theme.border
  }
}
