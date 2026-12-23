import QtQuick
import QtQuick.Window
import QtTest
import "../../qml"

// Regression: Card hosts rows in a ColumnLayout body, and layouts ignore
// the width: parent.width bindings pages declare. Row and Card must claim
// Layout.fillWidth so a nested row fills the card instead of collapsing
// to width 0 (which stacked title over description and pushed the
// control off-screen).
TestCase {
    name: "CardRow"

    Component {
        id: stageFactory
        Window {
            visible: true
            width: 600
            height: 400
            property alias card: card
            property alias row: row
            property alias seg: seg
            property alias grid: grid
            Card {
                id: card
                width: 560
                title: "Bar"

                Grid {
                    id: grid
                    width: parent.width
                    columns: 3
                    columnSpacing: 8
                    rowSpacing: 8
                    Repeater {
                        model: 6
                        Rectangle {
                            width: (grid.width - 16) / 3
                            height: 40
                            color: "#444"
                        }
                    }
                }

                Row {
                    id: row
                    width: parent.width
                    label: "Style"
                    description: "Edge frame or floating bar"

                    SegmentedControl {
                        id: seg
                        model: [{ value: "edge", label: "Edge" }, { value: "floating", label: "Floating" }]
                        currentValue: "edge"
                    }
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

    function test_nested_row_fills_card() {
        var win = makeStage()
        wait(500)
        verify(win.row.width > 400, "row fills card, got " + win.row.width)
    }

    function test_label_stacks_above_description() {
        var win = makeStage()
        wait(500)
        verify(win.row.descriptionItem.visible, "description visible")
        verify(win.row.titleItem.y < win.row.descriptionItem.y,
            "title above description, got " + win.row.titleItem.y + " vs " + win.row.descriptionItem.y)
    }

    function test_slotted_control_visible_with_size() {
        var win = makeStage()
        wait(500)
        verify(win.seg.visible, "segmented visible")
        verify(win.seg.width > 50, "segmented has size, got " + win.seg.width)
    }

    function test_nested_grid_fills_card() {
        var win = makeStage()
        wait(500)
        verify(win.grid.width > 400, "grid fills card, got " + win.grid.width)
        verify(win.grid.height > 60, "grid has two rows of tiles, got " + win.grid.height)
    }
}
