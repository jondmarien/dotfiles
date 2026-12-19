import QtQuick

// Omarchy's darknet odometer clock (omarchy/plugins/darknet.clock): each digit rolls inside a solid block, cut out
// in the background colour; the hours, minutes and seconds blocks step down in brightness, and a 12-hour clock drops
// the hour's leading zero. Takes the digits and AM/PM from `text`, such as a Clock's "hh:mm:ss AP".
Row {
    id: odometer

    property string text
    property font font
    property color block
    property color ink
    property color textColor
    property real digitHeight: 22

    readonly property string digits: text.replace(/\D/g, "")
    readonly property string meridiem: (text.match(/[AP]M/i) ?? [""])[0]
    readonly property real digitWidth: Math.round(digitHeight * 0.62)

    spacing: 3

    component Digit: Item {
        id: digit

        property int value
        property color block
        property color ink
        property font font
        property bool blank: false

        visible: !blank
        clip: true

        Rectangle {
            anchors.fill: parent
            color: digit.block
        }

        Column {
            y: -digit.value * digit.height
            Behavior on y { NumberAnimation { duration: 280; easing.type: Easing.OutCubic } }

            Repeater {
                model: 10
                Text {
                    required property int index
                    width: digit.width
                    height: digit.height
                    text: String(index)
                    textFormat: Text.PlainText
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    color: digit.ink
                    font: digit.font
                }
            }
        }
    }

    Repeater {
        // One pair a part, kept while the time changes, so the digits roll
        model: Math.ceil(odometer.digits.length / 2)

        delegate: Row {
            id: pair

            required property int index
            readonly property color shade: Qt.darker(odometer.block, [1, 1.2, 1.45][Math.min(index, 2)])

            anchors.verticalCenter: parent?.verticalCenter
            spacing: 1

            Digit {
                width: odometer.digitWidth
                height: odometer.digitHeight
                value: Number(odometer.digits.charAt(pair.index * 2))
                blank: pair.index === 0 && value === 0 && odometer.meridiem !== ""
                block: pair.shade
                ink: odometer.ink
                font.family: odometer.font.family
                font.pixelSize: Math.round(odometer.digitHeight * 0.78)
                font.bold: true
            }

            Digit {
                width: odometer.digitWidth
                height: odometer.digitHeight
                value: Number(odometer.digits.charAt(pair.index * 2 + 1))
                block: pair.shade
                ink: odometer.ink
                font.family: odometer.font.family
                font.pixelSize: Math.round(odometer.digitHeight * 0.78)
                font.bold: true
            }
        }
    }

    Text {
        anchors.verticalCenter: parent.verticalCenter
        visible: odometer.meridiem !== ""
        text: odometer.meridiem
        textFormat: Text.PlainText
        color: odometer.textColor
        opacity: 0.75
        font.family: odometer.font.family
        font.pixelSize: Math.max(9, odometer.font.pixelSize - 2)
        font.bold: true
    }
}
