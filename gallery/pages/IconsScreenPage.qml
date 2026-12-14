import QtQuick
import QtQuick.Controls as Controls
import QtQuick.Layouts
import Qt.labs.folderlistmodel
import "../ui" as Ui
import ".." as Gallery

// Icons: filterable card grid, tint and size, with the icon count.

Rectangle {
  id: root

  color: Ui.Theme.background

  property string filter: ""
  property string tintKey: "foreground"
  property real iconSize: 20
  readonly property string query: filter.trim().toLowerCase()

  function currentTint() {
    if (tintKey === "primary") {
      return Ui.Theme.primary;
    }
    if (tintKey === "destructive") {
      return Ui.Theme.destructive;
    }
    return Ui.Theme.foreground;
  }

  function baseName(fileName) {
    return String(fileName).replace(/\.svg$/, "");
  }

  FolderListModel {
    id: iconModel

    folder: Qt.resolvedUrl("../ui/icons")
    nameFilters: ["*.svg"]
    showDirs: false
  }

  Controls.ScrollView {
    anchors.fill: parent
    anchors.topMargin: 26
    anchors.bottomMargin: 26
    anchors.leftMargin: Math.min(52, Math.round(parent.width * 0.035))
    anchors.rightMargin: anchors.leftMargin
    contentWidth: availableWidth
    Controls.ScrollBar.horizontal.policy: Controls.ScrollBar.AlwaysOff
    clip: true

    ColumnLayout {
      width: parent.width
      spacing: 22

      Gallery.ScreenHeader {
        crumb: "Icons"
        title: "Icons"
        description: "Browse the Lucide glyphs bundled with Noir UI."
      }

      GridLayout {
        Layout.fillWidth: true
        columns: width >= 740 ? 2 : 1
        columnSpacing: 16
        rowSpacing: 8

        Gallery.GalleryTextField {
          Layout.fillWidth: true
          Layout.preferredWidth: 320
          Layout.minimumWidth: 180
          Layout.maximumWidth: 420
          placeholderText: "Filter icons by name"
          Accessible.name: placeholderText
          onTextChanged: root.filter = text
        }

        RowLayout {
          Layout.fillWidth: true
          spacing: 8

          Controls.ButtonGroup {
            id: tintGroup
          }

          Gallery.GalleryButton {
            text: "Foreground"
            checkable: true
            checked: root.tintKey === "foreground"
            Controls.ButtonGroup.group: tintGroup
            onClicked: root.tintKey = "foreground"
          }

          Gallery.GalleryButton {
            text: "Accent"
            checkable: true
            checked: root.tintKey === "primary"
            Controls.ButtonGroup.group: tintGroup
            onClicked: root.tintKey = "primary"
          }

          Gallery.GalleryButton {
            text: "Destructive"
            checkable: true
            checked: root.tintKey === "destructive"
            Controls.ButtonGroup.group: tintGroup
            onClicked: root.tintKey = "destructive"
          }

          Item { Layout.fillWidth: true }

          Text {
            text: "Size"
            color: Ui.Theme.mutedForeground
            font.family: "Inter"
            font.pixelSize: 13
          }

          Ui.Slider {
            Layout.preferredWidth: 82
            accessibleName: "Icon size"
            value: (root.iconSize - 12) / 36
            onMoved: root.iconSize = 12 + value * 36
          }

          Text {
            text: Math.round(root.iconSize) + " px"
            color: Ui.Theme.mutedForeground
            font.family: "JetBrains Mono"
            font.pixelSize: 12
          }
        }
      }

      ColumnLayout {
        Layout.fillWidth: true
        spacing: 8

        RowLayout {
          Layout.fillWidth: true

          Text {
            Layout.fillWidth: true
            text: "Icon library"
            color: Ui.Theme.foreground
            font.family: "Inter"
            font.pixelSize: 22
            font.weight: Font.DemiBold
          }

          Text {
            objectName: "gallery-icon-count"
            text: visibleIcons.count + " icons"
            color: Ui.Theme.mutedForeground
            font.family: "Inter"
            font.pixelSize: 13
          }
        }

        Text {
          visible: visibleIcons.count === 0
          text: "No icons match your search."
          color: Ui.Theme.mutedForeground
          font.family: "Inter"
          font.pixelSize: 14
        }

        GridLayout {
          id: visibleIcons

          readonly property int count: Array.from(children).filter(item => item.objectName === "icon-tile" && item.visible).length
          Layout.fillWidth: true
          columns: width >= 800 ? 6 : 4
          columnSpacing: 8
          rowSpacing: 8

          Repeater {
            model: iconModel

            Rectangle {
              objectName: "icon-tile"
              Layout.fillWidth: true
              Layout.preferredHeight: 72
              radius: 8
              color: Ui.Theme.surface
              border.width: 1
              border.color: Ui.Theme.border
              visible: root ? root.baseName(fileName).includes(root.query) : false

              ColumnLayout {
                anchors.centerIn: parent
                spacing: 6

                Ui.Icon {
                  Layout.alignment: Qt.AlignHCenter
                  Layout.preferredWidth: (root?.iconSize ?? 20)
                  Layout.preferredHeight: (root?.iconSize ?? 20)
                  name: root?.baseName(fileName) ?? ""
                  tint: root?.currentTint() ?? Ui.Theme.foreground
                }

                Text {
                  Layout.alignment: Qt.AlignHCenter
                  text: root?.baseName(fileName) ?? ""
                  color: Ui.Theme.mutedForeground
                  font.family: "JetBrains Mono"
                  font.pixelSize: 11
                }
              }
            }
          }
        }
      }

      ColumnLayout {
        Layout.fillWidth: true
        spacing: 8

        Text {
          text: "Icon"
          color: Ui.Theme.foreground
          font.family: "Inter"
          font.pixelSize: 22
          font.weight: Font.DemiBold
        }

        Text {
          text: "Use the glyph name and a semantic tint."
          color: Ui.Theme.mutedForeground
          font.family: "Inter"
          font.pixelSize: 14
          Layout.fillWidth: true
        }

        Gallery.CodeSnippet {
          Layout.fillWidth: true
          code: "Ui.Icon { name: \"moon\"; tint: Ui.Theme.foreground }"
        }
      }
    }
  }
}
