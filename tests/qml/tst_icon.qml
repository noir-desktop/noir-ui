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

    Component {
        id: samplingFactory
        Row {
            property alias masked: maskedTile
            property alias reference: referenceTile
            property alias renderedIcon: smallIcon
            property alias referenceImage: svg
            Rectangle {
                id: maskedTile
                width: 16
                height: 16
                color: "black"
                Icon {
                    id: smallIcon
                    anchors.fill: parent
                    name: "wifi"
                    tint: "white"
                }
            }
            Rectangle {
                id: referenceTile
                width: 16
                height: 16
                color: "white"
                Image {
                    id: svg
                    anchors.fill: parent
                    source: "../../qml/icons/wifi.svg"
                    sourceSize.width: width
                    sourceSize.height: height
                }
            }
        }
    }

    function test_small_icon_preserves_svg_antialiasing() {
        if (stage.GraphicsInfo.api === GraphicsInfo.Software)
            skip("OpacityMask requires a Qt Quick backend with shader support")

        const sample = createTemporaryObject(samplingFactory, stage)
        verify(sample !== null)
        tryCompare(sample.renderedIcon, "imageStatus", Image.Ready)
        tryCompare(sample.referenceImage, "status", Image.Ready)
        verify(waitForRendering(sample))
        const masked = grabImage(sample.masked)
        const reference = grabImage(sample.reference)
        compare(masked.width, reference.width)
        compare(masked.height, reference.height)

        let totalError = 0
        for (let y = 0; y < masked.height; ++y) {
            for (let x = 0; x < masked.width; ++x) {
                totalError += Math.abs(masked.red(x, y) - (255 - reference.red(x, y)))
            }
        }
        const meanError = totalError / (masked.width * masked.height)
        verify(meanError <= 3, "SVG alpha coverage differs from native raster: " + meanError)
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
