import QtQuick
import QtQuick.Layouts
import "ui" as Ui
import "pages.js" as GalleryPages

// Styleguide shell: header, grouped sidebar and screen loader.

Rectangle {
  id: root

  property int currentIndex: 0

  color: Ui.Theme.background

  ColumnLayout {
    anchors.fill: parent
    spacing: 0

    StyleHeader {
      Layout.fillWidth: true
      Layout.preferredHeight: 64
      Layout.leftMargin: 32
      Layout.rightMargin: 32
    }

    Rectangle {
      Layout.fillWidth: true
      Layout.preferredHeight: 1
      color: Ui.Theme.border
    }

    RowLayout {
      Layout.fillWidth: true
      Layout.fillHeight: true
      spacing: 0

      StyleSidebar {
        Layout.preferredWidth: 232
        Layout.fillHeight: true
        currentIndex: root.currentIndex
        onSelect: index => root.currentIndex = index
      }

      Loader {
        id: pageLoader

        Layout.fillWidth: true
        Layout.fillHeight: true
        objectName: "gallery-page-loader"
        source: "pages/" + GalleryPages.PAGES[root.currentIndex].file
        onStatusChanged: {
          if (status === Loader.Error) {
            console.warn("noir-ui: gallery page failed to load: " + source);
          }
        }
        Text {
          anchors.centerIn: parent
          visible: pageLoader.status === Loader.Error
          text: "Could not load " + GalleryPages.PAGES[root.currentIndex].label + "."
          color: Ui.Theme.destructive
          font.family: "Inter"
          font.pixelSize: 16
          Accessible.role: Accessible.AlertMessage
        }
      }
    }
  }
}
