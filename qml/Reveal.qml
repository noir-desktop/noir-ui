import QtQuick
import "lib/motion.js" as MotionLogic

// Fades and translates its children without relayouting the parent.
Item {
  id: root

  property bool shown: false
  property string surface: "panel"
  property string axis: "y"
  property real distance: Motion.riseDistance
  property int delayIndex: 0
  property bool useAnimators: true

  default property alias content: holderItem.data
  property alias holder: holderItem

  readonly property bool settled: _settled
  readonly property real progress: holderItem.opacity
  readonly property var lastPlan: _lastPlan

  property bool _ready: false
  property bool _settled: true
  property bool _stopping: false
  property var _lastPlan: ({ target: 0, durationMs: 0, delayMs: 0, instant: true })

  signal finished()

  implicitWidth: holderItem.childrenRect.width
  implicitHeight: holderItem.childrenRect.height

  Item {
    id: holderItem
    objectName: "revealHolder"
    width: root.width
    height: root.height

    property int animDuration: 0
    property int animDelay: 0
    property real targetOpacity: 0
    property real targetOffset: 0
    property var targetCurve: Motion.curveOut
  }

  function _stopAll() {
    _stopping = true
    animatorSeq.stop()
    guiSeq.stop()
    _stopping = false
  }

  function _applyOffset(val) {
    if (root.axis === "x") {
      holderItem.x = val
      holderItem.y = 0
    } else {
      holderItem.y = val
      holderItem.x = 0
    }
  }

  function _completeRun() {
    if (_stopping) {
      return
    }
    if (!root.shown) {
      holderItem.visible = false
    }
    _settled = true
    root.finished()
  }

  function _runTransition() {
    _stopAll()
    var plan = MotionLogic.revealPlan(
      root.shown,
      Motion.speed(root.surface),
      Motion.enterMs,
      Motion.exitMs,
      root.delayIndex,
      Motion.cascadeStepMs
    )
    _lastPlan = plan

    var rem = Math.abs(plan.target - holderItem.opacity)
    var destOffset = root.shown ? 0 : root.distance

    if (rem === 0) {
      holderItem.visible = root.shown
      _applyOffset(destOffset)
      _settled = true
      root.finished()
      return
    }

    if (plan.instant) {
      holderItem.opacity = plan.target
      _applyOffset(destOffset)
      holderItem.visible = root.shown
      _settled = true
      root.finished()
      return
    }

    holderItem.visible = true
    holderItem.animDuration = MotionLogic.remainingMs(plan.durationMs, holderItem.opacity, plan.target)
    holderItem.animDelay = rem < 1 ? 0 : plan.delayMs
    holderItem.targetOpacity = plan.target
    holderItem.targetOffset = destOffset
    holderItem.targetCurve = root.shown ? Motion.curveOut : Motion.curveIn
    _settled = false

    if (root.useAnimators) {
      animatorSeq.restart()
    } else {
      guiSeq.restart()
    }
  }

  SequentialAnimation {
    id: animatorSeq
    onFinished: root._completeRun()

    PauseAnimation {
      duration: holderItem.animDelay
    }

    ParallelAnimation {
      OpacityAnimator {
        target: holderItem
        to: holderItem.targetOpacity
        duration: holderItem.animDuration
        easing.type: Easing.BezierSpline
        easing.bezierCurve: holderItem.targetCurve
      }
      XAnimator {
        target: root.axis === "x" ? holderItem : null
        to: holderItem.targetOffset
        duration: holderItem.animDuration
        easing.type: Easing.BezierSpline
        easing.bezierCurve: holderItem.targetCurve
      }
      YAnimator {
        target: root.axis !== "x" ? holderItem : null
        to: holderItem.targetOffset
        duration: holderItem.animDuration
        easing.type: Easing.BezierSpline
        easing.bezierCurve: holderItem.targetCurve
      }
    }
  }

  SequentialAnimation {
    id: guiSeq
    onFinished: root._completeRun()

    PauseAnimation {
      duration: holderItem.animDelay
    }

    ParallelAnimation {
      NumberAnimation {
        target: holderItem
        property: "opacity"
        to: holderItem.targetOpacity
        duration: holderItem.animDuration
        easing.type: Easing.BezierSpline
        easing.bezierCurve: holderItem.targetCurve
      }
      NumberAnimation {
        target: root.axis === "x" ? holderItem : null
        property: "x"
        to: holderItem.targetOffset
        duration: holderItem.animDuration
        easing.type: Easing.BezierSpline
        easing.bezierCurve: holderItem.targetCurve
      }
      NumberAnimation {
        target: root.axis !== "x" ? holderItem : null
        property: "y"
        to: holderItem.targetOffset
        duration: holderItem.animDuration
        easing.type: Easing.BezierSpline
        easing.bezierCurve: holderItem.targetCurve
      }
    }
  }

  onShownChanged: {
    if (_ready) {
      _runTransition()
    }
  }

  Component.onCompleted: {
    if (root.shown) {
      holderItem.opacity = 1
      _applyOffset(0)
      holderItem.visible = true
    } else {
      holderItem.opacity = 0
      _applyOffset(root.distance)
      holderItem.visible = false
    }
    _settled = true
    _ready = true
  }
}
