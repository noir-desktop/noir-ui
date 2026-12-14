import QtQuick
import QtQuick.Window
import QtTest
import "../../qml"

TestCase {
    name: "States"

    Component {
        id: stageFactory
        Window {
            visible: true
            width: 400
            height: 300
            property alias card: card
            property alias row: row
            PanelStateCard {
                id: card
                message: "No signal"
                actionLabel: "Retry"
            }
            StateRow {
                id: row
                y: 120
                message: "Muted"
            }
        }
    }

    function findByName(item, name) {
        if (item.objectName === name) {
            return item
        }
        for (var i = 0; i < item.children.length; i++) {
            var found = findByName(item.children[i], name)
            if (found !== null) {
                return found
            }
        }
        return null
    }

    function makeStage() {
        var win = stageFactory.createObject(null, {})
        verify(win !== null)
        win.requestActivate()
        tryVerify(function() { return win.active }, 2000)
        return win
    }

    function test_card_action_emits_on_click() {
        var win = makeStage()
        var fired = [false]
        win.card.actionTriggered.connect(function() { fired[0] = true })
        var pill = findByName(win.card, "actionPill")
        verify(pill !== null)
        mouseClick(pill, pill.width / 2, pill.height / 2)
        verify(fired[0])
        win.destroy()
    }

    function test_row_hides_empty_detail() {
        var win = makeStage()
        var detail = findByName(win.row, "detailText")
        verify(detail !== null)
        compare(detail.visible, false)
        win.row.detail = "Off until 7:00"
        compare(detail.visible, true)
        win.destroy()
    }
}
