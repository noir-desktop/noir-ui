import QtQuick
import QtQuick.Layouts
import "ui" as Ui

// Styleguide header: identity, variant selector and repository link.

RowLayout {
  id: header

  spacing: 12

  Rectangle {
    Layout.alignment: Qt.AlignVCenter
    Layout.preferredWidth: 32
    Layout.preferredHeight: 32
    radius: 8
    color: Ui.Theme.primary

    Ui.Icon {
      anchors.centerIn: parent
      width: 18
      height: 18
      name: "orbit"
      tint: Ui.Theme.background
    }
  }

  Text {
    Layout.alignment: Qt.AlignVCenter
    text: "Noir UI"
    color: Ui.Theme.foreground
    font.family: "Inter"
    font.pixelSize: 15
    font.weight: Font.DemiBold
  }

  Rectangle {
    Layout.preferredWidth: 1
    Layout.preferredHeight: 18
    color: Ui.Theme.border
  }

  Text {
    Layout.alignment: Qt.AlignVCenter
    text: "Design system"
    color: Ui.Theme.mutedForeground
    font.family: "Inter"
    font.pixelSize: 13
  }

  Item {
    Layout.fillWidth: true
  }

  GalleryButton {
    readonly property bool dark: Ui.Theme.variant === "dark"

    Layout.alignment: Qt.AlignVCenter
    text: dark ? "Noir" : "Paper"
    iconName: dark ? "moon" : "sun"
    Accessible.name: dark ? "Noir theme. Switch to Paper" : "Paper theme. Switch to Noir"
    onClicked: Ui.Theme.variant = dark ? "light" : "dark"
  }

  GalleryButton {
    Layout.alignment: Qt.AlignVCenter
    text: "GitHub"
    flat: true
    onClicked: Qt.openUrlExternally("https://github.com/noir-desktop/noir-ui")
  }
}
