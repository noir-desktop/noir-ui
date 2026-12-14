import QtTest
import "../../qml"

TestCase {
    name: "Theme"

    function test_primary_defaults_to_noir_accent() {
        compare(Theme.variant, "dark")
        compare(String(Theme.primary).toLowerCase(), "#f5a623")
    }

    function test_apply_changes_only_listed_keys() {
        Theme.apply({ primary: "#112233" })
        compare(String(Theme.primary).toLowerCase(), "#112233")
        compare(String(Theme.foreground).toLowerCase(), "#f4f4f5")
        Theme.reset()
    }

    function test_reset_restores_defaults() {
        Theme.apply({ primary: "#112233", foreground: "#445566" })
        Theme.reset()
        compare(String(Theme.primary).toLowerCase(), "#f5a623")
        compare(String(Theme.foreground).toLowerCase(), "#f4f4f5")
    }

    function test_light_variant_switches_defaults() {
        Theme.variant = "light"
        compare(String(Theme.primary).toLowerCase(), "#865700")
        compare(String(Theme.foreground).toLowerCase(), "#1c1a17")
        Theme.variant = "dark"
        compare(String(Theme.primary).toLowerCase(), "#f5a623")
    }

    function test_fallbacks_without_overrides() {
        Theme.reset()
        compare(String(Theme.elevated).toLowerCase(), String(Tokens.dark.surface.elevated).toLowerCase())
        compare(String(Theme.faintForeground).toLowerCase(), String(Tokens.dark.text.faint).toLowerCase())
    }

    function test_component_clean() {
        Theme.reset()
        Theme.variant = "dark"
    }
}
