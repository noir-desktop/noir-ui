import QtQuick
import QtQuick.Window
import QtTest
import "../../qml"

TestCase {
    name: "TextField"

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
