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
            property alias actionTip: action.tooltipItem
            property alias rowsTip: rowsTip
            property int clicks: 0
            IconButton {
                id: action
                x: 200
                y: 100
                iconName: "x"
                accessibleName: "Close"
                onClicked: clicks++
                tooltipDelay: 30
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
            Tooltip {
                id: rowsTip
                manual: true
                delay: 30
                rows: [{ label: "CPU", value: "12%" }]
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

    function test_can_show_accepts_rows_without_text() {
        verify(TooltipLogic.canShow(true, true, "", [{ label: "CPU", value: "12%" }]));
        verify(!TooltipLogic.canShow(true, true, "", []));
        verify(!TooltipLogic.canShow(true, true, "  ", null));
    }

    function test_position_honors_the_host_offset() {
        const at = TooltipLogic.position("bottom", { x: 100, y: 10, width: 40, height: 20 },
            { width: 60, height: 24 }, 8);
        compare(at.x, 90);
        compare(at.y, 38);
        const side = TooltipLogic.position("right", { x: 5, y: 5, width: 20, height: 20 },
            { width: 50, height: 10 }, 4);
        compare(side.x, 29);
        compare(side.y, 10);
    }

    function test_clean_rows_keeps_only_text_pairs() {
        const out = TooltipLogic.cleanRows([{ label: "A", value: "1" }, { label: 2 }, null, "x", { label: "B", value: 3 }]);
        compare(out.length, 2);
        compare(out[0].label, "A");
        compare(out[1].value, "3");
        compare(TooltipLogic.cleanRows(undefined).length, 0);
    }

    function test_retarget_keeps_the_tooltip_open_on_the_new_item() {
        const w = makeStage();
        w.rowsTip.requestShow(w.under, "k");
        tryVerify(() => w.rowsTip.shown, 1000);
        compare(w.rowsTip.target, w.under);
        compare(w.rowsTip.currentKey, "k");
        w.rowsTip.requestShow(w.action, "j");
        compare(w.rowsTip.target, w.action);
        compare(w.rowsTip.currentKey, "j");
        verify(w.rowsTip.shown);
        w.rowsTip.hideNow();
        tryVerify(() => !w.rowsTip.shown, 1000);
        compare(w.rowsTip.currentKey, "");
        w.destroy();
    }

    function test_show_now_skips_the_delay() {
        const w = makeStage();
        w.rowsTip.delay = 5000;
        w.rowsTip.showNow(w.under, "focus");
        verify(w.rowsTip.shown);
        compare(w.rowsTip.currentKey, "focus");
        w.destroy();
    }

    function test_schedule_hide_only_for_the_current_target() {
        const w = makeStage();
        w.rowsTip.requestShow(w.under, "k");
        tryVerify(() => w.rowsTip.shown, 1000);
        w.rowsTip.scheduleHide(w.action);
        wait(w.rowsTip.hideDelay + 80);
        verify(w.rowsTip.shown);
        w.rowsTip.scheduleHide(w.under);
        tryVerify(() => !w.rowsTip.shown, 1500);
        w.destroy();
    }

    function test_inactive_manual_tooltip_does_not_open() {
        const w = makeStage();
        w.rowsTip.active = false;
        w.rowsTip.requestShow(w.under, "k");
        wait(150);
        verify(!w.rowsTip.shown);
        w.destroy();
    }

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

    function test_icon_button_names_itself_on_hover() {
        const win = makeStage()
        compare(win.actionTip.text, "Close")
        mouseMove(win.action, 14, 14)
        tryVerify(function() { return win.actionTip.shown }, 2000)
        win.action.tooltipEnabled = false
        tryVerify(function() { return !win.actionTip.shown }, 2000)
        win.destroy()
    }

    function test_label_shows_even_when_a_control_sits_above_it() {
        var win = makeStage()
        mouseMove(win, win.under.x + 20, win.under.y + 20)
        tryVerify(function() { return win.underTip.shown }, 2000)
        win.destroy()
    }
}
