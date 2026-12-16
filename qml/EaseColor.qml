import QtQuick
import "lib/motion.js" as MotionLogic

// Color animation preset bound to Motion tokens and per-surface speed.
ColorAnimation {
  id: root

  property string kind: "enter"
  property string surface: "panel"
  readonly property int easingType: easing.type
  readonly property var spec: MotionLogic.presetSpec(kind, false)

  duration: Motion.duration(Motion[spec.msKey], surface)
  easing.bezierCurve: MotionLogic.bezierFor(spec.curve, Motion)
  easing.type: MotionLogic.easingType(spec.curve, Easing)
}
