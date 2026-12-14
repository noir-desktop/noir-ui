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
