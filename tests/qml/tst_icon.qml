import QtQuick
import QtTest
import "../../qml"

TestCase {
    name: "Icon"
    when: windowShown
    visible: true
    width: 48
    height: 48

    Rectangle {
        id: stage
        anchors.fill: parent
        color: "black"

        Icon {
            id: icon
            anchors.fill: parent
            name: "moon"
            tint: "#ff0000"
        }
    }

    Component {
        id: unknownFactory
        Icon {
            name: "nope-xyz"
        }
    }

    function test_loads_known_name() {
        tryCompare(icon, "imageStatus", Image.Ready)
        compare(icon.implicitWidth, 16)
        compare(icon.implicitHeight, 16)
    }

    function test_unknown_name_errors() {
        ignoreWarning("noir-ui: icon nope-xyz not found")
        const unknown = createTemporaryObject(unknownFactory, stage)
        verify(unknown !== null)
        tryCompare(unknown, "imageStatus", Image.Error)
    }

    function test_tints_with_given_color() {
        if (stage.GraphicsInfo.api === GraphicsInfo.Software)
            skip("OpacityMask requires a Qt Quick backend with shader support")

        tryCompare(icon, "imageStatus", Image.Ready)
        verify(waitForRendering(stage))
        const frame = grabImage(stage)
        verify(frame.width > 0 && frame.height > 0, "empty stage capture")
        compare(frame.pixel(0, 0), Qt.rgba(0, 0, 0, 1))

        let foundRed = false
        for (let y = 0; y < frame.height && !foundRed; ++y) {
            for (let x = 0; x < frame.width && !foundRed; ++x) {
                foundRed = frame.red(x, y) > 200 &&
                           frame.green(x, y) < 60 &&
                           frame.blue(x, y) < 60
            }
        }
        verify(foundRed, "no red pixel in tinted icon")
    }
}
