import QtQuick
import QtQuick.Controls as Controls
import QtQuick.Layouts
import "../ui" as Ui
import ".." as Gallery

// Foundations: color, typography, spacing, radius and ANSI palette.

Rectangle {
  color: Ui.Theme.background

  function variantPalette() {
    return Ui.Theme.variant === "light" ? Ui.Tokens.light : Ui.Tokens.dark;
  }

  function groupEntries(group) {
    var out = [];
    var keys = Object.keys(group);
    for (var i = 0; i < keys.length; i++) {
      out.push({
        name: keys[i],
        hex: String(group[keys[i]])
      });
    }
    return out;
  }

  function ansiEntries(plane) {
    var out = [];
    var keys = Object.keys(variantPalette().ansi[plane]);
    for (var i = 0; i < keys.length; i++) {
      out.push({
        name: keys[i],
        hex: String(variantPalette().ansi[plane][keys[i]])
      });
    }
    return out;
  }

  function scrollTo(section) {
    const groups = {
      "Color": colors,
      "Typography": typography,
      "Spacing": spacingSection,
      "Radius": radiusSection,
      "ANSI palette": ansiSection
    };
    const item = groups[section];
    if (item) {
      const target = item.mapToItem(view.contentItem.contentItem, 0, 0).y;
      view.contentItem.contentY = Math.min(target, Math.max(0, view.contentHeight - view.availableHeight));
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
        crumb: "Foundations"
        title: "Foundations"
        description: "The color, type and spacing behind every Noir surface."
        sections: ["Color", "Typography", "Spacing", "Radius", "ANSI palette"]
        onSectionClicked: section => scrollTo(section)
      }

      ColumnLayout {
        id: colors

        Layout.fillWidth: true
        spacing: 8

        Text {
          text: "Color"
          color: Ui.Theme.foreground
          font.family: "Inter"
          font.pixelSize: 22
          font.weight: Font.DemiBold
        }

        Text {
          text: "Use surface steps for depth and accents for meaning."
          color: Ui.Theme.mutedForeground
          font.family: "Inter"
          font.pixelSize: 14
          wrapMode: Text.Wrap
          Layout.fillWidth: true
        }

        Text {
          Layout.topMargin: 8
          text: "Surfaces"
          color: Ui.Theme.foreground
          font.family: "Inter"
          font.pixelSize: 13
          font.weight: Font.Medium
        }

        GridLayout {
          Layout.fillWidth: true
          columns: view.availableWidth >= 820 ? 6 : 3
          columnSpacing: 16
          rowSpacing: 16

          Repeater {
            model: groupEntries(variantPalette().surface).filter(entry => entry.name !== "shadow")

            Gallery.SwatchCard {
              Layout.fillWidth: true
              swatchName: modelData.name
              swatchHex: modelData.hex.toUpperCase()
              swatchColor: modelData.hex
            }
          }
        }

        Text {
          Layout.topMargin: 8
          text: "Accents"
          color: Ui.Theme.foreground
          font.family: "Inter"
          font.pixelSize: 13
          font.weight: Font.Medium
        }

        GridLayout {
          Layout.fillWidth: true
          columns: view.availableWidth >= 720 ? 5 : 3
          columnSpacing: 16
          rowSpacing: 16

          Repeater {
            model: groupEntries(variantPalette().accent).filter(entry => entry.name !== "onPrimary")

            Gallery.SwatchCard {
              Layout.fillWidth: true
              swatchName: modelData.name
              swatchHex: modelData.hex.toUpperCase()
              swatchColor: modelData.hex
            }
          }
        }

        Text {
          Layout.topMargin: 8
          text: "Text"
          color: Ui.Theme.foreground
          font.family: "Inter"
          font.pixelSize: 13
          font.weight: Font.Medium
        }

        GridLayout {
          Layout.fillWidth: true
          columns: 3
          columnSpacing: 16
          rowSpacing: 16

          Repeater {
            model: groupEntries(variantPalette().text)

            Gallery.SwatchCard {
              Layout.fillWidth: true
              swatchName: modelData.name
              swatchHeight: 36
              swatchHex: modelData.hex.toUpperCase()
              swatchColor: modelData.hex
            }
          }
        }
      }

      GridLayout {
        Layout.fillWidth: true
        columns: view.availableWidth >= 820 ? 2 : 1
        columnSpacing: 32
        rowSpacing: 22

        ColumnLayout {
          id: typography

          Layout.fillWidth: true
          spacing: 8

          Text {
            text: "Typography"
            color: Ui.Theme.foreground
            font.family: "Inter"
            font.pixelSize: 22
            font.weight: Font.DemiBold
          }

          Text {
            text: "Inter for UI. JetBrains Mono for identifiers and code."
            color: Ui.Theme.mutedForeground
            font.family: "Inter"
            font.pixelSize: 14
            wrapMode: Text.Wrap
            Layout.fillWidth: true
          }

          Rectangle {
            Layout.fillWidth: true
            radius: 12
            color: Ui.Theme.elevated
            implicitHeight: typeSample.implicitHeight + 32
            border.width: 1
            border.color: Ui.Theme.border

            ColumnLayout {
              id: typeSample

              anchors.fill: parent
              anchors.margins: 16
              spacing: 8

              Text {
                Layout.fillWidth: true
                text: "Designed to stay readable."
                color: Ui.Theme.foreground
                font.family: "Inter"
                font.pixelSize: 32
                font.weight: Font.DemiBold
                wrapMode: Text.Wrap
              }

              Gallery.CodeSnippet {
                Layout.fillWidth: true
                code: "color: var(--color-text-primary);"
              }
            }
          }
        }

        ColumnLayout {
          id: spacingSection

          Layout.fillWidth: true
          spacing: 8

          Text {
            text: "Spacing"
            color: Ui.Theme.foreground
            font.family: "Inter"
            font.pixelSize: 22
            font.weight: Font.DemiBold
          }

          Text {
            text: "Use multiples of 4 px for layout."
            color: Ui.Theme.mutedForeground
            font.family: "Inter"
            font.pixelSize: 14
            Layout.fillWidth: true
          }

          Rectangle {
            Layout.fillWidth: true
            radius: 12
            color: Ui.Theme.elevated
            border.width: 1
            border.color: Ui.Theme.border
            implicitHeight: 96

            RowLayout {
              anchors.fill: parent
              anchors.margins: 16
              spacing: 12

              Repeater {
                model: [4, 8, 12, 16, 24, 32]

                ColumnLayout {
                  Layout.alignment: Qt.AlignVCenter
                  spacing: 8

                  Rectangle {
                    Layout.alignment: Qt.AlignHCenter
                    Layout.preferredWidth: modelData
                    Layout.preferredHeight: 12
                    radius: 2
                    color: Ui.Theme.primary
                  }

                  Text {
                    Layout.alignment: Qt.AlignHCenter
                    text: String(modelData)
                    color: Ui.Theme.mutedForeground
                    font.family: "Inter"
                    font.pixelSize: 12
                  }
                }
              }

              Item {
                Layout.fillWidth: true
              }
            }
          }
        }
      }

      ColumnLayout {
        id: radiusSection

        Layout.fillWidth: true
        spacing: 8

        Text {
          text: "Radius"
          color: Ui.Theme.foreground
          font.family: "Inter"
          font.pixelSize: 22
          font.weight: Font.DemiBold
        }

        Text {
          text: "Corners follow the shape and function of each element."
          color: Ui.Theme.mutedForeground
          font.family: "Inter"
          font.pixelSize: 14
          Layout.fillWidth: true
        }

        GridLayout {
          Layout.fillWidth: true
          columns: view.availableWidth >= 820 ? 6 : 3
          columnSpacing: 16
          rowSpacing: 16

          Repeater {
            model: [
              {
                label: "Chip",
                radius: 4
              },
              {
                label: "Control",
                radius: 6
              },
              {
                label: "Surface",
                radius: 8
              },
              {
                label: "Panel",
                radius: 12
              },
              {
                label: "Large panel",
                radius: 16
              },
              {
                label: "Pill",
                radius: 999
              }
            ]

            ColumnLayout {
              Layout.fillWidth: true
              spacing: 4

              Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 44
                radius: modelData.radius
                color: Ui.Theme.elevated
                border.width: 1
                border.color: Ui.Theme.border

                Text {
                  anchors.centerIn: parent
                  text: modelData.radius + " px"
                  color: Ui.Theme.mutedForeground
                  font.family: "Inter"
                  font.pixelSize: 12
                }
              }

              Text {
                text: modelData.label
                color: Ui.Theme.foreground
                font.family: "Inter"
                font.pixelSize: 13
              }
            }
          }
        }
      }

      ColumnLayout {
        id: ansiSection

        Layout.fillWidth: true
        spacing: 8

        Text {
          text: "ANSI palette"
          color: Ui.Theme.foreground
          font.family: "Inter"
          font.pixelSize: 22
          font.weight: Font.DemiBold
        }

        Text {
          text: "Terminal colors for syntax and output."
          color: Ui.Theme.mutedForeground
          font.family: "Inter"
          font.pixelSize: 14
          Layout.fillWidth: true
        }

        Text {
          Layout.topMargin: 8
          text: "Normal"
          color: Ui.Theme.foreground
          font.family: "Inter"
          font.pixelSize: 13
          font.weight: Font.Medium
        }

        GridLayout {
          Layout.fillWidth: true
          columns: view.availableWidth >= 820 ? 8 : 4
          columnSpacing: 16
          rowSpacing: 16

          Repeater {
            model: ansiEntries("normal")

            Gallery.SwatchCard {
              Layout.fillWidth: true
              swatchName: "ansi.normal." + modelData.name
              swatchHex: modelData.hex.toUpperCase()
              swatchColor: modelData.hex
              swatchHeight: 36
            }
          }
        }

        Text {
          Layout.topMargin: 8
          text: "Bright"
          color: Ui.Theme.foreground
          font.family: "Inter"
          font.pixelSize: 13
          font.weight: Font.Medium
        }

        GridLayout {
          Layout.fillWidth: true
          columns: view.availableWidth >= 820 ? 8 : 4
          columnSpacing: 16
          rowSpacing: 16

          Repeater {
            model: ansiEntries("bright")

            Gallery.SwatchCard {
              Layout.fillWidth: true
              swatchName: "ansi.bright." + modelData.name
              swatchHex: modelData.hex.toUpperCase()
              swatchColor: modelData.hex
              swatchHeight: 36
            }
          }
        }
      }
    }
  }
}
