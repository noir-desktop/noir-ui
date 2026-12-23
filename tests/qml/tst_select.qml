import QtQuick
import QtQuick.Window
import QtTest
import "../../qml"

TestCase {
    name: "Select"

    Component {
        id: stageFactory
        Window {
            visible: true
            width: 400
            height: 400
            property alias select: select
            property int fired: 0
            property int firedIndex: -1
            Select {
                id: select
                y: 10
                width: 200
                model: ["a", "b"]
                currentIndex: 0
                accessibleName: "Choice"
                onActivated: index => {
                    fired++
                    firedIndex = index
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

    function test_initial_index_selects_first() {
        var win = makeStage()
        compare(win.select.currentIndex, 0)
        compare(win.select.currentValue, "a")
        compare(win.select.pillItem.Accessible.name, "Choice")
        win.destroy()
    }

    function test_choose_second_fires_once() {
        var win = makeStage()
        mouseClick(win.select.pillItem, win.select.pillItem.width / 2, win.select.pillItem.height / 2)
        tryVerify(function() { return win.select.open }, 2000)
        wait(500)
        var entry = win.select.entryAt(1)
        verify(entry !== null)
        mouseClick(entry, entry.width / 2, entry.height / 2)
        compare(win.select.currentIndex, 1)
        compare(win.fired, 1)
        compare(win.firedIndex, 1)
        compare(win.select.open, false)
        win.destroy()
    }

    function test_escape_closes_without_change() {
        var win = makeStage()
        mouseClick(win.select.pillItem, win.select.pillItem.width / 2, win.select.pillItem.height / 2)
        tryVerify(function() { return win.select.open }, 2000)
        keyClick(Qt.Key_Escape)
        compare(win.select.open, false)
        compare(win.select.currentIndex, 0)
        compare(win.fired, 0)
        win.destroy()
    }

    function test_component_clean() {
        Theme.reset()
        Theme.variant = "dark"
    }
}
