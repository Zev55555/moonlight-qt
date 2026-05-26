import QtQuick 2.9
import QtQuick.Controls 2.2
import QtQuick.Layouts 1.3

Item {
    id: coupleCastLanding
    objectName: "CoupleCast Viewer"
    focus: true
    property string pairingServerUrl: "http://127.0.0.1:8787"
    property string hostNodeName: ""
    property string hostPeerAddress: ""
    property string hostPolicy: ""

    function normalizePairCode(value) {
        return value.replace(/\s/g, "")
    }

    function resetHostMetadata() {
        hostNodeName = ""
        hostPeerAddress = ""
        hostPolicy = ""
        metadataLabel.text = ""
    }

    function setStatus(value) {
        statusLabel.text = value
    }

    function setHostMetadata(metadata) {
        hostNodeName = metadata.host_node_name || ""
        hostPeerAddress = metadata.host_peer_address || ""
        hostPolicy = metadata.supported_connection_policy || ""
        metadataLabel.text = "host_node_name: " + hostNodeName + "\n" +
                             "host_peer_address: " + hostPeerAddress + "\n" +
                             "supported_connection_policy: " + hostPolicy
    }

    function describeRoom(data) {
        var state = data.state || "unknown"
        if (state === "ready") {
            setStatus("Room ready. Host metadata received.")
        }
        else if (state === "host_registered") {
            setStatus("Host registered. Host metadata received.")
        }
        else if (state === "created") {
            setStatus("Room found. Waiting for Host metadata.")
        }
        else if (state === "viewer_joined") {
            setStatus("Viewer joined. Waiting for Host readiness.")
        }
        else {
            setStatus("Room state: " + state)
        }

        if (data.host_metadata) {
            setHostMetadata(data.host_metadata)
        }
        else {
            resetHostMetadata()
        }
    }

    function describeError(status, body) {
        var code = body && body.error ? body.error : ""
        if (status === 404 || code === "room_not_found") {
            setStatus("Room not found.")
        }
        else if (status === 400 || code === "invalid_room_code") {
            setStatus("Invalid pair code.")
        }
        else if (status === 410 || code === "room_expired" || code === "room_closed") {
            setStatus("Room is no longer available.")
        }
        else {
            setStatus("Network/server error.")
        }
        resetHostMetadata()
    }

    function queryPairingServer() {
        var code = normalizePairCode(pairCodeField.text)
        resetHostMetadata()

        if (code.length === 0) {
            setStatus("Enter a 6-digit pair code.")
            return
        }
        if (!/^\d{6}$/.test(code)) {
            setStatus("Invalid pair code.")
            return
        }

        setStatus("Connecting to Pairing Server...")

        var request = new XMLHttpRequest()
        request.onreadystatechange = function() {
            if (request.readyState !== XMLHttpRequest.DONE) {
                return
            }

            var body = null
            if (request.responseText && request.responseText.length > 0) {
                try {
                    body = JSON.parse(request.responseText)
                }
                catch (error) {
                    setStatus("Network/server error.")
                    resetHostMetadata()
                    return
                }
            }

            if (request.status === 200 && body !== null) {
                describeRoom(body)
            }
            else if (request.status === 0) {
                setStatus("Network/server error.")
                resetHostMetadata()
            }
            else {
                describeError(request.status, body)
            }
        }
        request.open("GET", pairingServerUrl + "/rooms/" + encodeURIComponent(code))
        request.send()
    }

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
                queryPairingServer()
            }
        }

        Label {
            id: statusLabel
            text: "Product 2.0 B3 shell only; host entry and Desktop launch are not connected yet"
            wrapMode: Text.Wrap
            horizontalAlignment: Text.AlignHCenter
            Layout.fillWidth: true
        }

        Label {
            id: metadataLabel
            text: ""
            visible: text.length > 0
            wrapMode: Text.WrapAnywhere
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
