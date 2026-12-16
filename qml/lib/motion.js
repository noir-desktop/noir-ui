.pragma library

// Shared motion rules. Pure logic, tested without a compositor.
// Speed 0 means instant. reduce makes every transition instant.

var SURFACES = ["bar", "panel", "popover", "notification", "osd"];
var DEFAULT_SPEED = 1;

function clampSpeed(value) {
  if (typeof value !== "number" || !isFinite(value)) {
    return DEFAULT_SPEED;
  }
  return Math.min(3, Math.max(0, value));
}

function effectiveSpeed(motion, surface) {
  if (motion && motion.reduce === true) {
    return 0;
  }
  var speed = (motion && typeof motion.speed === "number") ? motion.speed : DEFAULT_SPEED;
  var surfaces = (motion && motion.surfaces) || {};
  var surfaceSpeed = (typeof surfaces[surface] === "number") ? surfaces[surface] : DEFAULT_SPEED;
  return clampSpeed(speed * surfaceSpeed);
}

function durationMs(baseMs, speed) {
  if (speed === 0) {
    return 0;
  }
  return Math.round(baseMs / speed);
}

function staggerDelayMs(index, stepMs, speed) {
  if (speed === 0) {
    return 0;
  }
  return Math.round(index * stepMs / speed);
}

function bezierCurve(points) {
  if (!Array.isArray(points) || points.length !== 4) {
    return [0, 0, 1, 1, 1, 1];
  }
  for (var i = 0; i < 4; i++) {
    if (typeof points[i] !== "number" || !isFinite(points[i])) {
      return [0, 0, 1, 1, 1, 1];
    }
  }
  return [points[0], points[1], points[2], points[3], 1, 1];
}

function presetSpec(kind, playful) {
  var spec;
  if (kind === "exit") {
    spec = { msKey: "exitMs", curve: "curveIn" };
  } else if (kind === "hover") {
    spec = { msKey: "hoverMs", curve: "outCubic" };
  } else {
    spec = { msKey: "enterMs", curve: "curveOut" };
  }
  if (playful === true) {
    spec.curve = "outBack";
  }
  return spec;
}

function easingType(curve, easingEnum) {
  if (curve === "outCubic") {
    return easingEnum.OutCubic;
  }
  if (curve === "outBack") {
    return easingEnum.OutBack;
  }
  return easingEnum.BezierSpline;
}

function bezierFor(curve, motion) {
  if (curve === "curveOut" || curve === "curveIn" || curve === "curveInOut") {
    return motion[curve];
  }
  return [];
}

function revealPlan(shown, speed, enterMs, exitMs, delayIndex, stepMs) {
  var target = shown ? 1 : 0;
  var instant = speed === 0;
  if (instant) {
    return { target: target, durationMs: 0, delayMs: 0, instant: true };
  }
  var base = shown ? enterMs : exitMs;
  var idx = delayIndex > 0 ? delayIndex : 0;
  return {
    target: target,
    durationMs: durationMs(base, speed),
    delayMs: shown ? staggerDelayMs(idx, stepMs, speed) : 0,
    instant: false
  };
}

function remainingMs(duration, current, target) {
  var c = Math.min(1, Math.max(0, current));
  return Math.round(duration * Math.abs(target - c));
}

function sampleCurve(points, count) {
  var c = bezierCurve(points);
  var x1 = c[0], y1 = c[1], x2 = c[2], y2 = c[3];
  var n = count > 0 ? count : 1;
  var out = [];
  for (var i = 0; i <= n; i++) {
    var t = i / n;
    var u = 1 - t;
    var tt = t * t;
    var uu = u * u;
    var ttt = tt * t;
    var x = 3 * uu * t * x1 + 3 * u * tt * x2 + ttt;
    var y = 3 * uu * t * y1 + 3 * u * tt * y2 + ttt;
    out.push({ x: x, y: y });
  }
  return out;
}
