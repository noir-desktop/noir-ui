import QtQuick
import QtQuick.Layouts
import "ui" as Ui

// Screen heading: breadcrumb, title, description and section anchors.

ColumnLayout {
  id: screen

  property string crumb: ""
  property string title: ""
  property string description: ""
  property var sections: []
  property string activeSection: sections[0] ?? ""
  signal sectionClicked(string section)

  Layout.fillWidth: true
  spacing: 12

  RowLayout {
    spacing: 8

    Text {
      text: "Design system"
      color: Ui.Theme.mutedForeground
      font.family: "Inter"
      font.pixelSize: 13
    }

    Text {
      text: "›"
      color: Ui.Theme.faintForeground
      font.family: "Inter"
      font.pixelSize: 13
    }

    Text {
      text: screen.crumb
      color: Ui.Theme.foreground
      font.family: "Inter"
      font.pixelSize: 13
      font.weight: Font.Medium
    }
  }

  Text {
    Layout.fillWidth: true
    text: screen.title
    color: Ui.Theme.foreground
    font.family: "Inter"
    font.pixelSize: 52
    font.weight: Font.DemiBold
    wrapMode: Text.Wrap
  }

  Text {
    Layout.fillWidth: true
    text: screen.description
    color: Ui.Theme.mutedForeground
    font.family: "Inter"
    font.pixelSize: 16
    wrapMode: Text.Wrap
  }

  RowLayout {
    visible: screen.sections.length > 0
    spacing: 20

    Repeater {
      model: screen.sections.length

      Ui.Button {
        variant: (screen.activeSection === section) ? "selected" : "ghost"
        required property int index
        readonly property string section: screen.sections[index]

        label: section
        onClicked: {
          screen.activeSection = section;
          screen.sectionClicked(section);
        }
      }
    }
  }

  Rectangle {
    Layout.fillWidth: true
    Layout.preferredHeight: 1
    visible: screen.sections.length > 0
    color: Ui.Theme.border
  }
}
