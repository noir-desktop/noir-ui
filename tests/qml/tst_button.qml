import QtQuick
import QtQuick.Window
import QtTest
import "../../qml"

TestCase {
    name: "Button"

    Component {
        id: stageFactory
        Window {
            visible: true
            width: 420
            height: 420
            property alias defaultButton: defaultButton
            property alias mediumButton: mediumButton
            property alias selectedButton: selectedButton
            property alias primaryButton: primaryButton
            property alias ghostButton: ghostButton
            property alias iconOnlyButton: iconOnlyButton
            property alias clearIconButton: clearIconButton
            property alias chip: chip
            property int clicks: 0
            Button {
                id: defaultButton
                y: 10
                label: "Default"
                onClicked: clicks++
            }
            Button {
                id: mediumButton
                y: 50
                size: "md"
                label: "Medium"
            }
            Button {
                id: selectedButton
                y: 90
                variant: "selected"
                label: "Selected"
            }
            Button {
                id: primaryButton
                y: 130
                variant: "primary"
                label: "Done"
            }
            Button {
                id: ghostButton
                y: 170
                variant: "ghost"
                label: "Ghost"
            }
            Button {
                id: iconOnlyButton
                y: 210
                iconName: "power"
            }
            IconButton {
                id: clearIconButton
                y: 250
                iconName: "x"
                accessibleName: "Clear"
            }
            Chip {
                id: chip
                y: 290
                label: "Filter"
                selected: true
            }
        }
    }

    Component {
        id: pillFactory
        PanelPill {
            label: "Shut down"
            accentBorder: true
        }
    }

    function makeStage() {
        var win = stageFactory.createObject(null, {})
        verify(win !== null)
        win.requestActivate()
        tryVerify(function() { return win.active }, 2000)
        return win
    }

    function test_default_sizing_and_rest_color() {
        var win = makeStage()
        compare(win.defaultButton.height, 28)
        compare(win.mediumButton.height, 32)
        compare(String(win.defaultButton.background.color).toLowerCase(), String(Theme.border).toLowerCase())
        compare(win.defaultButton.background.border.width, 0)
        win.destroy()
    }

    function test_selected_and_primary_colors() {
        var win = makeStage()
        compare(String(win.selectedButton.background.color).toLowerCase(), String(Qt.alpha(Theme.primary, 0.18)).toLowerCase())
        compare(String(win.selectedButton.textItem.color).toLowerCase(), String(Theme.primary).toLowerCase())
        compare(String(win.primaryButton.background.color).toLowerCase(), String(Theme.primary).toLowerCase())
        compare(String(win.primaryButton.textItem.color).toLowerCase(), String(Theme.primaryForeground).toLowerCase())
        win.destroy()
    }

    function test_focus_ring_and_keyboard_click() {
        var win = makeStage()
        win.defaultButton.forceActiveFocus(Qt.TabFocusReason)
        tryVerify(function() { return win.defaultButton.activeFocus }, 2000)
        compare(win.defaultButton.background.border.width, 2)
        compare(win.defaultButton.background.border.color, Theme.primary)
        keyClick(Qt.Key_Return)
        compare(win.clicks, 1)
        keyClick(Qt.Key_Space)
        compare(win.clicks, 2)
        win.destroy()
    }

    function test_icon_only_button_is_circular() {
        var win = makeStage()
        compare(win.iconOnlyButton.width, 28)
        compare(win.iconOnlyButton.height, 28)
        verify(win.iconOnlyButton.iconItem !== null)
        win.destroy()
    }

    function test_icon_button_accessible_and_sized() {
        var win = makeStage()
        compare(win.clearIconButton.width, 28)
        compare(win.clearIconButton.height, 28)
        compare(win.clearIconButton.Accessible.name, "Clear")
        compare(win.clearIconButton.Accessible.role, Accessible.Button)
        win.destroy()
    }

    function test_chip_follows_selected() {
        var win = makeStage()
        compare(win.chip.variant, "selected")
        win.chip.selected = false
        compare(win.chip.variant, "default")
        wait(500)
        compare(String(win.chip.background.color).toLowerCase(), String(Theme.border).toLowerCase())
        win.destroy()
    }

    function test_panel_pill_maps_accent_and_warns() {
        ignoreWarning(/PanelPill is deprecated/)
        var pill = createTemporaryObject(pillFactory, this, {})
        verify(pill !== null)
        compare(pill.variant, "selected")
    }

    function test_component_clean() {
        Theme.reset()
        Theme.variant = "dark"
    }
}
