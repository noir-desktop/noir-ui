pragma Singleton

import QtQuick
import "lib/motion.js" as MotionLogic

// Shared motion numbers and rules. `configure(settings)` takes
// `{ reduce, speed, surfaces }`; the default is no reduction at speed 1.

QtObject {
  id: root

  readonly property real riseDistance: Tokens.riseDistance
  readonly property int blendMs: Tokens.blendMs
  readonly property int popoverEnterMs: Tokens.popoverEnterMs
  readonly property int tabSlideMs: Tokens.tabSlideMs
  readonly property int fadeMs: Tokens.fadeMs
  readonly property int cascadeStepMs: Tokens.cascadeStepMs
  readonly property int pulseMs: 900
  readonly property var curveOut: MotionLogic.bezierCurve(Tokens.curveOut)
  readonly property var curveIn: MotionLogic.bezierCurve(Tokens.curveIn)
  readonly property var curveInOut: MotionLogic.bezierCurve(Tokens.curveInOut)
  readonly property real overshoot: Tokens.overshoot
  readonly property real springStiffness: Tokens.springStiffness
  readonly property real springDamping: Tokens.springDamping
  readonly property real springMass: Tokens.springMass
  readonly property int enterMs: Tokens.enterMs
  readonly property int exitMs: Tokens.exitMs
  readonly property int hoverMs: Tokens.hoverMs

  property var settings: ({})

  function configure(settings) {
    root.settings = settings ?? ({});
  }

  function speed(surface) {
    return MotionLogic.effectiveSpeed(root.settings, surface);
  }

  function duration(baseMs, surface) {
    return MotionLogic.durationMs(baseMs, speed(surface));
  }

  function stagger(index, stepMs, surface) {
    return MotionLogic.staggerDelayMs(index, stepMs, speed(surface));
  }
}
