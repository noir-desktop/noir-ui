import QtQuick
import QtQuick.Window
import QtTest
import "../../qml"
import "../../qml/lib/tooltip.js" as TooltipLogic

TestCase {
    name: "Tooltip"

    Component {
        id: stageFactory
        Window {
            visible: true
            width: 320
            height: 240
            property alias host: host
            property alias tip: tip
            property alias action: action
            property alias under: under
            property alias underTip: underTip
            property alias actionTip: actionTip
            property int clicks: 0
            IconButton {
                id: action
                x: 200
                y: 100
                iconName: "x"
                accessibleName: "Close"
                onClicked: clicks++
                Tooltip {
                    id: actionTip
                    text: "Close"
                    delay: 30
                }
            }
            // The label is declared first, so the hover-enabled button after
            // it sits above it: the label must still see the pointer.
            Item {
                id: under
                x: 20
                y: 180
                width: 40
                height: 40
                Tooltip {
                    id: underTip
                    text: "Under"
                    delay: 30
                }
                Button {
                    anchors.fill: parent
                    iconName: "x"
                }
            }
            Rectangle {
                id: host
                x: 120
                y: 100
                width: 28
                height: 28
                color: "#222226"
                Tooltip {
                    id: tip
                    text: "Wi-Fi"
                    delay: 60
                }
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

    // ---- pure rules ----

    function test_can_show_needs_hover_active_and_text() {
        verify(TooltipLogic.canShow(true, true, "Wi-Fi"))
        verify(!TooltipLogic.canShow(false, true, "Wi-Fi"))
        verify(!TooltipLogic.canShow(true, false, "Wi-Fi"))
        verify(!TooltipLogic.canShow(true, true, ""))
        verify(!TooltipLogic.canShow(true, true, "   "))
        verify(!TooltipLogic.canShow(true, true, null))
    }

    function test_position_centers_on_the_host_side() {
        var host = { width: 28, height: 28 }
        var size = { width: 60, height: 24 }
        compare(TooltipLogic.position("bottom", host, size, 8), { x: -16, y: 36 })
        compare(TooltipLogic.position("top", host, size, 8), { x: -16, y: -32 })
        compare(TooltipLogic.position("right", host, size, 8), { x: 36, y: 2 })
        compare(TooltipLogic.position("left", host, size, 8), { x: -68, y: 2 })
        compare(TooltipLogic.position("nonsense", host, size, 8), { x: -16, y: 36 })
    }

    function test_origin_sits_on_the_side_facing_the_host() {
        compare(TooltipLogic.origin("bottom"), "top")
        compare(TooltipLogic.origin("top"), "bottom")
        compare(TooltipLogic.origin("right"), "left")
        compare(TooltipLogic.origin("left"), "right")
        compare(TooltipLogic.origin("x"), "top")
    }

    // ---- component ----

    function test_hover_shows_after_the_delay_and_leaving_hides() {
        var win = makeStage()
        verify(!win.tip.shown)
        mouseMove(win, win.host.x + 14, win.host.y + 14)
        tryVerify(function() { return win.tip.shown }, 2000)
        mouseMove(win, 10, 10)
        tryVerify(function() { return !win.tip.shown }, 2000)
        win.destroy()
    }

    function test_empty_text_never_shows() {
        var win = makeStage()
        win.tip.text = ""
        mouseMove(win, win.host.x + 14, win.host.y + 14)
        wait(250)
        verify(!win.tip.shown)
        win.destroy()
    }

    function test_inactive_tooltip_stays_hidden() {
        var win = makeStage()
        win.tip.active = false
        mouseMove(win, win.host.x + 14, win.host.y + 14)
        wait(250)
        verify(!win.tip.shown)
        win.destroy()
    }

    function test_show_and_hide_can_be_called_directly() {
        var win = makeStage()
        win.tip.show()
        tryVerify(function() { return win.tip.shown }, 2000)
        win.tip.hide()
        tryVerify(function() { return !win.tip.shown }, 2000)
        win.destroy()
    }

    function test_label_is_dark_with_a_hairline() {
        var win = makeStage()
        win.tip.show()
        tryVerify(function() { return win.tip.shown }, 2000)
        compare(String(win.tip.surfaceColor).toLowerCase(), String(Theme.background).toLowerCase())
        compare(String(win.tip.textColor).toLowerCase(), String(Theme.foreground).toLowerCase())
        win.destroy()
    }

    function test_text_is_exposed_to_assistive_tech() {
        var win = makeStage()
        compare(win.tip.Accessible.name, "Wi-Fi")
        win.destroy()
    }

    // The label must never take a click away from the control it names.
    function test_clicks_reach_the_control_with_a_tooltip() {
        var win = makeStage()
        mouseClick(win, win.action.x + 14, win.action.y + 14)
        compare(win.clicks, 1)
        mouseMove(win, win.action.x + 16, win.action.y + 16)
        tryVerify(function() { return win.actionTip.shown }, 2000)
        mouseClick(win, win.action.x + 16, win.action.y + 16)
        compare(win.clicks, 2)
        win.destroy()
    }

    function test_pressing_the_control_hides_the_label() {
        var win = makeStage()
        mouseMove(win, win.action.x + 14, win.action.y + 14)
        tryVerify(function() { return win.actionTip.shown }, 2000)
        mousePress(win, win.action.x + 14, win.action.y + 14)
        tryVerify(function() { return !win.actionTip.shown }, 2000)
        mouseRelease(win, win.action.x + 14, win.action.y + 14)
        win.destroy()
    }

    function test_label_shows_even_when_a_control_sits_above_it() {
        var win = makeStage()
        mouseMove(win, win.under.x + 20, win.under.y + 20)
        tryVerify(function() { return win.underTip.shown }, 2000)
        win.destroy()
    }
}
