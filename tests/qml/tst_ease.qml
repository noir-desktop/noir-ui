import QtQuick
import QtTest
import "../../qml"

TestCase {
    name: "Ease"
    when: windowShown

    Window {
        id: win
        width: 200
        height: 200
        visible: true
    }

    Component {
        id: easeNumComp
        EaseNumber {}
    }

    Component {
        id: easeColComp
        EaseColor {}
    }

    Component {
        id: rectColorComp
        Rectangle {
            width: 40
            height: 40
            color: "#000000"
            Behavior on color {
                EaseColor { kind: "hover" }
            }
        }
    }

    function cleanup() {
        Motion.configure({})
    }

    function test_ease_number_kinds() {
        var enter = createTemporaryObject(easeNumComp, win, { kind: "enter" })
        compare(enter.duration, 220)
        compare(enter.easingType, Easing.BezierSpline)
        compare(enter.easing.bezierCurve, [0.16, 1, 0.3, 1, 1, 1])

        var exit = createTemporaryObject(easeNumComp, win, { kind: "exit" })
        compare(exit.duration, 140)
        compare(exit.easingType, Easing.BezierSpline)
        compare(exit.easing.bezierCurve, [0.7, 0, 0.84, 0, 1, 1])

        var hover = createTemporaryObject(easeNumComp, win, { kind: "hover" })
        compare(hover.duration, 120)
        compare(hover.easingType, Easing.OutCubic)

        var playful = createTemporaryObject(easeNumComp, win, { kind: "enter", playful: true })
        compare(playful.easingType, Easing.OutBack)
        compare(playful.easing.overshoot, 1.4)
    }

    function test_ease_number_speed_and_surface() {
        var anim = createTemporaryObject(easeNumComp, win, { kind: "enter", surface: "popover" })
        Motion.configure({ speed: 2 })
        compare(anim.duration, 110)

        Motion.configure({ speed: 0 })
        compare(anim.duration, 0)

        Motion.configure({ speed: 1, reduce: true })
        compare(anim.duration, 0)

        Motion.configure({ surfaces: { popover: 0.5 } })
        compare(anim.duration, 440)
    }

    function test_ease_color_kinds_and_animation() {
        var enter = createTemporaryObject(easeColComp, win, { kind: "enter" })
        compare(enter.duration, 220)
        compare(enter.easingType, Easing.BezierSpline)
        compare(enter.easing.bezierCurve, [0.16, 1, 0.3, 1, 1, 1])

        var hover = createTemporaryObject(easeColComp, win, { kind: "hover" })
        compare(hover.duration, 120)
        compare(hover.easingType, Easing.OutCubic)

        var box = createTemporaryObject(rectColorComp, win)
        box.color = "#F5A623"
        tryCompare(box, "color", "#f5a623", 1000)
    }
}
