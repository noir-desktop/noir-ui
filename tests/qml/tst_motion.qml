import QtTest
import "../../qml"

TestCase {
    name: "Motion"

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
