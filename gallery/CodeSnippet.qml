import QtQuick
import "ui" as Ui

// Monospace code block for QML snippets.

Rectangle {
  id: snippet

  property string code: ""

  color: Ui.Theme.elevated
  radius: 8
  border.width: 1
  border.color: Ui.Theme.border

  implicitHeight: snippetText.implicitHeight + 24

  Text {
    id: snippetText

    anchors.fill: parent
    anchors.margins: 12
    text: snippet.code
    color: Ui.Theme.mutedForeground
    font.family: "JetBrains Mono"
    font.pixelSize: 13
    wrapMode: Text.Wrap
  }
}
