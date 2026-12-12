import QtQuick
import "units.js" as Units

// Chooses the language a list is filtered to, opened from the filter menu: a window over
// the faded page with a radio button per language. It's as tall as its languages need, up
// to most of the screen, and then scrolls, with the lists' scrollbar and page buttons.
// Choosing one, Cancel or a tap outside closes it.
Item {
    id: dialog
    // The query whose languageOptions are offered, and which takes the choice
    property ListQuery query: null
    readonly property var options: query ? query.languageOptions : []
    readonly property alias pageButtons: pageButtons

    visible: false

    // With the chosen language in view
    function open() {
        visible = true
        rows.forceLayout()
        rows.positionViewAtIndex(Math.max(0, options.findIndex(isChosen)), ListView.Contain)
    }
    function close() {
        visible = false
    }
    // Every language has no values
    function isChosen(option) {
        return option.values.length === 0 ? query.languageName === "" : option.name === query.languageName
    }

    Fade {
        anchors.fill: parent
        onTapped: dialog.close()
    }

    Panel {
        id: panel
        objectName: "languagePanel"
        anchors.centerIn: parent
        width: parent.width - 2 * Units.dp(42)
        height: heading.height + rows.height + cancel.height + 2 * border.width

        // Taps between the rows don't reach the fade
        MouseArea {
            anchors.fill: parent
        }

        Item {
            id: content
            x: panel.border.width
            y: panel.border.width
            width: panel.width - 2 * x
            height: panel.height - 2 * y

            MenuHeading {
                id: heading
                text: qsTr("Language")
            }
            ListView {
                id: rows
                objectName: "languageList"
                readonly property int rowHeight: Units.dp(50)
                readonly property int needed: dialog.options.length * rowHeight
                // Whole rows only
                readonly property int available: Math.floor((dialog.height - 2 * Units.dp(60) - heading.height
                                                             - cancel.height) / rowHeight) * rowHeight
                anchors.top: heading.bottom
                width: parent.width
                height: Math.max(rowHeight, Math.min(needed, available))
                clip: true
                // No bounce at the ends; on e-ink that's just extra redraws
                boundsBehavior: Flickable.StopAtBounds
                model: dialog.options
                // Lets the last language scroll clear of the page buttons
                footer: Item {
                    width: 1
                    height: rows.needed > rows.available ? pageButtons.height : 0
                }
                delegate: OptionMenuItem {
                    required property var modelData
                    required property int index
                    objectName: "language " + modelData.name
                    width: rows.width
                    text: modelData.name
                    checked: dialog.isChosen(modelData)
                    showSeparator: index < dialog.options.length - 1
                    onClicked: {
                        // Closed first: choosing can change the options, and so this row
                        const query = dialog.query
                        dialog.close()
                        query.chooseLanguage(modelData.name, modelData.values)
                    }
                }
            }
            ListScrollbar {
                list: rows
                bottomInset: pageButtons.height
            }
            PageButtons {
                id: pageButtons
                list: rows
                anchors.bottom: rows.bottom
            }
            PressableRow {
                id: cancel
                objectName: "cancelLanguage"
                anchors.bottom: parent.bottom
                height: Units.dp(54)
                radius: panel.radius - panel.border.width
                showSeparator: false
                onClicked: dialog.close()

                StyledText {
                    anchors.centerIn: parent
                    text: qsTr("Cancel")
                    color: cancel.foreground
                    size: Units.body
                    font.capitalization: Font.AllUppercase
                }
            }
            Line {
                y: cancel.y
                color: "#7f7f7f"
            }
        }
    }
}
