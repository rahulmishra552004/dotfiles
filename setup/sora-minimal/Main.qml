import QtQuick 2.15

Rectangle {
    id: root
    color: "#050611"
    property bool busy: false
    property string errorText: ""
    property int session: Math.max(0, sessionModel.lastIndex)
    readonly property string face: "IosevkaTerm Nerd Font Mono"
    readonly property color blue: "#aac6ef"
    readonly property real inset: Math.min(width * 0.06, 112)

    Image {
        anchors.fill: parent
        source: "sora.png"
        fillMode: Image.PreserveAspectCrop
    }
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.50; color: "transparent" }
            GradientStop { position: 1; color: "#e0040510" }
        }
    }
    component Label: Text {
        font.family: root.face
        font.pointSize: 11
        color: root.blue
    }
    component Link: Label {
        signal activated()
        color: mouse.containsMouse || activeFocus ? "white" : "#b2bdd8"
        activeFocusOnTab: visible
        Keys.onReturnPressed: activated()
        Keys.onSpacePressed: activated()
        MouseArea {
            id: mouse
            anchors.fill: parent
            anchors.margins: -6
            cursorShape: Qt.PointingHandCursor
            hoverEnabled: true
            onClicked: parent.activated()
        }
    }
    function submit() {
        if (busy || !user.text) return
        busy = true
        errorText = ""
        sddm.login(user.text, password.text, session)
    }
    Connections {
        target: sddm
        function onLoginFailed() {
            root.busy = false
            password.clear()
            root.errorText = "login failed · try again"
            password.forceActiveFocus()
        }
    }
    Column {
        anchors.left: parent.left
        anchors.leftMargin: root.inset
        anchors.bottom: parent.bottom
        anchors.bottomMargin: heightMargin
        property real heightMargin: root.height * 0.115
        spacing: 9
        width: Math.min(258, root.width * 0.65)
        TextInput {
            id: user
            focus: !userModel.lastUser
            width: parent.width
            text: userModel.lastUser || ""
            font.family: root.face
            font.pointSize: 14
            color: root.blue
            clip: true
            readOnly: root.busy
            selectByMouse: true
            onAccepted: password.forceActiveFocus()
            Label { visible: !user.text; text: "username"; anchors.verticalCenter: parent.verticalCenter }
        }
        TextInput {
            id: password
            width: parent.width
            focus: !!userModel.lastUser
            clip: true
            font.family: root.face
            font.pointSize: 14
            color: "#f2f5ff"
            echoMode: TextInput.Password
            readOnly: root.busy
            onAccepted: root.submit()
            onTextEdited: root.errorText = ""
            Keys.onEscapePressed: clear()
            Label {
                anchors.left: parent.left
                anchors.leftMargin: 4
                anchors.verticalCenter: parent.verticalCenter
                visible: !password.text
                text: "password"
                color: "#acb6d0"
            }
        }
        Rectangle { width: parent.width; height: 1; color: password.activeFocus ? root.blue : "#505979" }
        Label {
            height: 19
            color: root.errorText ? "#ffabb8" : root.blue
            text: root.busy ? "signing in…" : root.errorText
        }
    }
    Row {
        anchors.left: parent.left
        anchors.leftMargin: root.inset
        anchors.bottom: parent.bottom
        anchors.bottomMargin: parent.height * 0.045
        Repeater {
            id: sessions
            model: sessionModel
            delegate: Link {
                visible: index === root.session
                text: model.name
                onActivated: {
                    if (!root.busy && sessions.count) root.session = (root.session + 1) % sessions.count
                    password.forceActiveFocus()
                }
            }
        }
    }
    Row {
        anchors.right: parent.right
        anchors.rightMargin: root.inset
        anchors.bottom: parent.bottom
        anchors.bottomMargin: parent.height * 0.045
        spacing: 24
        Link { visible: sddm.canReboot; text: "restart"; onActivated: sddm.reboot() }
        Link { visible: sddm.canPowerOff; text: "shut down"; onActivated: sddm.powerOff() }
    }
}
