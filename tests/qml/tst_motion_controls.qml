import QtQuick
import QtTest
import "../../qml"

TestCase {
    name: "MotionControls"
    when: windowShown

    Window {
        id: win
        width: 300
        height: 300
        visible: true
    }

    Component {
        id: toggleComp
        Toggle {}
    }

    Component {
        id: sliderComp
        Slider {}
    }

    Component {
        id: stateRowComp
        StateRow {
            iconName: "refresh-cw"
            message: "Scanning"
            spinning: true
        }
    }

    Component {
        id: stateCardComp
        PanelStateCard {
            iconName: "refresh-cw"
            message: "Loading"
            spinning: true
        }
    }

    Component {
        id: pillComp
        PanelPill {
            label: "Action"
        }
    }

    function cleanup() {
        Motion.configure({})
    }

    function test_toggle_presets_and_click() {
        var t = createTemporaryObject(toggleComp, win)
        var knobX = findChild(t, "toggleKnobX")
        var knobCol = findChild(t, "toggleKnobColor")
        var trackCol = findChild(t, "toggleTrackColor")
        verify(knobX !== null)
        verify(knobCol !== null)
        verify(trackCol !== null)

        compare(knobX.easingType, Easing.OutBack)
        compare(knobX.easing.overshoot, 1.4)
        compare(knobX.duration, 220)
        compare(knobCol.easingType, Easing.OutCubic)
        compare(knobCol.duration, 120)
        compare(trackCol.easingType, Easing.OutCubic)
        compare(trackCol.duration, 120)

        Motion.configure({ speed: 2 })
        compare(knobX.duration, 110)

        Motion.configure({ speed: 0 })
        compare(knobX.duration, 0)

        Motion.configure({ reduce: true })
        compare(knobX.duration, 0)

        Motion.configure({})
        mouseClick(t)
        verify(t.checked)
        tryVerify(function() { return t.background.children[1].x === 19 }, 1000)
    }

    function test_slider_presets() {
        var s = createTemporaryObject(sliderComp, win)
        var handle = findChild(s, "sliderHandle")
        var fill = findChild(s, "sliderFill")
        verify(handle !== null)
        verify(fill !== null)

        compare(handle.easingType, Easing.OutCubic)
        compare(handle.duration, 120)
        compare(fill.easingType, Easing.OutCubic)
        compare(fill.duration, 120)

        Motion.configure({ speed: 2 })
        compare(handle.duration, 60)

        Motion.configure({ speed: 0 })
        compare(handle.duration, 0)
    }

    function test_spinners_use_rotation_animator() {
        var row = createTemporaryObject(stateRowComp, win)
        var rowSpin = findChild(row, "stateSpinner")
        verify(rowSpin !== null)
        verify(rowSpin.loops < 0)
        compare(rowSpin.easing.type, Easing.Linear)
        compare(rowSpin.duration, 900)
        compare(rowSpin.running, true)

        Motion.configure({ speed: 2 })
        compare(rowSpin.duration, 450)

        Motion.configure({ speed: 0 })
        compare(rowSpin.running, false)

        Motion.configure({ reduce: true })
        compare(rowSpin.running, false)

        Motion.configure({})
        row.spinning = false
        compare(rowSpin.running, false)

        var card = createTemporaryObject(stateCardComp, win)
        var cardSpin = findChild(card, "stateSpinner")
        verify(cardSpin !== null)
        verify(cardSpin.loops < 0)
        compare(cardSpin.easing.type, Easing.Linear)
        compare(cardSpin.duration, 900)
        compare(cardSpin.running, true)

        card.spinning = false
        compare(cardSpin.running, false)
    }

    function test_panel_pill_hover() {
        var pill = createTemporaryObject(pillComp, win)
        var hover = findChild(pill, "buttonHover")
        verify(hover !== null)
        compare(hover.easingType, Easing.OutCubic)
        compare(hover.duration, 120)

        Motion.configure({ speed: 0 })
        compare(hover.duration, 0)
        Motion.configure({})

        var bg = pill.background
        var initialColor = bg.color.toString()
        mouseMove(pill, 5, 5)
        tryVerify(function() { return bg.color.toString() !== initialColor }, 1000)
    }
}
