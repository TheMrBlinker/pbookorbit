import QtQuick
import "units.js" as Units

// Row in an options menu for a choice made in a window of its own: label on the left, what's
// chosen now in grey and a chevron on the right. Laid out like a SwitchMenuItem, with a
// black line closing the group above, then a gap and the tap target.
Item {
    id: item
    property alias text: label.text
    property alias value: valueText.text
    signal clicked()

    // Where the radio circles start (their image has a margin)
    readonly property int sideMargin: Units.dp(30)
    readonly property int gap: Units.dp(8)   // between the line and the row

    width: parent ? parent.width : 0
    implicitWidth: label.x + label.implicitWidth + Units.dp(15) + valueText.implicitWidth + chevron.width + Units.dp(15)
    height: gap + Units.dp(42)

    PressableRow {
        id: row
        y: item.gap
        height: parent.height - y
        showSeparator: false
        onClicked: item.clicked()

        StyledText {
            id: label
            x: item.sideMargin
            width: Math.min(implicitWidth, chevron.x - x)
            anchors.verticalCenter: parent.verticalCenter
            color: row.foreground
            size: Units.body
            elide: Text.ElideRight
        }
        // Cut short if the menu can't widen enough for it
        StyledText {
            id: valueText
            objectName: "value"
            anchors.right: chevron.left
            width: Math.max(0, Math.min(implicitWidth, chevron.x - label.x - label.width - Units.dp(15)))
            anchors.verticalCenter: parent.verticalCenter
            color: row.pressed ? "white" : Units.grey("#606060")
            size: Units.body
            elide: Text.ElideRight
        }
        Chevron {
            id: chevron
            anchors.right: parent.right
            anchors.rightMargin: Units.dp(15)
            anchors.verticalCenter: parent.verticalCenter
            inverted: row.pressed
        }
    }
    // Above the row, inset like a MenuHeading's
    Line {
        inset: Units.dp(15)
    }
}
