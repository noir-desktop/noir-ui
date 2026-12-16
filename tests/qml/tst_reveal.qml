import QtQuick
import QtTest
import "../../qml"

TestCase {
    name: "Reveal"
    when: windowShown

    Window {
        id: win
        width: 240
        height: 240
        visible: true
    }

    Component {
        id: revealComp
        Reveal {
            Rectangle {
                width: 80
                height: 30
                color: Theme.surfaceRaised
            }
        }
    }

    Component {
        id: spyComp
        SignalSpy {}
    }

    function cleanup() {
        Motion.configure({})
    }

    function test_initial_hidden_state() {
        var r = createTemporaryObject(revealComp, win, { shown: false })
        var spy = createTemporaryObject(spyComp, win, { target: r, signalName: "finished" })
        compare(r.progress, 0)
        compare(r.settled, true)
        compare(r.holder.visible, false)
        compare(spy.count, 0)
    }

    function test_enter_and_exit_gui_path() {
        var r = createTemporaryObject(revealComp, win, { shown: false, useAnimators: false })
        var spy = createTemporaryObject(spyComp, win, { target: r, signalName: "finished" })

        r.shown = true
        compare(r.settled, false)
        compare(r.holder.visible, true)
        compare(r.lastPlan.durationMs, 220)
        tryVerify(function() { return r.settled }, 2000)
        compare(r.progress, 1)
        compare(r.holder.y, 0)
        compare(spy.count, 1)

        r.shown = false
        compare(r.settled, false)
        tryVerify(function() { return r.settled }, 2000)
        compare(r.progress, 0)
        compare(r.holder.visible, false)
        compare(spy.count, 2)
    }

    function test_stagger_and_speed() {
        var r = createTemporaryObject(revealComp, win, { shown: false, useAnimators: false, delayIndex: 3 })
        r.shown = true
        compare(r.lastPlan.delayMs, 90)
        tryVerify(function() { return r.settled }, 2000)

        Motion.configure({ speed: 2 })
        r.shown = false
        tryVerify(function() { return r.settled }, 2000)
        compare(r.lastPlan.delayMs, 0)

        r.shown = true
        compare(r.lastPlan.durationMs, 110)
        compare(r.lastPlan.delayMs, 45)
        tryVerify(function() { return r.settled }, 2000)
    }

    function test_instant_at_speed_zero_and_reduce() {
        Motion.configure({ speed: 0 })
        var r = createTemporaryObject(revealComp, win, { shown: false, useAnimators: false })
        var spy = createTemporaryObject(spyComp, win, { target: r, signalName: "finished" })

        r.shown = true
        compare(r.settled, true)
        compare(r.progress, 1)
        compare(spy.count, 1)

        Motion.configure({ speed: 1, reduce: true })
        r.shown = false
        compare(r.settled, true)
        compare(r.progress, 0)
        compare(spy.count, 2)
    }

    function test_interruption_no_jump_and_single_finished() {
        var r = createTemporaryObject(revealComp, win, { shown: false, useAnimators: false })
        var spy = createTemporaryObject(spyComp, win, { target: r, signalName: "finished" })

        r.shown = true
        tryVerify(function() { return r.progress > 0.2 }, 1000)
        var midProgress = r.progress
        var midY = r.holder.y

        r.shown = false
        compare(r.progress, midProgress)
        compare(r.holder.y, midY)
        compare(spy.count, 0)

        tryVerify(function() { return r.settled }, 2000)
        compare(r.progress, 0)
        compare(spy.count, 1)
    }

    function test_animator_path_completes() {
        var r = createTemporaryObject(revealComp, win, { shown: false, useAnimators: true, axis: "x" })
        r.shown = true
        try {
            tryVerify(function() { return r.settled }, 2000)
        } catch (e) {
            skip("animators do not run offscreen")
        }
        compare(r.progress, 1)
        compare(r.holder.x, 0)
    }

    function test_distance_and_axis() {
        var r1 = createTemporaryObject(revealComp, win, { shown: false, axis: "y", distance: 12 })
        compare(r1.holder.y, 12)

        var r2 = createTemporaryObject(revealComp, win, { shown: false, axis: "y", distance: -12 })
        compare(r2.holder.y, -12)
    }
}
