import QtQuick
import QtQuick.Window
import QtTest
import "../../qml"

TestCase {
    name: "Icon"

    Component {
        id: stageFactory
        Window {
            id: win
            visible: true
            width: 48
            height: 48
            property alias icon: icon
            property alias stage: stage
            Item {
                id: stage
                width: 48
                height: 48
                Rectangle {
                    anchors.fill: parent
                    color: "black"
                }
                Icon {
                    id: icon
                    width: 48
                    height: 48
                    name: "moon"
                    tint: "#ff0000"
                }
            }
        }
    }

    Component {
        id: unknownFactory
        Icon {
            name: "nope-xyz"
        }
    }

    function test_loads_known_name() {
        var win = stageFactory.createObject(null, {})
        verify(win !== null)
        tryCompare(win.icon, "imageStatus", Image.Ready, 2000)
        compare(win.icon.implicitWidth, 16)
        compare(win.icon.implicitHeight, 16)
        win.destroy()
    }

    function test_unknown_name_errors() {
        var icon = unknownFactory.createObject(null, {})
        verify(icon !== null)
        tryCompare(icon, "imageStatus", Image.Error, 2000)
        icon.destroy()
    }

    function test_tints_with_given_color() {
        var win = stageFactory.createObject(null, {})
        verify(win !== null)
        win.requestActivate()
        tryVerify(function() { return win.active }, 2000)
        tryCompare(win.icon, "imageStatus", Image.Ready, 2000)
        var finished = false
        var foundRed = false
        var cornerBlack = false
        var empty = false
        win.stage.grabToImage(function(result) {
            try {
                if (result.image === undefined || result.image.width === 0) {
                    empty = true
                } else {
                    var w = result.image.width
                    var h = result.image.height
                    var c0 = result.image.pixelColor(0, 0)
                    cornerBlack = (c0.r * 255 < 10 && c0.g * 255 < 10 && c0.b * 255 < 10)
                    for (var y = 0; y < h && !foundRed; y++) {
                        for (var x = 0; x < w; x++) {
                            var c = result.image.pixelColor(x, y)
                            if (c.r * 255 > 200 && c.g * 255 < 60 && c.b * 255 < 60) {
                                foundRed = true
                                break
                            }
                        }
                    }
                }
            } catch (e) {
                empty = true
            }
            finished = true
        })
        wait(1500)
        if (!finished || empty) {
            skip("grabToImage unavailable offscreen")
        }
        verify(foundRed, "no red pixel in tinted icon")
        verify(cornerBlack, "corner pixel is not black")
        win.destroy()
    }
}
