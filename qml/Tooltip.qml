import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as Controls
import "lib/tooltip.js" as TooltipLogic

// The one tooltip. Dark card with a one-line `text` or label/value `rows`,
// for controls that have no label and for status items that report several
// values. It grows out of the host's edge with a small overshoot and fades
// out fast.
//
// Declarative use: declare it inside the control. It fills that control,
// waits `delay` ms after the pointer arrives; press, leave, `active: false`
// or empty content hide it.
//
// Shared use (`manual: true`): one tooltip serves many items. Call
// `requestShow(item, key)` when the pointer enters one, `scheduleHide(item)`
// when it leaves, `showNow(item, key)` for keyboard focus and `hideNow()`
// on click. While open it slides to the next
// item at once instead of closing and reopening.
Item {
  id: root

  property string text: ""
  // Label/value pairs, shown instead of `text` when present.
  property var rows: []
  // bottom, top, left or right: the side of the host the card sits on.
  property string placement: "bottom"
  property int delay: 400
  property int hideDelay: 220
  property int gap: 8
  // false keeps it hidden (for example while the control is dragged).
  property bool active: true
  // true: no hover handling of its own, driven by requestShow/scheduleHide.
  property bool manual: false
  // The item the card is anchored to in manual mode.
  property Item target: null
  // Caller's tag for the item being described (manual mode).
  property string currentKey: ""

  readonly property bool shown: popup.visible
  readonly property bool hovered: hover.hovered
  readonly property color surfaceColor: Theme.background
  readonly property color textColor: Theme.foreground
  readonly property var cleanRows: TooltipLogic.cleanRows(root.rows)
  readonly property bool hasRows: root.cleanRows.length > 0

  Accessible.role: Accessible.ToolTip
  Accessible.name: root.hasRows ? root.cleanRows.map(r => r.label + " " + r.value).join(", ") : root.text

  // Above its siblings: a hover-enabled control declared after the label
  // would otherwise take the hover from it. The label never takes clicks.
  z: 1000
  anchors.fill: parent

  property Item pendingTarget: null
  property string pendingKey: ""
  // Host rectangle in this item's coordinates; refreshed on show and retarget.
  property var manualRect: ({ x: 0, y: 0, width: 0, height: 0 })

  readonly property var hostRect: root.manual
    ? root.manualRect
    : { x: 0, y: 0, width: root.width, height: root.height }

  function refreshRect(): void {
    const t = root.target;
    if (!t) {
      return;
    }
    const p = root.mapFromItem(t, 0, 0);
    root.manualRect = { x: p.x, y: p.y, width: t.width, height: t.height };
  }

  function show(): void {
    if (root.hasRows || root.text.trim() !== "") {
      popup.open();
    }
  }

  function hide(): void {
    showTimer.stop();
    popup.close();
  }

  function requestShow(item: Item, key: string): void {
    if (!root.active || !item) {
      return;
    }
    hideTimer.stop();
    if (popup.visible) {
      root.target = item;
      root.currentKey = key;
      root.pendingTarget = null;
      root.refreshRect();
      popup.open();
      return;
    }
    root.pendingTarget = item;
    root.pendingKey = key;
    showTimer.restart();
  }

  // Shows at once, without the delay (keyboard focus).
  function showNow(item: Item, key: string): void {
    if (!root.active || !item) {
      return;
    }
    showTimer.stop();
    hideTimer.stop();
    root.pendingTarget = null;
    root.target = item;
    root.currentKey = key;
    root.refreshRect();
    root.show();
  }

  function scheduleHide(item: Item): void {
    if (root.pendingTarget === item) {
      showTimer.stop();
      root.pendingTarget = null;
    }
    if (popup.visible && root.target === item) {
      hideTimer.restart();
    }
  }

  function hideNow(): void {
    showTimer.stop();
    hideTimer.stop();
    root.pendingTarget = null;
    root.target = null;
    root.currentKey = "";
    popup.close();
  }

  onActiveChanged: {
    if (!root.active && root.manual) {
      root.hideNow();
    }
  }

  readonly property bool wanted: !root.manual
    && TooltipLogic.canShow(hover.hovered, root.active, root.text, root.cleanRows)

  onWantedChanged: {
    if (root.manual) {
      return;
    }
    if (root.wanted) {
      showTimer.restart();
    } else {
      root.hide();
    }
  }

  HoverHandler {
    id: hover

    enabled: !root.manual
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
      if (root.manual) {
        if (root.pendingTarget && root.active) {
          root.target = root.pendingTarget;
          root.currentKey = root.pendingKey;
          root.pendingTarget = null;
          root.refreshRect();
          root.show();
        }
      } else if (root.wanted) {
        root.show();
      }
    }
  }

  Timer {
    id: hideTimer

    interval: Math.max(0, root.hideDelay)
    onTriggered: root.hideNow()
  }

  Controls.Popup {
    id: popup

    readonly property var place: TooltipLogic.position(root.placement,
      root.hostRect,
      { width: popup.implicitWidth, height: popup.implicitHeight }, root.gap)

    parent: root
    x: Math.round(popup.place.x)
    y: Math.round(popup.place.y)

    Behavior on x {
      enabled: root.manual && popup.visible && Motion.speed("popover") !== 0
      NumberAnimation {
        duration: Motion.duration(Motion.popoverEnterMs, "popover")
        easing.bezierCurve: Motion.curveOut
      }
    }

    Behavior on y {
      enabled: root.manual && popup.visible && Motion.speed("popover") !== 0
      NumberAnimation {
        duration: Motion.duration(Motion.popoverEnterMs, "popover")
        easing.bezierCurve: Motion.curveOut
      }
    }
    leftPadding: 10
    rightPadding: 10
    topPadding: 6
    bottomPadding: 6
    // Keeps the card inside the window when the host sits at an edge.
    margins: 4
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
      radius: 10
      color: root.surfaceColor
      border.width: 1
      border.color: Theme.border
    }

    contentItem: ColumnLayout {
      spacing: 4

      Text {
        visible: !root.hasRows
        text: root.text
        color: root.textColor
        font.family: "Inter"
        font.pixelSize: 12
        font.weight: Font.Medium
        textFormat: Text.PlainText
        wrapMode: Text.NoWrap
      }

      Repeater {
        model: root.cleanRows

        RowLayout {
          required property var modelData

          Layout.fillWidth: true
          spacing: 18

          Text {
            text: modelData.label
            color: Theme.primary
            font.family: "Inter"
            font.pixelSize: 12
            font.weight: Font.Medium
            textFormat: Text.PlainText
          }

          Item {
            Layout.fillWidth: true
          }

          Text {
            text: modelData.value
            color: root.textColor
            font.family: "JetBrains Mono"
            font.pixelSize: 12
            textFormat: Text.PlainText
          }
        }
      }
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
