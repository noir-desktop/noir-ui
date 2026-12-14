import QtTest
import "../../qml"

TestCase {
    name: "Tokens"

    function test_dark_accent() {
        compare(Tokens.dark.accent.primary.toUpperCase(), "#F5A623")
    }

    function test_light_accent() {
        compare(Tokens.light.accent.primary.toUpperCase(), "#865700")
    }

    function test_motion() {
        compare(Tokens.cascadeStepMs, 30)
        compare(Tokens.riseDistance, 8)
    }
}
