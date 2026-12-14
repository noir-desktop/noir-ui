import QtQuick
import QtQuick.Controls as Controls
import QtQuick.Layouts
import "../ui" as Ui
import ".." as Gallery

// Panels: StateRow, PanelStateCard and PanelSection with every state.

Rectangle {
  color: Ui.Theme.background

  function scrollTo(name) {
    var map = { "StateRow": rowSection, "PanelStateCard": cardSection, "PanelSection": sectionSection };
    var item = map[name];
    if (item) {
      view.contentItem.contentY = Math.min(item.y, Math.max(0, view.contentHeight - view.availableHeight));
    }
  }

  Controls.ScrollView {
    id: view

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
        crumb: "Panels"
        title: "Panels"
        description: "Group controls and show what a surface needs from the user."
        sections: ["StateRow", "PanelStateCard", "PanelSection"]
        onSectionClicked: section => scrollTo(section)
      }

      ColumnLayout {
        id: rowSection

        Layout.fillWidth: true
        spacing: 8

        Text {
          text: "StateRow"
          color: Ui.Theme.foreground
          font.family: "Inter"
          font.pixelSize: 22
          font.weight: Font.DemiBold
        }

        Text {
          text: "Show a status with optional detail and an action."
          color: Ui.Theme.mutedForeground
          font.family: "Inter"
          font.pixelSize: 14
          Layout.fillWidth: true
        }

        GridLayout {
          Layout.fillWidth: true
          Layout.topMargin: 8
          columns: 3
          columnSpacing: 16
          rowSpacing: 16

          Repeater {
            model: ["Message only", "With detail", "With action", "Disabled action", "Loading", "Emphasized action"]

            ColumnLayout {
              Layout.fillWidth: true
              spacing: 4

              Text {
                text: modelData
                color: Ui.Theme.mutedForeground
                font.family: "JetBrains Mono"
                font.pixelSize: 12
              }

              Ui.StateRow {
                Layout.fillWidth: true
                iconName: (index === 2 || index === 4) ? "wifi" : (index === 5 ? "" : "")
                iconTint: Ui.Theme.mutedForeground
                spinning: index === 4
                message: index === 0 ? "Muted" : (index === 1 ? "Muted" : (index === 2 ? "No signal" : (index === 3 ? "Update ready" : (index === 4 ? "Connecting" : "Low battery"))))
                detail: index === 1 ? "Microphone off" : (index === 2 ? "Could not reach the network" : (index === 4 ? "Waiting for the device" : ""))
                actionLabel: index === 2 ? "Retry" : (index === 3 ? "Install" : (index === 5 ? "Save work" : ""))
                actionEnabled: index !== 3
                emphasizeAction: index === 5
              }
            }
          }
        }

        Gallery.CodeSnippet {
          Layout.fillWidth: true
          Layout.topMargin: 8
          code: "Ui.StateRow { message: \"Muted\"; detail: \"Microphone off\" }"
        }
      }

      ColumnLayout {
        id: cardSection

        Layout.fillWidth: true
        spacing: 8

        Text {
          text: "PanelStateCard"
          color: Ui.Theme.foreground
          font.family: "Inter"
          font.pixelSize: 22
          font.weight: Font.DemiBold
        }

        Text {
          text: "Surface a panel-level status or recovery action."
          color: Ui.Theme.mutedForeground
          font.family: "Inter"
          font.pixelSize: 14
          Layout.fillWidth: true
        }

        GridLayout {
          Layout.fillWidth: true
          Layout.topMargin: 8
          columns: 3
          columnSpacing: 16
          rowSpacing: 16

          Repeater {
            model: ["Plain", "With action", "Disabled action", "Accent border", "Loading"]

            ColumnLayout {
              Layout.fillWidth: true
              spacing: 4

              Text {
                text: modelData
                color: Ui.Theme.mutedForeground
                font.family: "JetBrains Mono"
                font.pixelSize: 12
              }

              Ui.PanelStateCard {
                Layout.fillWidth: true
                iconName: index === 1 ? "wifi" : (index === 3 ? "circle-alert" : (index === 4 ? "refresh-cw" : ""))
                iconTint: Ui.Theme.mutedForeground
                spinning: index === 4
                message: index === 0 ? "No signal" : (index === 1 ? "Could not reach the network" : (index === 2 ? "Update ready" : (index === 3 ? "Attention needed" : "Syncing")))
                actionLabel: index === 1 ? "Retry" : (index === 2 ? "Install" : (index === 3 ? "Review" : ""))
                actionEnabled: index !== 2
                accentBorder: index === 3
              }
            }
          }
        }

        Gallery.CodeSnippet {
          Layout.fillWidth: true
          Layout.topMargin: 8
          code: "Ui.PanelStateCard { message: \"No signal\"; actionLabel: \"Retry\" }"
        }
      }

      ColumnLayout {
        id: sectionSection

        Layout.fillWidth: true
        spacing: 8

        Text {
          text: "PanelSection"
          color: Ui.Theme.foreground
          font.family: "Inter"
          font.pixelSize: 22
          font.weight: Font.DemiBold
        }

        Text {
          text: "Group related content with an optional heading."
          color: Ui.Theme.mutedForeground
          font.family: "Inter"
          font.pixelSize: 14
          Layout.fillWidth: true
        }

        GridLayout {
          Layout.fillWidth: true
          Layout.topMargin: 8
          columns: 2
          columnSpacing: 16
          rowSpacing: 16

          Repeater {
            model: ["With heading", "Without heading"]

            ColumnLayout {
              Layout.fillWidth: true
              spacing: 4

              Text {
                text: modelData
                color: Ui.Theme.mutedForeground
                font.family: "JetBrains Mono"
                font.pixelSize: 12
              }

              Ui.PanelSection {
                Layout.fillWidth: true
                title: index === 0 ? "Audio" : ""

                Ui.Toggle {
                  checked: true
                }
              }
            }
          }
        }

        Gallery.CodeSnippet {
          Layout.fillWidth: true
          Layout.topMargin: 8
          code: "Ui.PanelSection { title: \"Audio\" }"
        }
      }
    }
  }
}
