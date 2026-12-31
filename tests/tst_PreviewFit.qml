import QtQuick
import QtTest
import "../qml/js/Schema.js" as Schema
import "../qml/switcher"

TestCase {
    name: "PreviewFit"
    width: 300
    height: 200

    PreviewTexture { id: preview }

    function test_setting() {
        compare(Schema.resolve({}).previewFit, "contain")
        compare(Schema.resolve({previewFit: "invalid"}).previewFit, "contain")
        compare(Schema.resolve({previewFit: "cover"}).previewFit, "cover")
    }

    function test_cover_data() {
        return [
            {tag: "portrait", aspect: 0.5, x: 0, w: 300, h: 600},
            {tag: "wide", aspect: 2, x: -50, w: 400, h: 200},
            {tag: "matching", aspect: 1.5, x: 0, w: 300, h: 200}
        ]
    }

    function test_cover(data) {
        preview.aspect = data.aspect
        preview.cover = true
        compare(preview.x, data.x)
        compare(preview.y, 0)
        compare(preview.width, data.w)
        compare(preview.height, data.h)
        preview.cover = false
        compare(preview.x, 0)
        compare(preview.y, 0)
        compare(preview.width, width)
        compare(preview.height, height)
    }
}
