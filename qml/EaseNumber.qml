import QtQuick
import "lib/motion.js" as MotionLogic

// Numeric animation preset bound to Motion tokens and per-surface speed.
NumberAnimation {
  id: root

  property string kind: "enter"
  property string surface: "panel"
  property bool playful: false
  readonly property int easingType: easing.type
  readonly property var spec: MotionLogic.presetSpec(kind, playful)

  duration: Motion.duration(Motion[spec.msKey], surface)
  easing.bezierCurve: MotionLogic.bezierFor(spec.curve, Motion)
  easing.overshoot: spec.curve === "outBack" ? Motion.overshoot : 1.70158
  easing.type: MotionLogic.easingType(spec.curve, Easing)
}
