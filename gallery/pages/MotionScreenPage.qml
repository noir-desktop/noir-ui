import QtQuick
import QtQuick.Controls as Controls
import QtQuick.Layouts
import "../ui" as Ui
import "../ui/lib/motion.js" as MotionLogic
import ".." as Gallery

// Motion: replayable transitions and the timing tokens.

Rectangle {
  id: root

  color: Ui.Theme.background

  property real selectedSpeed: 1
  property bool reduceMotion: false

  function applyConfig() {
    Ui.Motion.configure({ reduce: reduceMotion, speed: selectedSpeed, surfaces: {} });
  }

  Component.onCompleted: applyConfig()
  Component.onDestruction: Ui.Motion.configure({ reduce: false, speed: 1, surfaces: {} })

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
        crumb: "Motion"
        title: "Motion"
        description: "Preview Noir transitions and tune how quickly they play."
      }

      Rectangle {
        Layout.fillWidth: true
        radius: 12
        color: Ui.Theme.elevated
        border.width: 1
        border.color: Ui.Theme.border
        implicitHeight: 64

        RowLayout {
          anchors.fill: parent
          anchors.leftMargin: 16
          anchors.rightMargin: 16
          spacing: 8

          Text {
            text: "Playback speed"
            color: Ui.Theme.foreground
            font.family: "Inter"
            font.pixelSize: 13
            font.weight: Font.Medium
          }

          Controls.ButtonGroup {
            id: speedGroup
          }

          Repeater {
            model: [0, 0.5, 1, 2]

            Gallery.GalleryButton {
              text: String(modelData) + "×"
              checkable: true
              checked: root.selectedSpeed === modelData
              Controls.ButtonGroup.group: speedGroup
              onClicked: {
                root.selectedSpeed = modelData;
                root.applyConfig();
              }
            }
          }

          Item {
            Layout.fillWidth: true
          }

          Text {
            text: "Reduce motion"
            color: Ui.Theme.foreground
            font.family: "Inter"
            font.pixelSize: 13
            font.weight: Font.Medium
          }

          Ui.Toggle {
            text: "Reduce motion"
            checked: root.reduceMotion
            onToggled: {
              root.reduceMotion = checked;
              root.applyConfig();
            }
          }
        }
      }

      ColumnLayout {
        Layout.fillWidth: true
        spacing: 8

        Text {
          text: "Transitions"
          color: Ui.Theme.foreground
          font.family: "Inter"
          font.pixelSize: 22
          font.weight: Font.DemiBold
        }

        Text {
          text: "Replay the entrance and the stagger at the selected speed."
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
            color: Ui.Theme.elevated
            border.width: 1
            border.color: Ui.Theme.border
            implicitHeight: 220

            ColumnLayout {
              anchors.fill: parent
              anchors.margins: 16
              spacing: 12

              RowLayout {
                Layout.fillWidth: true

                Text {
                  Layout.fillWidth: true
                  text: "Rise and fade"
                  color: Ui.Theme.foreground
                  font.family: "Inter"
                  font.pixelSize: 15
                  font.weight: Font.Medium
                }

                Text {
                  objectName: "motionDuration"
                  text: Ui.Motion.duration(Ui.Motion.popoverEnterMs, "popover") + " ms"
                  color: Ui.Theme.mutedForeground
                  font.family: "JetBrains Mono"
                  font.pixelSize: 12
                }
              }

              Rectangle {
                objectName: "gallery-motion-rise-preview"
                id: riseBox

                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: 8
                color: Ui.Theme.surface
                border.width: 1
                border.color: Ui.Theme.border

                function replay() {
                  if (Ui.Motion.speed("popover") > 0) {
                    riseAnim.restart();
                  }
                }

                transform: Translate { id: lift }

                RowLayout {
                  anchors.centerIn: parent
                  spacing: 8

                  Ui.Icon {
                    Layout.preferredWidth: 16
                    Layout.preferredHeight: 16
                    name: "app-window"
                    tint: Ui.Theme.primary
                  }

                  Text {
                    text: "Panel preview"
                    color: Ui.Theme.foreground
                    font.family: "Inter"
                    font.pixelSize: 13
                  }
                }

                ParallelAnimation {
                  id: riseAnim

                  NumberAnimation {
                    target: riseBox
                    property: "opacity"
                    from: 0
                    to: 1
                    duration: Ui.Motion.duration(Ui.Motion.popoverEnterMs, "popover")
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Ui.Motion.curveOut
                  }

                  NumberAnimation {
                    target: lift
                    property: "y"
                    from: Ui.Motion.riseDistance
                    to: 0
                    duration: Ui.Motion.duration(Ui.Motion.popoverEnterMs, "popover")
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Ui.Motion.curveOut
                  }
                }
              }

              Gallery.GalleryButton {
                text: "Replay"
                iconName: "play"
                objectName: "gallery-motion-rise-replay"
                Accessible.name: "Replay rise and fade"
                onClicked: riseBox.replay()
              }
            }
          }

          Rectangle {
            Layout.fillWidth: true
            radius: 12
            color: Ui.Theme.elevated
            border.width: 1
            border.color: Ui.Theme.border
            implicitHeight: 220

            ColumnLayout {
              anchors.fill: parent
              anchors.margins: 16
              spacing: 12

              RowLayout {
                Layout.fillWidth: true

                Text {
                  Layout.fillWidth: true
                  text: "Stagger"
                  color: Ui.Theme.foreground
                  font.family: "Inter"
                  font.pixelSize: 15
                  font.weight: Font.Medium
                }

                Text {
                  objectName: "motionStagger"
                  text: Ui.Motion.stagger(3, Ui.Motion.cascadeStepMs, "popover") + " ms"
                  color: Ui.Theme.mutedForeground
                  font.family: "JetBrains Mono"
                  font.pixelSize: 12
                }
              }

              RowLayout {
                id: staggerRow

                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 6

                function replay() {
                  for (var i = 0; i < staggerRepeater.count; i++) {
                    staggerRepeater.itemAt(i).replay(i);
                  }
                }

                Item {
                  Layout.fillWidth: true
                }

                Repeater {
                  id: staggerRepeater

                  model: 6

                  Rectangle {
                    id: step

                    required property int index
                    objectName: index === 0 ? "gallery-motion-stagger-preview" : ""
                    Layout.preferredWidth: Math.min(40, Math.max(20, (staggerRow.width - 7 * staggerRow.spacing) / 6))
                    Layout.preferredHeight: 40
                    radius: 8
                    color: Ui.Theme.surface
                    border.width: 1
                    border.color: Ui.Theme.border
                    opacity: 1

                    Text {
                      anchors.centerIn: parent
                      text: String(index + 1)
                      color: Ui.Theme.mutedForeground
                      font.family: "Inter"
                      font.pixelSize: 13
                    }

                    function replay(idx) {
                      staggerDelay.stop();
                      fadeAnim.stop();
                      opacity = 1;
                      if (Ui.Motion.speed("popover") === 0) {
                        return;
                      }
                      opacity = 0.2;
                      staggerDelay.interval = Ui.Motion.stagger(idx, Ui.Motion.cascadeStepMs, "popover");
                      if (staggerDelay.interval > 0) {
                        staggerDelay.start();
                      } else {
                        fadeAnim.start();
                      }
                    }

                    Timer {
                      id: staggerDelay

                      repeat: false
                      onTriggered: fadeAnim.restart()
                    }

                    NumberAnimation {
                      id: fadeAnim

                      target: step
                      property: "opacity"
                      from: 0.2
                      to: 1
                      duration: Ui.Motion.duration(Ui.Motion.popoverEnterMs, "popover")
                      easing.type: Easing.BezierSpline
                      easing.bezierCurve: Ui.Motion.curveOut
                    }
                  }
                }

                Item {
                  Layout.fillWidth: true
                }
              }

              Gallery.GalleryButton {
                text: "Replay"
                iconName: "play"
                objectName: "gallery-motion-stagger-replay"
                Accessible.name: "Replay stagger"
                onClicked: staggerRow.replay()
              }
            }
          }
        }
      }

      ColumnLayout {
        Layout.fillWidth: true
        spacing: 8

        Text {
          text: "Curves"
          color: Ui.Theme.foreground
          font.family: "Inter"
          font.pixelSize: 22
          font.weight: Font.DemiBold
        }

        RowLayout {
          Layout.fillWidth: true
          spacing: 12

          Repeater {
            model: [
              { name: "curveOut", label: "Enter (expo-out)", points: Ui.Tokens.curveOut },
              { name: "curveIn", label: "Exit (ease-in)", points: Ui.Tokens.curveIn },
              { name: "curveInOut", label: "In-Out", points: Ui.Tokens.curveInOut }
            ]

            Rectangle {
              required property var modelData
              objectName: "motionCurve-" + modelData.name
              Layout.fillWidth: true
              radius: 12
              color: Ui.Theme.elevated
              border.width: 1
              border.color: Ui.Theme.border
              implicitHeight: 160

              ColumnLayout {
                anchors.fill: parent
                anchors.margins: 12
                spacing: 8

                Text {
                  text: modelData.label
                  color: Ui.Theme.foreground
                  font.family: "Inter"
                  font.pixelSize: 13
                  font.weight: Font.Medium
                }

                Item {
                  id: plotArea
                  Layout.fillWidth: true
                  Layout.fillHeight: true

                  Repeater {
                    model: MotionLogic.sampleCurve(modelData.points, 24)

                    Rectangle {
                      required property var modelData
                      objectName: "curveDot"
                      width: 4
                      height: 4
                      radius: 2
                      color: Ui.Theme.primary
                      x: modelData.x * (plotArea.width - width)
                      y: (1 - modelData.y) * (plotArea.height - height)
                    }
                  }
                }

                Text {
                  text: modelData.points.join(", ")
                  color: Ui.Theme.mutedForeground
                  font.family: "JetBrains Mono"
                  font.pixelSize: 11
                }
              }
            }
          }
        }
      }

      Gallery.MotionPresets {}

      ColumnLayout {
        Layout.fillWidth: true
        spacing: 8

        Text {
          text: "Timing tokens"
          color: Ui.Theme.foreground
          font.family: "Inter"
          font.pixelSize: 22
          font.weight: Font.DemiBold
        }

        Text {
          text: "The same timing values drive the previews and panel transitions."
          color: Ui.Theme.mutedForeground
          font.family: "Inter"
          font.pixelSize: 14
          Layout.fillWidth: true
        }

        Gallery.CodeSnippet {
          Layout.fillWidth: true
          code: Ui.Tokens.curve
        }

        GridLayout {
          Layout.fillWidth: true
          Layout.topMargin: 8
          columns: 5
          columnSpacing: 16

          Repeater {
            model: [{ label: "Blend", value: Ui.Tokens.blendMs }, { label: "Panel entrance", value: Ui.Tokens.popoverEnterMs }, { label: "Tab slide", value: Ui.Tokens.tabSlideMs }, { label: "Fade", value: Ui.Tokens.fadeMs }, { label: "Cascade step", value: Ui.Tokens.cascadeStepMs }]

            ColumnLayout {
              Layout.fillWidth: true
              spacing: 2

              Text {
                text: modelData.label
                color: Ui.Theme.mutedForeground
                font.family: "Inter"
                font.pixelSize: 12
              }

              Text {
                text: modelData.value + " ms"
                color: Ui.Theme.foreground
                font.family: "JetBrains Mono"
                font.pixelSize: 14
                font.weight: Font.Medium
              }
            }
          }
        }
      }
    }
  }
}
