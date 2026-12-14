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
    }

    function test_component_clean() {
        Motion.configure({})
    }
}
