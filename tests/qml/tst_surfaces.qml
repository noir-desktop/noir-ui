import QtQuick
import QtQuick.Window
import QtTest
import "../../qml"

TestCase {
    name: "Surfaces"

    Component {
        id: stageFactory
        Window {
            visible: true
            width: 480
            height: 640
            property alias segmented: segmented
            property alias row: row
            property alias card: card
            property int fired: 0
            property int firedIndex: -1
            SegmentedControl {
                id: segmented
                y: 10
                width: 300
                model: [{ value: "a", label: "A" }, { value: "b", label: "B" }, { value: "c", label: "C" }]
                currentValue: "a"
                accessibleName: "Choice"
                onActivated: index => {
                    fired++
                    firedIndex = index
                }
                onPicked: value => {
                    segmented.currentValue = value
                }
            }
            Row {
                id: row
                y: 60
                width: 400
                iconName: "moon"
                label: "Title"
                description: "Detail"
                Toggle {
                }
            }
            Card {
                id: card
                y: 140
                width: 400
                title: "Section"
                Toggle {
                }
                Toggle {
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

    function test_segmented_chooses_second() {
        var win = makeStage()
        var second = win.segmented.optionAt(1)
        verify(second !== null)
        mouseClick(second, second.width / 2, second.height / 2)
        compare(win.fired, 1)
        compare(win.firedIndex, 1)
        compare(win.segmented.optionAt(0).variant, "default")
        compare(win.segmented.optionAt(1).variant, "selected")
        compare(win.segmented.optionAt(2).variant, "default")
        win.destroy()
    }

    function test_segmented_arrows_move_focus() {
        var win = makeStage()
        var first = win.segmented.optionAt(0)
        first.forceActiveFocus(Qt.TabFocusReason)
        tryVerify(function() { return first.activeFocus }, 2000)
        keyClick(Qt.Key_Right)
        tryVerify(function() { return win.segmented.optionAt(1).activeFocus }, 2000)
        keyClick(Qt.Key_Left)
        tryVerify(function() { return win.segmented.optionAt(0).activeFocus }, 2000)
        win.destroy()
    }

    function test_row_layout() {
        var win = makeStage()
        compare(win.row.lineItem.height, 48)
        compare(win.row.frameItem.radius, 12)
        compare(win.row.titleItem.font.pixelSize, 14)
        compare(String(win.row.descriptionItem.color).toLowerCase(), String(Theme.mutedForeground).toLowerCase())
        verify(win.row.controlWidth > 0)
        win.destroy()
    }

    function test_card_layout() {
        var win = makeStage()
        compare(win.card.frameItem.radius, 16)
        compare(win.card.titleItem.font.pixelSize, 18)
        compare(win.card.bodyItem.spacing, 8)
        win.destroy()
    }

    function test_component_clean() {
        Theme.reset()
        Theme.variant = "dark"
    }
}
