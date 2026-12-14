import QtQuick
import QtQuick.Window
import QtTest
import "../../qml"

TestCase {
    name: "Controls"

    Component {
        id: stageFactory
        Window {
            visible: true
            width: 400
            height: 200
            property alias toggle: toggle
            property alias slider: slider
            property alias plainSlider: plainSlider
            property alias describedSlider: describedSlider
            property alias icon: icon
            Toggle {
                id: toggle
            }
            Slider {
                id: slider
                y: 40
            }
            Slider {
                id: plainSlider
                y: 120
                value: 0.15
            }
            Slider {
                id: describedSlider
                y: 150
                value: 0.15
                accessibleDescription: "Battery low warning, 15 percent"
            }
            Icon {
                id: icon
                name: "moon"
                y: 80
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

    function test_toggle_flips_on_click() {
        var win = makeStage()
        compare(win.toggle.checked, false)
        mouseClick(win.toggle, win.toggle.width / 2, win.toggle.height / 2)
        compare(win.toggle.checked, true)
        mouseClick(win.toggle, win.toggle.width / 2, win.toggle.height / 2)
        compare(win.toggle.checked, false)
        win.destroy()
    }

    function test_toggle_flips_on_space() {
        var win = makeStage()
        win.toggle.forceActiveFocus()
        keyClick(Qt.Key_Space)
        compare(win.toggle.checked, true)
        win.destroy()
    }

    function test_slider_moves_by_key_step_on_right() {
        var win = makeStage()
        compare(win.slider.keyStep, 0.05)
        compare(win.slider.value, 0)
        win.slider.forceActiveFocus()
        keyClick(Qt.Key_Right)
        compare(win.slider.value, 0.05)
        win.destroy()
    }

    function test_slider_description_defaults_to_percent() {
        var win = makeStage()
        compare(win.plainSlider.Accessible.description, "15%")
        win.destroy()
    }

    function test_slider_description_uses_accessible_description() {
        var win = makeStage()
        compare(win.describedSlider.Accessible.description, "Battery low warning, 15 percent")
        win.destroy()
    }

    function test_icon_loads_known_name() {
        var win = makeStage()
        tryCompare(win.icon, "imageStatus", Image.Ready, 2000)
        win.destroy()
    }
}
