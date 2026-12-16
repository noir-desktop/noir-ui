import QtTest
import "../../qml"
import "../../qml/lib/motion.js" as MotionLogic

TestCase {
    name: "Motion"

    function test_effective_speed_defaults_to_one() {
        var motion = { reduce: false, speed: 1, surfaces: { bar: 1, panel: 1, popover: 1, notification: 1, osd: 1 } };
        compare(MotionLogic.effectiveSpeed(motion, "panel"), 1)
    }

    function test_effective_speed_combines() {
        var motion = { reduce: false, speed: 2, surfaces: { panel: 0.5 } };
        compare(MotionLogic.effectiveSpeed(motion, "panel"), 1)
    }

    function test_reduce_is_zero() {
        var motion = { reduce: true, speed: 2, surfaces: { panel: 1 } };
        compare(MotionLogic.effectiveSpeed(motion, "panel"), 0);
        compare(MotionLogic.effectiveSpeed(motion, "bar"), 0)
    }

    function test_clamps_range() {
        var high = { reduce: false, speed: 3, surfaces: { panel: 3 } };
        compare(MotionLogic.effectiveSpeed(high, "panel"), 3);
        var low = { reduce: false, speed: 0, surfaces: { panel: 1 } };
        compare(MotionLogic.effectiveSpeed(low, "panel"), 0)
    }

    function test_unknown_surface_is_one() {
        var motion = { reduce: false, speed: 1, surfaces: {} };
        compare(MotionLogic.effectiveSpeed(motion, "unknown-surface"), 1);
        var fast = { reduce: false, speed: 2, surfaces: {} };
        compare(MotionLogic.effectiveSpeed(fast, "unknown-surface"), 2)
    }

    function test_duration_rules() {
        compare(MotionLogic.durationMs(200, 0), 0)
        compare(MotionLogic.durationMs(200, 2), 100)
    }

    function test_stagger_rules() {
        compare(MotionLogic.staggerDelayMs(3, 40, 1), 120)
        compare(MotionLogic.staggerDelayMs(3, 40, 2), 60)
        compare(MotionLogic.staggerDelayMs(3, 40, 0), 0)
    }

    function test_duration_defaults() {
        Motion.configure({})
        compare(Motion.duration(160, "popover"), 160)
        compare(Motion.stagger(2, 30, "popover"), 60)
    }

    function test_reduce_stops_motion() {
        Motion.configure({ reduce: true })
        compare(Motion.duration(160, "popover"), 0)
        compare(Motion.stagger(2, 30, "popover"), 0)
        Motion.configure({})
    }

    function test_numbers_match_tokens() {
        compare(Motion.fadeMs, Tokens.fadeMs)
        compare(Motion.riseDistance, Tokens.riseDistance)
        compare(Motion.pulseMs, 900)
        compare(Motion.overshoot, 1.4)
        compare(Motion.springStiffness, 3)
        compare(Motion.springDamping, 0.25)
        compare(Motion.springMass, 1)
        compare(Motion.enterMs, 220)
        compare(Motion.exitMs, 140)
        compare(Motion.hoverMs, 120)
        compare(Motion.curveOut, [0.16, 1, 0.3, 1, 1, 1])
        compare(Motion.curveIn, [0.7, 0, 0.84, 0, 1, 1])
        compare(Motion.curveInOut, [0.65, 0, 0.35, 1, 1, 1])
    }

    function test_bezier_curve() {
        compare(MotionLogic.bezierCurve([0.16, 1, 0.3, 1]), [0.16, 1, 0.3, 1, 1, 1])
        compare(MotionLogic.bezierCurve([1, 2]), [0, 0, 1, 1, 1, 1])
        compare(MotionLogic.bezierCurve("x"), [0, 0, 1, 1, 1, 1])
        compare(MotionLogic.bezierCurve([1, 2, 3, "a"]), [0, 0, 1, 1, 1, 1])
        compare(MotionLogic.bezierCurve([0, 0, NaN, 1]), [0, 0, 1, 1, 1, 1])
    }

    function test_preset_spec() {
        compare(MotionLogic.presetSpec("enter", false), { msKey: "enterMs", curve: "curveOut" })
        compare(MotionLogic.presetSpec("exit", false), { msKey: "exitMs", curve: "curveIn" })
        compare(MotionLogic.presetSpec("hover", false), { msKey: "hoverMs", curve: "outCubic" })
        compare(MotionLogic.presetSpec("bogus", false), { msKey: "enterMs", curve: "curveOut" })
        compare(MotionLogic.presetSpec("exit", true).curve, "outBack")
    }

    function test_reveal_plan() {
        compare(MotionLogic.revealPlan(true, 1, 220, 140, 3, 30), { target: 1, durationMs: 220, delayMs: 90, instant: false })
        compare(MotionLogic.revealPlan(false, 1, 220, 140, 3, 30), { target: 0, durationMs: 140, delayMs: 0, instant: false })
        compare(MotionLogic.revealPlan(true, 2, 220, 140, 3, 30), { target: 1, durationMs: 110, delayMs: 45, instant: false })
        compare(MotionLogic.revealPlan(true, 0, 220, 140, 3, 30), { target: 1, durationMs: 0, delayMs: 0, instant: true })
        compare(MotionLogic.revealPlan(true, 1, 220, 140, -2, 30).delayMs, 0)
    }

    function test_remaining_ms() {
        compare(MotionLogic.remainingMs(220, 0.25, 1), 165)
        compare(MotionLogic.remainingMs(140, 1, 0), 140)
        compare(MotionLogic.remainingMs(140, 0.5, 0.5), 0)
    }

    function test_sample_curve() {
        var pts = MotionLogic.sampleCurve([0.16, 1, 0.3, 1], 24)
        compare(pts.length, 25)
        compare(pts[0], { x: 0, y: 0 })
        compare(pts[24], { x: 1, y: 1 })
        verify(pts[3].y > 0.3)

        var lin = MotionLogic.sampleCurve([0, 0, 1, 1], 4)
        compare(lin.length, 5)
        for (var i = 0; i < lin.length; i++) {
            verify(Math.abs(lin[i].x - lin[i].y) < 0.01)
        }

        var bad = MotionLogic.sampleCurve("nope", 4)
        compare(bad.length, 5)
        compare(bad[0], { x: 0, y: 0 })
        compare(bad[4], { x: 1, y: 1 })
        verify(Math.abs(bad[2].x - 0.5) < 0.01)
    }

    function test_component_clean() {
        Motion.configure({})
    }
}
