import QtQuick
import QtQuick.Controls as Controls
import "lib/tooltip.js" as TooltipLogic

// Dark label for controls that have no text of their own. Declare it inside
// the control: it fills that control, waits `delay` ms after the pointer
// arrives, then grows out of the control's edge with a small overshoot and
// fades out fast. Press, leave, `active: false` or empty text hide it.
Item {
  id: root

  property string text: ""
  // bottom, top, left or right: the side of the control the label sits on.
  property string placement: "bottom"
  property int delay: 400
  property int gap: 8
  // false keeps it hidden (for example while the control is dragged).
  property bool active: true

  readonly property bool shown: popup.visible
  readonly property bool hovered: hover.hovered
  readonly property color surfaceColor: Theme.background
  readonly property color textColor: Theme.foreground

  Accessible.role: Accessible.ToolTip
  Accessible.name: root.text

  // Above its siblings: a hover-enabled control declared after the label
  // would otherwise take the hover from it. The label never takes clicks.
  z: 1000
  anchors.fill: parent

  function show(): void {
    if (root.text.trim() !== "") {
      popup.open();
    }
  }

  function hide(): void {
    showTimer.stop();
    popup.close();
  }

  readonly property bool wanted: TooltipLogic.canShow(hover.hovered, root.active, root.text)

  onWantedChanged: {
    if (root.wanted) {
      showTimer.restart();
    } else {
      root.hide();
    }
  }

  HoverHandler {
    id: hover
  }

  // A press means the user is acting on the control, not reading its name.
  // Read the control's own `pressed` (buttons have it): a pointer handler
  // here would take part in the press and could swallow the click.
  readonly property bool pressing: root.parent && root.parent.pressed === true
  onPressingChanged: {
    if (root.pressing) {
      root.hide();
    }
  }

  Timer {
    id: showTimer

    interval: Math.max(0, root.delay)
    onTriggered: {
      if (root.wanted) {
        root.show();
      }
    }
  }

  Controls.Popup {
    id: popup

    readonly property var place: TooltipLogic.position(root.placement,
      { width: root.width, height: root.height },
      { width: popup.implicitWidth, height: popup.implicitHeight }, root.gap)

    parent: root
    x: Math.round(popup.place.x)
    y: Math.round(popup.place.y)
    leftPadding: 10
    rightPadding: 10
    topPadding: 5
    bottomPadding: 5
    modal: false
    dim: false
    focus: false
    closePolicy: Controls.Popup.NoAutoClose
    transformOrigin: {
      const side = TooltipLogic.origin(root.placement);
      if (side === "bottom") {
        return Controls.Popup.Bottom;
      }
      if (side === "left") {
        return Controls.Popup.Left;
      }
      if (side === "right") {
        return Controls.Popup.Right;
      }
      return Controls.Popup.Top;
    }

    background: Rectangle {
      radius: 8
      color: root.surfaceColor
      border.width: 1
      border.color: Theme.border
    }

    contentItem: Text {
      text: root.text
      color: root.textColor
      font.family: "Inter"
      font.pixelSize: 12
      font.weight: Font.Medium
      wrapMode: Text.NoWrap
    }

    enter: Transition {
      ParallelAnimation {
        NumberAnimation {
          property: "opacity"
          from: 0
          to: 1
          duration: Motion.duration(Motion.popoverEnterMs, "popover")
          easing.bezierCurve: Motion.curveOut
        }
        NumberAnimation {
          property: "scale"
          from: 0.86
          to: 1
          duration: Motion.duration(Motion.popoverEnterMs * 1.6, "popover")
          easing.type: Easing.OutBack
          easing.overshoot: Motion.overshoot
        }
      }
    }

    exit: Transition {
      ParallelAnimation {
        NumberAnimation {
          property: "opacity"
          to: 0
          duration: Motion.duration(Motion.exitMs, "popover")
          easing.bezierCurve: Motion.curveIn
        }
        NumberAnimation {
          property: "scale"
          to: 0.94
          duration: Motion.duration(Motion.exitMs, "popover")
          easing.bezierCurve: Motion.curveIn
        }
      }
    }
  }
}
