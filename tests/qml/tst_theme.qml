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

    function test_outline_defaults_to_surface_outline() {
        Theme.reset()
        Theme.variant = "dark"
        compare(String(Theme.outline).toLowerCase(), String(Tokens.dark.surface.outline).toLowerCase())
        Theme.variant = "light"
        compare(String(Theme.outline).toLowerCase(), String(Tokens.light.surface.outline).toLowerCase())
        Theme.variant = "dark"
    }

    function test_primary_foreground_defaults_to_accent_on_primary() {
        Theme.reset()
        Theme.variant = "dark"
        compare(String(Theme.primaryForeground).toLowerCase(), String(Tokens.dark.accent.onPrimary).toLowerCase())
        Theme.variant = "light"
        compare(String(Theme.primaryForeground).toLowerCase(), String(Tokens.light.accent.onPrimary).toLowerCase())
        Theme.variant = "dark"
    }

    function test_apply_overrides_outline_and_primary_foreground() {
        Theme.apply({ outline: "#112233", primaryForeground: "#445566" })
        compare(String(Theme.outline).toLowerCase(), "#112233")
        compare(String(Theme.primaryForeground).toLowerCase(), "#445566")
        Theme.reset()
    }

    function test_component_clean() {
        Theme.reset()
        Theme.variant = "dark"
    }
}
