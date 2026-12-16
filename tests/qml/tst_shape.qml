import QtQuick
import QtTest
import "../../qml"

TestCase {
    name: "Shape"
    when: windowShown

    Window {
        id: win
        width: 300
        height: 300
        visible: true
        color: "#ff00ff"
    }

    Component {
        id: pillComp
        PanelPill {
            width: 120
            height: 32
            label: "Action"
        }
    }

    Component {
        id: sliderComp
        Slider {}
    }

    Component {
        id: stateRowComp
        StateRow {
            message: "Muted"
            actionLabel: "Unmute"
        }
    }

    function test_controls_use_radius_pill() {
        var pill = createTemporaryObject(pillComp, win)
        compare(pill.background.radius, Tokens.radiusPill)

        var slider = createTemporaryObject(sliderComp, win)
        compare(slider.background.children[0].radius, Tokens.radiusPill)

        var row = createTemporaryObject(stateRowComp, win)
        var btn = row.children[1]
        compare(btn.background.radius, Tokens.radiusPill)
    }

    function test_panel_pill_corner_pixel_is_transparent() {
        var pill = createTemporaryObject(pillComp, win)
        waitForRendering(pill.background)
        var img = grabImage(pill.background)
        verify(Qt.colorEqual(img.pixel(0, 0), "#ff00ff"))
        verify(!Qt.colorEqual(img.pixel(60, 16), "#ff00ff"))
    }
}
