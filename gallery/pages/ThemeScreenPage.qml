import QtQuick
import QtQuick.Controls as Controls
import QtQuick.Layouts
import "../ui" as Ui
import ".." as Gallery

// Theme: variant comparison, live preview and the Theme contract.

Rectangle {
  color: Ui.Theme.background

  function applySample() {
    Ui.Theme.apply({
      primary: "#112233",
      secondary: "#234E52",
      tertiary: "#365314",
      neutral: "#3F3F46",
      background: "#18181B",
      surface: "#27272A",
      border: "#52525B",
      foreground: "#FAFAF9",
      mutedForeground: "#A1A1AA",
      success: "#34D399",
      warning: "#F5A623",
      destructive: "#FF7B72",
      elevated: "#27272A",
      faintForeground: "#71717A"
    });
  }

  function applyPartial() {
    Ui.Theme.apply({ primary: "#112233", background: "#445566" });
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
        crumb: "Theme"
        title: "Theme"
        description: "Compare the Terminal Noir variants on the same components."
      }

      GridLayout {
        Layout.fillWidth: true
        columns: width >= 650 ? 2 : 1
        columnSpacing: 16
        rowSpacing: 8

        RowLayout {
          Layout.fillWidth: true
          spacing: 8

          Controls.ButtonGroup {
            id: variantGroup
          }

          Gallery.GalleryButton {
            text: "Noir"
            iconName: "moon"
            checkable: true
            checked: Ui.Theme.variant === "dark"
            Controls.ButtonGroup.group: variantGroup
            onClicked: Ui.Theme.variant = "dark"
          }

          Gallery.GalleryButton {
            text: "Paper"
            iconName: "sun"
            checkable: true
            checked: Ui.Theme.variant === "light"
            Controls.ButtonGroup.group: variantGroup
            onClicked: Ui.Theme.variant = "light"
          }

          Item { Layout.fillWidth: true }
        }

        RowLayout {
          spacing: 8

          Gallery.GalleryButton {
            text: "Apply sample palette"
            onClicked: applySample()
          }

          Gallery.GalleryButton {
            text: "Apply partial palette"
            onClicked: applyPartial()
          }

          Gallery.GalleryButton {
            text: "Reset"
            iconName: "rotate-cw"
            onClicked: Ui.Theme.reset()
          }
        }
      }

      ColumnLayout {
        Layout.fillWidth: true
        spacing: 8

        Text {
          text: "Live preview"
          color: Ui.Theme.foreground
          font.family: "Inter"
          font.pixelSize: 22
          font.weight: Font.DemiBold
        }

        Text {
          text: "The theme changes the surfaces, text and states together."
          color: Ui.Theme.mutedForeground
          font.family: "Inter"
          font.pixelSize: 14
          Layout.fillWidth: true
        }

        RowLayout {
          Layout.fillWidth: true
          spacing: 16

          Rectangle {
            Layout.fillWidth: true
            radius: 12
            color: Ui.Tokens.dark.surface.base
            border.width: 1
            border.color: Ui.Tokens.dark.surface.border
            implicitHeight: 150

            ColumnLayout {
              anchors.fill: parent
              anchors.margins: 16
              spacing: 8

              RowLayout {
                spacing: 6

                Ui.Icon {
                  Layout.preferredWidth: 14
                  Layout.preferredHeight: 14
                  name: "moon"
                  tint: Ui.Tokens.dark.accent.primary
                }

                Text {
                  text: "Noir"
                  color: Ui.Tokens.dark.text.primary
                  font.family: "Inter"
                  font.pixelSize: 13
                  font.weight: Font.Medium
                }
              }

              Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: 8
                color: Ui.Tokens.dark.surface.elevated

                ColumnLayout {
                  anchors.fill: parent
                  anchors.margins: 12
                  spacing: 4

                  Text {
                    text: "Audio"
                    color: Ui.Tokens.dark.text.muted
                    font.family: "Inter"
                    font.pixelSize: 12
                  }

                  RowLayout {
                    Layout.fillWidth: true

                    Text {
                      Layout.fillWidth: true
                      text: "Microphone"
                      color: Ui.Tokens.dark.text.primary
                      font.family: "Inter"
                      font.pixelSize: 13
                    }

                    Rectangle {
                      Layout.preferredWidth: 36
                      Layout.preferredHeight: 20
                      radius: 10
                      color: Ui.Tokens.dark.accent.primary

                      Rectangle {
                        width: 14
                        height: 14
                        radius: 7
                        anchors.verticalCenter: parent.verticalCenter
                        x: 19
                        color: Ui.Tokens.dark.surface.base
                      }
                    }
                  }
                }
              }
            }
          }

          Rectangle {
            Layout.fillWidth: true
            radius: 12
            color: Ui.Tokens.light.surface.base
            border.width: 1
            border.color: Ui.Tokens.light.surface.border
            implicitHeight: 150

            ColumnLayout {
              anchors.fill: parent
              anchors.margins: 16
              spacing: 8

              RowLayout {
                spacing: 6

                Ui.Icon {
                  Layout.preferredWidth: 14
                  Layout.preferredHeight: 14
                  name: "sun"
                  tint: Ui.Tokens.light.accent.primary
                }

                Text {
                  text: "Paper"
                  color: Ui.Tokens.light.text.primary
                  font.family: "Inter"
                  font.pixelSize: 13
                  font.weight: Font.Medium
                }
              }

              Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: 8
                color: Ui.Tokens.light.surface.elevated

                ColumnLayout {
                  anchors.fill: parent
                  anchors.margins: 12
                  spacing: 4

                  Text {
                    text: "Audio"
                    color: Ui.Tokens.light.text.muted
                    font.family: "Inter"
                    font.pixelSize: 12
                  }

                  RowLayout {
                    Layout.fillWidth: true

                    Text {
                      Layout.fillWidth: true
                      text: "Microphone"
                      color: Ui.Tokens.light.text.primary
                      font.family: "Inter"
                      font.pixelSize: 13
                    }

                    Rectangle {
                      Layout.preferredWidth: 36
                      Layout.preferredHeight: 20
                      radius: 10
                      color: Ui.Tokens.light.accent.primary

                      Rectangle {
                        width: 14
                        height: 14
                        radius: 7
                        anchors.verticalCenter: parent.verticalCenter
                        x: 19
                        color: Ui.Tokens.light.surface.base
                      }
                    }
                  }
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
          text: "Paper colors"
          color: Ui.Theme.foreground
          font.family: "Inter"
          font.pixelSize: 22
          font.weight: Font.DemiBold
        }

        Text {
          text: "Semantic roles keep their meaning across both variants."
          color: Ui.Theme.mutedForeground
          font.family: "Inter"
          font.pixelSize: 14
          Layout.fillWidth: true
        }

        GridLayout {
          Layout.fillWidth: true
          columns: 3
          columnSpacing: 16
          rowSpacing: 16

          Repeater {
            model: [
              { name: "Base", hex: Ui.Tokens.light.surface.base },
              { name: "Raised", hex: Ui.Tokens.light.surface.raised },
              { name: "Elevated", hex: Ui.Tokens.light.surface.elevated },
              { name: "Primary", hex: Ui.Tokens.light.accent.primary },
              { name: "Success", hex: Ui.Tokens.light.accent.success },
              { name: "Error", hex: Ui.Tokens.light.accent.error }
            ]

            Gallery.SwatchCard {
              Layout.fillWidth: true
              swatchName: modelData.name
              swatchHex: String(modelData.hex).toUpperCase()
              swatchColor: modelData.hex
            }
          }
        }

        Gallery.CodeSnippet {
          Layout.fillWidth: true
          Layout.topMargin: 8
          code: "Ui.Theme.variant = \"light\""
        }
      }
    }
  }
}
