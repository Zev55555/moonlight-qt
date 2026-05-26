import QtQuick 2.9
import QtQuick.Controls 2.2
import QtQuick.Layouts 1.3

Item {
    id: coupleCastLanding
    objectName: "CoupleCast Viewer"
    focus: true

    Rectangle {
        anchors.fill: parent
        color: "#202124"
    }

    ColumnLayout {
        width: Math.min(parent.width - 80, 520)
        anchors.centerIn: parent
        spacing: 18

        Label {
            text: "CoupleCast Viewer"
            font.pointSize: 34
            font.bold: true
            horizontalAlignment: Text.AlignHCenter
            Layout.fillWidth: true
        }

        TextField {
            id: pairCodeField
            placeholderText: "Pair Code"
            maximumLength: 6
            font.pointSize: 20
            horizontalAlignment: Text.AlignHCenter
            Layout.fillWidth: true
            focus: true

            Keys.onReturnPressed: connectButton.clicked()
            Keys.onEnterPressed: connectButton.clicked()
        }

        Button {
            id: connectButton
            text: "Connect"
            Layout.fillWidth: true

            onClicked: {
                statusLabel.text = "Pairing flow will be implemented in B3."
            }
        }

        Label {
            id: statusLabel
            text: "Product 2.0 B2 shell only; pairing not connected yet"
            wrapMode: Text.Wrap
            horizontalAlignment: Text.AlignHCenter
            Layout.fillWidth: true
        }

        Button {
            id: originalUiButton
            text: "Open original Moonlight UI"
            Layout.fillWidth: true

            onClicked: {
                stackView.push("qrc:/gui/PcView.qml")
            }
        }
    }
}
