import QtQuick
import QtQuick.Layouts

ColumnLayout {
  id: card

  property string iconName: ""
  property color iconTint: Theme.mutedForeground
  property string message: ""
  property string actionLabel: ""
  property bool actionEnabled: true
  property bool accentBorder: false
  property bool spinning: false
  signal actionTriggered

  Layout.fillWidth: true
  spacing: 10

  Rectangle {
    Layout.fillWidth: true
    implicitHeight: stateRow.implicitHeight + 24
    radius: 12
    color: Theme.elevated
    border.width: 1
    border.color: Theme.border
    Accessible.role: Accessible.StaticText
    Accessible.name: card.message

    RowLayout {
      id: stateRow

      anchors.left: parent.left
      anchors.right: parent.right
      anchors.top: parent.top
      anchors.margins: 12
      spacing: 10

      Icon {
        id: stateIcon

        visible: card.iconName !== ""
        Layout.alignment: Qt.AlignVCenter
        name: card.iconName
        tint: card.iconTint

        RotationAnimator {
          objectName: "stateSpinner"
          target: stateIcon
          running: card.visible && card.spinning && Motion.speed("panel") !== 0
          from: 0
          to: 360
          duration: Motion.duration(Motion.pulseMs, "panel")
          easing.type: Easing.Linear
          loops: Animation.Infinite
          onRunningChanged: {
            if (!running) {
              stateIcon.rotation = 0;
            }
          }
        }
      }

      Text {
        Layout.fillWidth: true
        Layout.alignment: Qt.AlignVCenter
        color: Theme.foreground
        font.family: "Inter"
        font.pixelSize: 13
        wrapMode: Text.WordWrap
        text: card.message
        textFormat: Text.PlainText
        Accessible.ignored: true
      }
    }
  }

  PanelPill {
    objectName: "actionPill"
    visible: card.actionLabel !== ""
    enabled: card.actionEnabled
    opacity: card.actionEnabled ? 1 : 0.5
    label: card.actionLabel
    accentBorder: card.accentBorder
    onClicked: card.actionTriggered()
  }
}
