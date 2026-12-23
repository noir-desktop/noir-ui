import QtQuick
import QtQuick.Controls as Controls
import QtQuick.Layouts
import "../ui" as Ui
import ".." as Gallery

// Controls: Avatar, TextField, Toggle, Slider and PanelPill with every state visible.

Rectangle {
  color: Ui.Theme.background

  function scrollTo(name) {
    var map = { "Avatar": avatarSection, "TextField": textFieldSection, "Button": buttonSection, "IconButton": iconButtonSection, "Chip": chipSection, "Select": selectSection, "SegmentedControl": segmentedSection, "Row": rowSection, "Card": cardSection, "Toggle": toggleSection, "Slider": sliderSection, "PanelPill": pillSection };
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
        crumb: "Controls"
        title: "Controls"
        description: "Switches, sliders and actions, with every state visible."
        sections: ["Avatar", "TextField", "Button", "IconButton", "Chip", "Select", "SegmentedControl", "Row", "Card", "Toggle", "Slider", "PanelPill"]
        onSectionClicked: section => scrollTo(section)
      }

      ColumnLayout {
        id: avatarSection

        Layout.fillWidth: true
        spacing: 8

        Text {
          text: "Avatar"
          color: Ui.Theme.foreground
          font.family: "Inter"
          font.pixelSize: 22
          font.weight: Font.DemiBold
        }

        Text {
          text: "Who the surface is talking to, at three sizes."
          color: Ui.Theme.mutedForeground
          font.family: "Inter"
          font.pixelSize: 14
          Layout.fillWidth: true
        }

        GridLayout {
          Layout.fillWidth: true
          Layout.topMargin: 8
          columns: 3
          columnSpacing: 12
          rowSpacing: 8

          Repeater {
            model: [{ label: "24", size: 24, name: "Ada" }, { label: "32", size: 32, name: "Ada" }, { label: "64", size: 64, name: "Ada" }]

            ColumnLayout {
              Layout.fillWidth: true
              spacing: 4

              Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 74
                radius: 8
                color: Ui.Theme.elevated
                border.width: 1
                border.color: Ui.Theme.border

                Ui.Avatar {
                  anchors.centerIn: parent
                  size: modelData.size
                  fallbackName: modelData.name
                }
              }

              Text {
                text: modelData.label
                color: Ui.Theme.mutedForeground
                font.family: "Inter"
                font.pixelSize: 12
              }
            }
          }
        }

        Gallery.CodeSnippet {
          Layout.fillWidth: true
          Layout.topMargin: 8
          code: "Ui.Avatar { size: 32; fallbackName: \"Ada\" }"
        }
      }

      ColumnLayout {
        id: textFieldSection

        Layout.fillWidth: true
        spacing: 8

        Text {
          text: "TextField"
          color: Ui.Theme.foreground
          font.family: "Inter"
          font.pixelSize: 22
          font.weight: Font.DemiBold
        }

        Text {
          text: "One line of input, with a focus ring and an embedded search style."
          color: Ui.Theme.mutedForeground
          font.family: "Inter"
          font.pixelSize: 14
          Layout.fillWidth: true
        }

        GridLayout {
          Layout.fillWidth: true
          Layout.topMargin: 8
          columns: 2
          columnSpacing: 12
          rowSpacing: 8

          Repeater {
            model: [{ label: "Default", variant: "outlined", icon: "", error: false, clear: false, text: "" }, { label: "Search", variant: "embedded", icon: "search", error: false, clear: false, text: "" }, { label: "Error", variant: "outlined", icon: "", error: true, clear: false, text: "" }, { label: "Clearable", variant: "outlined", icon: "", error: false, clear: true, text: "Hello" }]

            ColumnLayout {
              Layout.fillWidth: true
              spacing: 4

              Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 74
                radius: 8
                color: Ui.Theme.elevated
                border.width: 1
                border.color: Ui.Theme.border

                Ui.TextField {
                  anchors.verticalCenter: parent.verticalCenter
                  anchors.left: parent.left
                  anchors.right: parent.right
                  anchors.leftMargin: 16
                  anchors.rightMargin: 16
                  variant: modelData.variant
                  iconName: modelData.icon
                  error: modelData.error
                  clearable: modelData.clear
                  text: modelData.text
                  placeholderText: modelData.label
                }
              }

              Text {
                text: modelData.label
                color: Ui.Theme.mutedForeground
                font.family: "Inter"
                font.pixelSize: 12
              }
            }
          }
        }

        Gallery.CodeSnippet {
          Layout.fillWidth: true
          Layout.topMargin: 8
          code: "Ui.TextField { placeholderText: \"Search\"; variant: \"embedded\"; iconName: \"search\" }"
        }
      }

      ColumnLayout {
        id: buttonSection

        Layout.fillWidth: true
        spacing: 8

        Text {
          text: "Button"
          color: Ui.Theme.foreground
          font.family: "Inter"
          font.pixelSize: 22
          font.weight: Font.DemiBold
        }

        Text {
          text: "One action per pill, in four variants."
          color: Ui.Theme.mutedForeground
          font.family: "Inter"
          font.pixelSize: 14
          Layout.fillWidth: true
        }

        GridLayout {
          Layout.fillWidth: true
          Layout.topMargin: 8
          columns: 3
          columnSpacing: 12
          rowSpacing: 8

          Repeater {
            model: [{ label: "Default", variant: "default", enabled: true, focus: false }, { label: "Selected", variant: "selected", enabled: true, focus: false }, { label: "Primary", variant: "primary", enabled: true, focus: false }, { label: "Ghost", variant: "ghost", enabled: true, focus: false }, { label: "Disabled", variant: "default", enabled: false, focus: false }, { label: "Focus", variant: "default", enabled: true, focus: true }]

            ColumnLayout {
              Layout.fillWidth: true
              spacing: 4

              Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 74
                radius: 8
                color: Ui.Theme.elevated
                border.width: 1
                border.color: Ui.Theme.border

                Ui.Button {
                  anchors.centerIn: parent
                  variant: modelData.variant
                  label: modelData.label
                  enabled: modelData.enabled
                  opacity: enabled ? 1 : 0.45

                  Rectangle {
                    anchors.centerIn: parent
                    width: parent.width + 4
                    height: parent.height + 4
                    visible: modelData.focus
                    radius: height / 2
                    color: "transparent"
                    border.width: 2
                    border.color: Ui.Theme.primary
                  }
                }
              }

              Text {
                text: modelData.label
                color: Ui.Theme.mutedForeground
                font.family: "Inter"
                font.pixelSize: 12
              }
            }
          }
        }

        Gallery.CodeSnippet {
          Layout.fillWidth: true
          Layout.topMargin: 8
          code: "Ui.Button { variant: \"primary\"; label: \"Done\"; onClicked: save() }"
        }
      }

      ColumnLayout {
        id: iconButtonSection

        Layout.fillWidth: true
        spacing: 8

        Text {
          text: "IconButton"
          color: Ui.Theme.foreground
          font.family: "Inter"
          font.pixelSize: 22
          font.weight: Font.DemiBold
        }

        Text {
          text: "A circular action with a required accessible name."
          color: Ui.Theme.mutedForeground
          font.family: "Inter"
          font.pixelSize: 14
          Layout.fillWidth: true
        }

        GridLayout {
          Layout.fillWidth: true
          Layout.topMargin: 8
          columns: 3
          columnSpacing: 12
          rowSpacing: 8

          Repeater {
            model: [{ label: "28", size: "sm", focus: false }, { label: "32", size: "md", focus: false }, { label: "Focus", size: "sm", focus: true }]

            ColumnLayout {
              Layout.fillWidth: true
              spacing: 4

              Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 74
                radius: 8
                color: Ui.Theme.elevated
                border.width: 1
                border.color: Ui.Theme.border

                Ui.IconButton {
                  anchors.centerIn: parent
                  size: modelData.size
                  iconName: "x"
                  accessibleName: modelData.label

                  Rectangle {
                    anchors.centerIn: parent
                    width: parent.width + 4
                    height: parent.height + 4
                    visible: modelData.focus
                    radius: height / 2
                    color: "transparent"
                    border.width: 2
                    border.color: Ui.Theme.primary
                  }
                }
              }

              Text {
                text: modelData.label
                color: Ui.Theme.mutedForeground
                font.family: "Inter"
                font.pixelSize: 12
              }
            }
          }
        }

        Gallery.CodeSnippet {
          Layout.fillWidth: true
          Layout.topMargin: 8
          code: "Ui.IconButton { iconName: \"x\"; accessibleName: \"Clear\" }"
        }
      }

      ColumnLayout {
        id: chipSection

        Layout.fillWidth: true
        spacing: 8

        Text {
          text: "Chip"
          color: Ui.Theme.foreground
          font.family: "Inter"
          font.pixelSize: 22
          font.weight: Font.DemiBold
        }

        Text {
          text: "A checkable pill that toggles itself."
          color: Ui.Theme.mutedForeground
          font.family: "Inter"
          font.pixelSize: 14
          Layout.fillWidth: true
        }

        GridLayout {
          Layout.fillWidth: true
          Layout.topMargin: 8
          columns: 3
          columnSpacing: 12
          rowSpacing: 8

          Repeater {
            model: [{ label: "On", checked: true, enabled: true }, { label: "Off", checked: false, enabled: true }, { label: "Disabled", checked: false, enabled: false }]

            ColumnLayout {
              Layout.fillWidth: true
              spacing: 4

              Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 74
                radius: 8
                color: Ui.Theme.elevated
                border.width: 1
                border.color: Ui.Theme.border

                Ui.Chip {
                  anchors.centerIn: parent
                  label: modelData.label
                  checked: modelData.checked
                  enabled: modelData.enabled
                  opacity: enabled ? 1 : 0.45
                }
              }

              Text {
                text: modelData.label
                color: Ui.Theme.mutedForeground
                font.family: "Inter"
                font.pixelSize: 12
              }
            }
          }
        }

        Gallery.CodeSnippet {
          Layout.fillWidth: true
          Layout.topMargin: 8
          code: "Ui.Chip { label: \"Filter\"; checked: true }"
        }
      }

      ColumnLayout {
        id: selectSection

        Layout.fillWidth: true
        spacing: 8

        Text {
          text: "Select"
          color: Ui.Theme.foreground
          font.family: "Inter"
          font.pixelSize: 22
          font.weight: Font.DemiBold
        }

        Text {
          text: "One value from an inline list that pushes content down."
          color: Ui.Theme.mutedForeground
          font.family: "Inter"
          font.pixelSize: 14
          Layout.fillWidth: true
        }

        Rectangle {
          Layout.fillWidth: true
          Layout.preferredHeight: 74
          Layout.topMargin: 8
          radius: 8
          color: Ui.Theme.elevated
          border.width: 1
          border.color: Ui.Theme.border

          Ui.Select {
            anchors.verticalCenter: parent.verticalCenter
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: 16
            anchors.rightMargin: 16
            model: ["Noir", "Paper"]
            currentIndex: 0
            accessibleName: "Theme"
          }
        }

        Rectangle {
          Layout.fillWidth: true
          Layout.preferredHeight: 210
          radius: 8
          color: Ui.Theme.elevated
          border.width: 1
          border.color: Ui.Theme.border

          Ui.Select {
            anchors.top: parent.top
            anchors.topMargin: 16
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: 16
            anchors.rightMargin: 16
            open: true
            model: [{ name: "Noir" }, { name: "Paper", badge: "user" }]
            currentIndex: 0
            accessibleName: "Theme"
          }
        }

        Gallery.CodeSnippet {
          Layout.fillWidth: true
          Layout.topMargin: 8
          code: "Ui.Select { model: [\"a\", \"b\"]; onActivated: index => pick(index) }"
        }
      }

      ColumnLayout {
        id: segmentedSection

        Layout.fillWidth: true
        spacing: 8

        Text {
          text: "SegmentedControl"
          color: Ui.Theme.foreground
          font.family: "Inter"
          font.pixelSize: 22
          font.weight: Font.DemiBold
        }

        Text {
          text: "Exactly one value stays active; arrows move the focus."
          color: Ui.Theme.mutedForeground
          font.family: "Inter"
          font.pixelSize: 14
          Layout.fillWidth: true
        }

        Rectangle {
          Layout.fillWidth: true
          Layout.preferredHeight: 74
          Layout.topMargin: 8
          radius: 8
          color: Ui.Theme.elevated
          border.width: 1
          border.color: Ui.Theme.border

          Ui.SegmentedControl {
            anchors.centerIn: parent
            model: [{ value: "a", label: "Day" }, { value: "b", label: "Week" }, { value: "c", label: "Month" }]
            currentValue: "b"
            accessibleName: "Range"
          }
        }

        Gallery.CodeSnippet {
          Layout.fillWidth: true
          Layout.topMargin: 8
          code: "Ui.SegmentedControl { model: [{ value: \"a\", label: \"Day\" }]; onPicked: value => set(value) }"
        }
      }

      ColumnLayout {
        id: rowSection

        Layout.fillWidth: true
        spacing: 8

        Text {
          text: "Row"
          color: Ui.Theme.foreground
          font.family: "Inter"
          font.pixelSize: 22
          font.weight: Font.DemiBold
        }

        Text {
          text: "A 48 px elevated line with a control on the right."
          color: Ui.Theme.mutedForeground
          font.family: "Inter"
          font.pixelSize: 14
          Layout.fillWidth: true
        }

        Ui.Row {
          Layout.fillWidth: true
          Layout.topMargin: 8
          iconName: "moon"
          label: "Reduce motion"
          description: "Calms transitions across the shell"
          Ui.Toggle {
          }
        }

        Gallery.CodeSnippet {
          Layout.fillWidth: true
          Layout.topMargin: 8
          code: "Ui.Row { label: \"Wi-Fi\"; description: \"Connected\"; Ui.Toggle {} }"
        }
      }

      ColumnLayout {
        id: cardSection

        Layout.fillWidth: true
        spacing: 8

        Text {
          text: "Card"
          color: Ui.Theme.foreground
          font.family: "Inter"
          font.pixelSize: 22
          font.weight: Font.DemiBold
        }

        Text {
          text: "A raised surface grouping rows under a title."
          color: Ui.Theme.mutedForeground
          font.family: "Inter"
          font.pixelSize: 14
          Layout.fillWidth: true
        }

        Ui.Card {
          Layout.fillWidth: true
          Layout.topMargin: 8
          title: "Appearance"

          Ui.Row {
            label: "Theme"
            description: "Noir or Paper"
          }

          Ui.Row {
            label: "Accent"
            description: "Amber by default"
          }
        }

        Gallery.CodeSnippet {
          Layout.fillWidth: true
          Layout.topMargin: 8
          code: "Ui.Card { title: \"Appearance\"; Ui.Row { label: \"Theme\" } }"
        }
      }

      ColumnLayout {
        id: toggleSection

        Layout.fillWidth: true
        spacing: 8

        Text {
          text: "Toggle"
          color: Ui.Theme.foreground
          font.family: "Inter"
          font.pixelSize: 22
          font.weight: Font.DemiBold
        }

        Text {
          text: "Switch a setting between on and off."
          color: Ui.Theme.mutedForeground
          font.family: "Inter"
          font.pixelSize: 14
          Layout.fillWidth: true
        }

        GridLayout {
          Layout.fillWidth: true
          Layout.topMargin: 8
          columns: 4
          columnSpacing: 12
          rowSpacing: 8

          Repeater {
            model: [{ label: "Off", checked: false, enabled: true, focus: false }, { label: "On", checked: true, enabled: true, focus: false }, { label: "Disabled", checked: false, enabled: false, focus: false }, { label: "Focus", checked: true, enabled: true, focus: true }]

            ColumnLayout {
              Layout.fillWidth: true
              spacing: 4

              Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 74
                radius: 8
                color: Ui.Theme.elevated
                border.width: 1
                border.color: Ui.Theme.border

                Ui.Toggle {
                  anchors.centerIn: parent
                  checked: modelData.checked
                  enabled: modelData.enabled
                  Rectangle {
                    anchors.centerIn: parent
                    width: parent.width + 8
                    height: 28
                    visible: modelData.focus
                    radius: 14
                    color: "transparent"
                    border.width: 2
                    border.color: Ui.Theme.primary
                  }
                }
              }

              Text {
                text: modelData.label
                color: Ui.Theme.mutedForeground
                font.family: "Inter"
                font.pixelSize: 12
              }
            }
          }
        }

        Gallery.CodeSnippet {
          Layout.fillWidth: true
          Layout.topMargin: 8
          code: "Ui.Toggle { checked: true; text: \"Reduce motion\" }"
        }
      }

      ColumnLayout {
        id: sliderSection

        Layout.fillWidth: true
        spacing: 8

        Text {
          text: "Slider"
          color: Ui.Theme.foreground
          font.family: "Inter"
          font.pixelSize: 22
          font.weight: Font.DemiBold
        }

        Text {
          text: "Adjust a value within a fixed range."
          color: Ui.Theme.mutedForeground
          font.family: "Inter"
          font.pixelSize: 14
          Layout.fillWidth: true
        }

        GridLayout {
          Layout.fillWidth: true
          Layout.topMargin: 8
          columns: 4
          columnSpacing: 12
          rowSpacing: 8

          Repeater {
            model: [{ label: "0%", value: 0, focus: false }, { label: "50%", value: 0.5, focus: false }, { label: "100%", value: 1, focus: false }, { label: "Focus", value: 0.5, focus: true }]

            ColumnLayout {
              Layout.fillWidth: true
              spacing: 4

              Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 74
                radius: 8
                color: Ui.Theme.elevated
                border.width: 1
                border.color: Ui.Theme.border

                Ui.Slider {
                  anchors.verticalCenter: parent.verticalCenter
                  anchors.left: parent.left
                  anchors.right: parent.right
                  anchors.leftMargin: 16
                  anchors.rightMargin: 16
                  accessibleName: "Volume"
                  value: modelData.value
                  Rectangle {
                    x: (parent.width - 20) * parent.value
                    anchors.verticalCenter: parent.verticalCenter
                    width: 20
                    height: 20
                    visible: modelData.focus
                    radius: 10
                    color: "transparent"
                    border.width: 2
                    border.color: Ui.Theme.primary
                  }
                }
              }

              Text {
                text: modelData.label
                color: Ui.Theme.mutedForeground
                font.family: "Inter"
                font.pixelSize: 12
              }
            }
          }
        }

        Gallery.CodeSnippet {
          Layout.fillWidth: true
          Layout.topMargin: 8
          code: "Ui.Slider { value: 0.5; accessibleName: \"Volume\" }"
        }
      }

      ColumnLayout {
        id: pillSection

        Layout.fillWidth: true
        spacing: 8

        Text {
          text: "PanelPill"
          color: Ui.Theme.foreground
          font.family: "Inter"
          font.pixelSize: 22
          font.weight: Font.DemiBold
        }

        Text {
          text: "Use a compact action inside a panel."
          color: Ui.Theme.mutedForeground
          font.family: "Inter"
          font.pixelSize: 14
          Layout.fillWidth: true
        }

        GridLayout {
          Layout.fillWidth: true
          Layout.topMargin: 8
          columns: 3
          columnSpacing: 12
          rowSpacing: 8

          Repeater {
            model: [{ label: "Default", accent: false, enabled: true, focus: false }, { label: "Hover", accent: false, enabled: true, focus: false }, { label: "Accent", accent: true, enabled: true, focus: false }, { label: "Disabled", accent: false, enabled: false, focus: false }, { label: "Focus", accent: false, enabled: true, focus: true }]

            ColumnLayout {
              Layout.fillWidth: true
              spacing: 4

              Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 74
                radius: 8
                color: Ui.Theme.elevated
                border.width: 1
                border.color: Ui.Theme.border

                Ui.PanelPill {
                  id: pill

                  anchors.centerIn: parent
                  iconName: "power"
                  label: "Shut down"
                  accentBorder: modelData.accent
                  enabled: modelData.enabled
                  opacity: enabled ? 1 : 0.45

                  Binding {
                    target: pill.background
                    property: "color"
                    value: Qt.tint(Ui.Theme.elevated, Qt.alpha(Ui.Theme.foreground, 0.1))
                    when: modelData.label === "Hover"
                  }

                  Rectangle {
                    anchors.centerIn: parent
                    width: parent.width + 4
                    height: parent.height + 4
                    visible: modelData.focus
                    radius: height / 2
                    color: "transparent"
                    border.width: 2
                    border.color: Ui.Theme.primary
                  }
                }
              }

              Text {
                text: modelData.label
                color: Ui.Theme.mutedForeground
                font.family: "Inter"
                font.pixelSize: 12
              }
            }
          }
        }

        Gallery.CodeSnippet {
          Layout.fillWidth: true
          Layout.topMargin: 8
          code: "Ui.PanelPill { iconName: \"power\"; label: \"Shut down\" }"
        }
      }
    }
  }
}
