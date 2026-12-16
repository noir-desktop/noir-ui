import QtQuick
import QtQuick.Controls as Controls
import QtQuick.Layouts
import "ui" as Ui

// Presets section for the Motion gallery screen.
ColumnLayout {
  id: root

  Layout.fillWidth: true
  spacing: 12

  Text {
    text: "Presets"
    color: Ui.Theme.foreground
    font.family: "Inter"
    font.pixelSize: 22
    font.weight: Font.DemiBold
  }

  RowLayout {
    Layout.fillWidth: true
    spacing: 16

    Text {
      objectName: "motionEnterMs"
      text: Ui.Motion.duration(Ui.Motion.enterMs, "panel") + " ms"
      color: Ui.Theme.foreground
      font.family: "JetBrains Mono"
      font.pixelSize: 12
    }

    Text {
      objectName: "motionExitMs"
      text: Ui.Motion.duration(Ui.Motion.exitMs, "panel") + " ms"
      color: Ui.Theme.foreground
      font.family: "JetBrains Mono"
      font.pixelSize: 12
    }

    Text {
      objectName: "motionHoverMs"
      text: Ui.Motion.duration(Ui.Motion.hoverMs, "panel") + " ms"
      color: Ui.Theme.foreground
      font.family: "JetBrains Mono"
      font.pixelSize: 12
    }
  }

  Rectangle {
    Layout.fillWidth: true
    radius: 12
    color: Ui.Theme.elevated
    border.width: 1
    border.color: Ui.Theme.border
    implicitHeight: revealCol.implicitHeight + 32

    ColumnLayout {
      id: revealCol
      anchors.fill: parent
      anchors.margins: 16
      spacing: 12

      property bool stageShown: true

      RowLayout {
        Layout.fillWidth: true
        spacing: 10

        GalleryButton {
          objectName: "replayButton"
          text: "Replay"
          iconName: "play"
          onClicked: {
            revealCol.stageShown = false;
            revealTimer.restart();
          }
        }

        Item { Layout.fillWidth: true }

        Text {
          text: "Animators"
          color: Ui.Theme.mutedForeground
          font.family: "Inter"
          font.pixelSize: 12
        }

        Ui.Toggle {
          id: animatorsToggle
          objectName: "animatorsSwitch"
          checked: true
        }
      }

      Timer {
        id: revealTimer
        interval: 20
        repeat: false
        onTriggered: revealCol.stageShown = true
      }

      RowLayout {
        Layout.fillWidth: true
        spacing: 8

        Repeater {
          model: 4

          Ui.Reveal {
            required property int index
            shown: revealCol.stageShown
            delayIndex: index
            useAnimators: animatorsToggle.checked
            Layout.fillWidth: true
            implicitHeight: 36

            Rectangle {
              width: parent.width
              height: 36
              radius: 8
              color: Ui.Theme.surface
              border.width: 1
              border.color: Ui.Theme.border

              Text {
                anchors.centerIn: parent
                text: "Item " + (index + 1)
                color: Ui.Theme.foreground
                font.family: "Inter"
                font.pixelSize: 12
              }
            }
          }
        }
      }
    }
  }

  RowLayout {
    Layout.fillWidth: true
    spacing: 16

    Rectangle {
      Layout.fillWidth: true
      radius: 12
      color: Ui.Theme.elevated
      border.width: 1
      border.color: Ui.Theme.border
      implicitHeight: 140

      ColumnLayout {
        id: numberDemoCol
        anchors.fill: parent
        anchors.margins: 16
        spacing: 12

        property string activeKind: "enter"
        property real boxX: 0

        RowLayout {
          spacing: 8

          GalleryButton {
            objectName: "kindEnter"
            text: "Enter"
            onClicked: {
              numberDemoCol.activeKind = "enter";
              numberDemoCol.boxX = numberDemoCol.boxX === 0 ? 120 : 0;
            }
          }

          GalleryButton {
            objectName: "kindExit"
            text: "Exit"
            onClicked: {
              numberDemoCol.activeKind = "exit";
              numberDemoCol.boxX = numberDemoCol.boxX === 0 ? 120 : 0;
            }
          }

          GalleryButton {
            objectName: "kindHover"
            text: "Hover"
            onClicked: {
              numberDemoCol.activeKind = "hover";
              numberDemoCol.boxX = numberDemoCol.boxX === 0 ? 120 : 0;
            }
          }
        }

        Item {
          Layout.fillWidth: true
          Layout.fillHeight: true

          Rectangle {
            objectName: "demoBox"
            width: 36
            height: 36
            radius: 8
            color: Ui.Theme.primary
            x: numberDemoCol.boxX

            Ui.EaseNumber {
              id: demoBoxEase
              kind: numberDemoCol.activeKind
              surface: "panel"
            }

            Behavior on x {
              animation: demoBoxEase
            }
          }
        }
      }
    }

    Rectangle {
      Layout.fillWidth: true
      radius: 12
      color: Ui.Theme.elevated
      border.width: 1
      border.color: Ui.Theme.border
      implicitHeight: 140

      Controls.AbstractButton {
        id: swatchBtn
        anchors.centerIn: parent
        width: 120
        height: 48
        property bool active: false
        onClicked: active = !active

        Rectangle {
          objectName: "swatch"
          anchors.fill: parent
          radius: 8
          color: swatchBtn.active ? Ui.Theme.primary : Ui.Theme.surface
          border.width: 1
          border.color: Ui.Theme.border

          Ui.EaseColor {
            id: swatchEase
            kind: "hover"
            surface: "panel"
          }

          Behavior on color {
            animation: swatchEase
          }

          Text {
            anchors.centerIn: parent
            text: "Blend color"
            color: swatchBtn.active ? Ui.Theme.background : Ui.Theme.foreground
            font.family: "Inter"
            font.pixelSize: 12
          }
        }
      }
    }
  }
}
