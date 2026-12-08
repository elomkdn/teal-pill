import QtQuick
import QtQuick.Layouts
import QtTest
import "../package/contents/ui/components"

TestCase {
    name: "PanelTitleOverflow"
    visible: true
    when: windowShown
    property real limit: 300
    RowLayout {
        Marquee {
            id: title
            text: "Like A God · The Weeknd"
            font.pixelSize: 14
            Layout.preferredWidth: Math.min(implicitWidth, limit)
            horizontalAlignment: overflows ? Text.AlignLeft : Text.AlignHCenter
            scrolling: visible
        }
    }
    function test_boundary() {
        const label = title.children[0]
        const natural = label.implicitWidth
        limit = Math.ceil(natural) - 1
        tryCompare(title, "width", limit)
        tryVerify(() => label.running && label.x < 0)
        verify(!label.truncated)
        limit = 90
        tryCompare(title, "width", 90)
        verify(label.running && !label.truncated)
        limit = 300
        tryVerify(() => !label.running && !label.truncated)
        compare(label.x, 0)
        compare(label.horizontalAlignment, Text.AlignHCenter)
    }
}
