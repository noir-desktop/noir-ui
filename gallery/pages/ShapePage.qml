import QtQuick
import QtQuick.Controls as Controls
import QtQuick.Layouts
import "../ui" as Ui
import ".." as Gallery

// Shape: corner radii and frame border tokens.
Rectangle {
  id: root

  color: Ui.Theme.background

  component SampleCard: Rectangle {
    property string heading: ""
    property string tokenText: ""
    default property alias sampleBody: bodyCol.data

    Layout.fillWidth: true
    radius: Ui.Tokens.radiusCard
    color: Ui.Theme.elevated
    border.width: 1
    border.color: Ui.Theme.border
    implicitHeight: bodyCol.implicitHeight + 32

    ColumnLayout {
      id: bodyCol
      anchors.fill: parent
      anchors.margins: 16
      spacing: 10

      RowLayout {
        Layout.fillWidth: true

        Text {
          Layout.fillWidth: true
          text: heading
          color: Ui.Theme.foreground
          font.family: "Inter"
          font.pixelSize: 15
          font.weight: Font.Medium
        }

        Text {
          text: tokenText
          color: Ui.Theme.mutedForeground
          font.family: "JetBrains Mono"
          font.pixelSize: 12
        }
      }
    }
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
        crumb: "Shape"
        title: "Shape"
        description: "Corner radii and frame ring limits shared across QML and GTK."
      }

      RowLayout {
        Layout.fillWidth: true
        spacing: 16

        SampleCard {
          heading: "Frame corner"
          tokenText: "radiusFrame: " + Ui.Tokens.radiusFrame + " px"

          Rectangle {
            objectName: "gallery-shape-corner"
            Layout.fillWidth: true
            implicitHeight: 96
            color: Ui.Theme.background
            clip: true

            Rectangle {
              anchors.fill: parent
              anchors.topMargin: 12
              anchors.leftMargin: 12
              radius: Ui.Tokens.radiusFrame
              color: Ui.Theme.surface
              border.width: 1
              border.color: Ui.Theme.border
            }
          }
        }

        SampleCard {
          heading: "Card"
          tokenText: "radiusCard: " + Ui.Tokens.radiusCard + " px"

          Rectangle {
            objectName: "gallery-shape-card"
            Layout.fillWidth: true
            implicitHeight: 96
            radius: Ui.Tokens.radiusCard
            color: Ui.Theme.surface
            border.width: 1
            border.color: Ui.Theme.border
          }
        }

        SampleCard {
          heading: "Pill"
          tokenText: "radiusPill: " + Ui.Tokens.radiusPill + " px"

          Item {
            Layout.fillWidth: true
            implicitHeight: 96

            Rectangle {
              objectName: "gallery-shape-pill"
              anchors.centerIn: parent
              width: 160
              height: 44
              radius: Ui.Tokens.radiusPill
              color: Ui.Theme.primary
            }
          }
        }
      }

      SampleCard {
        heading: "Frame border"
        tokenText: "frameBorder: " + Ui.Tokens.frameBorder + " px (max " + Ui.Tokens.frameBorderMax + " px)"

        RowLayout {
          Layout.fillWidth: true
          spacing: 16

          Repeater {
            model: [
              { name: "gallery-shape-ring-0", px: 0, label: "0 px" },
              { name: "gallery-shape-ring-8", px: Ui.Tokens.frameBorder, label: "frameBorder (" + Ui.Tokens.frameBorder + " px)" },
              { name: "gallery-shape-ring-16", px: 16, label: "16 px" }
            ]

            ColumnLayout {
              required property var modelData
              Layout.fillWidth: true
              spacing: 6

              Rectangle {
                objectName: modelData.name
                Layout.fillWidth: true
                implicitHeight: 72
                radius: Ui.Tokens.radiusCard
                color: Ui.Theme.surface
                border.width: modelData.px
                border.color: Ui.Theme.background
              }

              Text {
                text: modelData.label
                color: Ui.Theme.mutedForeground
                font.family: "JetBrains Mono"
                font.pixelSize: 12
              }
            }
          }
        }
      }
    }
  }
}
