import QtQuick
import QtQuick.Window
import QtTest
import "../../qml"

TestCase {
    name: "TextField"

    Component {
        id: spyComponent
        SignalSpy {}
    }

    Component {
        id: stageFactory
        Window {
            visible: true
            width: 400
            height: 320
            property alias outlined: outlined
            property alias embedded: embedded
            property alias errorField: errorField
            property alias clearField: clearField
            property alias pill: pill
            TextField {
                id: outlined
                y: 10
                width: 300
                placeholderText: "Search settings"
            }
            TextField {
                id: embedded
                y: 60
                width: 300
                variant: "embedded"
                iconName: "search"
                placeholderText: "Search"
            }
            TextField {
                id: errorField
                y: 110
                width: 300
                error: true
                placeholderText: "Name"
            }
            TextField {
                id: pill
                y: 210
                width: 360
                variant: "pill"
                iconName: "lock"
                actionIcon: "arrow-up"
                placeholderText: "Enter your password"
                echoMode: TextInput.Password
            }
            TextField {
                id: clearField
                y: 160
                width: 300
                clearable: true
                placeholderText: "Filter"
                text: "hello"
            }
        }
    }

    function makeStage() {
        var win = stageFactory.createObject(null, {})
        verify(win !== null)
        win.requestActivate()
        tryVerify(function() { return win.active }, 2000)
        return win
    }

    function test_rest_border_uses_outline() {
        var win = makeStage()
        compare(win.outlined.background.border.width, 1)
        compare(String(win.outlined.background.border.color).toLowerCase(), String(Theme.outline).toLowerCase())
        win.destroy()
    }

    function test_focus_ring_uses_primary() {
        var win = makeStage()
        win.outlined.forceActiveFocus()
        tryVerify(function() { return win.outlined.activeFocus }, 2000)
        compare(win.outlined.background.border.width, 2)
        compare(String(win.outlined.background.border.color).toLowerCase(), String(Theme.primary).toLowerCase())
        win.destroy()
    }

    function test_embedded_shows_icon_and_full_width_ring_on_focus() {
        var win = makeStage()
        verify(win.embedded.iconItem !== null)
        compare(win.embedded.iconItem.name, "search")
        win.embedded.forceActiveFocus()
        tryVerify(function() { return win.embedded.activeFocus }, 2000)
        compare(win.embedded.background.border.width, 2)
        compare(String(win.embedded.background.border.color).toLowerCase(), String(Theme.primary).toLowerCase())
        win.destroy()
    }

    function test_error_uses_destructive() {
        var win = makeStage()
        compare(String(win.errorField.background.border.color).toLowerCase(), String(Theme.destructive).toLowerCase())
        win.errorField.forceActiveFocus()
        tryVerify(function() { return win.errorField.activeFocus }, 2000)
        compare(String(win.errorField.background.border.color).toLowerCase(), String(Theme.destructive).toLowerCase())
        win.destroy()
    }

    function test_clear_empties_and_keeps_focus() {
        var win = makeStage()
        win.clearField.forceActiveFocus()
        tryVerify(function() { return win.clearField.activeFocus }, 2000)
        mouseClick(win.clearField, win.clearField.width - 15, win.clearField.height / 2)
        compare(win.clearField.text, "")
        compare(win.clearField.activeFocus, true)
        win.destroy()
    }

    function test_pill_is_a_44_px_pill_with_a_1_px_border() {
        var win = makeStage()
        compare(win.pill.height, 44)
        compare(win.pill.background.radius, 22)
        compare(win.pill.background.border.width, 1)
        compare(String(win.pill.background.border.color).toLowerCase(), String(Theme.border).toLowerCase())
        compare(win.pill.iconItem.name, "lock")
        win.destroy()
    }

    function test_pill_focus_keeps_the_1_px_border_in_primary() {
        var win = makeStage()
        win.pill.forceActiveFocus()
        tryVerify(function() { return win.pill.activeFocus }, 2000)
        compare(win.pill.background.border.width, 1)
        compare(String(win.pill.background.border.color).toLowerCase(), String(Theme.primary).toLowerCase())
        win.destroy()
    }

    function test_pill_error_border_is_destructive() {
        var win = makeStage()
        win.pill.error = true
        compare(String(win.pill.background.border.color).toLowerCase(), String(Theme.destructive).toLowerCase())
        win.destroy()
    }

    function test_pill_action_is_a_28_px_circle_dim_until_enabled() {
        var win = makeStage()
        var action = win.pill.actionItem
        compare(action.width, 28)
        compare(action.height, 28)
        compare(action.visible, true)
        compare(String(action.color).toLowerCase(), String(Theme.border).toLowerCase())
        compare(String(win.pill.actionIconItem.tint).toLowerCase(), String(Theme.faintForeground).toLowerCase())
        win.pill.actionEnabled = true
        compare(String(action.color).toLowerCase(), String(Theme.primary).toLowerCase())
        compare(String(win.pill.actionIconItem.tint).toLowerCase(), String(Theme.primaryForeground).toLowerCase())
        win.destroy()
    }

    function test_pill_action_emits_only_when_enabled() {
        var win = makeStage()
        var spy = createTemporaryObject(spyComponent, win, { target: win.pill, signalName: "actionTriggered" })
        var action = win.pill.actionItem
        mouseClick(action)
        compare(spy.count, 0)
        win.pill.actionEnabled = true
        mouseClick(action)
        compare(spy.count, 1)
        win.destroy()
    }

    function test_other_variants_have_no_action() {
        var win = makeStage()
        compare(win.outlined.actionItem.visible, false)
        win.destroy()
    }

    function test_accessible_name_defaults_to_placeholder() {
        var win = makeStage()
        compare(win.outlined.Accessible.name, "Search settings")
        win.destroy()
    }

    function test_component_clean() {
        Theme.reset()
        Theme.variant = "dark"
    }
}
