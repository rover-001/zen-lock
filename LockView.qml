import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower
import qs.Commons
import qs.Ui

FocusScope {
  id: root

  property string backgroundPath: ""
  property int backgroundVersion: 0
  property bool blurWallpaper: true
  property real darkenAmount: 0.35
  property string avatarPath: ""
  property string displayName: ""
  property bool fingerprintConfigured: false
  property bool authenticatingPassword: false
  property string failureMessage: ""
  property int failedAttempts: 0
  property bool inputEnabled: false
  property bool loadBackground: false
  property bool blanked: false
  property string passwordText: ""
  property bool showPassword: false
  property bool passwordVisible: false
  property bool hibernateAvailable: false

  readonly property var batteryDevice: UPower.displayDevice
  readonly property bool batteryAvailable: !!(batteryDevice && batteryDevice.isPresent)
  readonly property int batteryPercent: batteryAvailable ? Math.round((batteryDevice.percentage || 0) * 100) : 0
  readonly property bool batteryCharging: batteryAvailable && !UPower.onBattery
  readonly property var avatarCandidates: (function() {
    var list = []
    if (root.avatarPath.length > 0) list.push("file://" + root.avatarPath.split("/").map(encodeURIComponent).join("/"))
    list.push("file:///var/lib/AccountsService/icons/" + (Quickshell.env("USER") || ""))
    list.push("file://" + (Quickshell.env("HOME") || "") + "/.face")
    list.push("file://" + (Quickshell.env("HOME") || "") + "/.face.icon")
    return list
  })()
  property int avatarIndex: 0
  property bool avatarLoaded: false
  readonly property string avatarSource: avatarIndex < avatarCandidates.length
    ? avatarCandidates[avatarIndex] : ""

  signal submitPassword(string password)
  signal passwordTextEdited(string password)
  signal clearFailureRequested()
  signal wakeRequested()

  property string timeText: Qt.formatDateTime(new Date(), "HH:mm")
  property string dateText: Qt.formatDateTime(new Date(), "dddd, MMMM d")

  focus: inputEnabled
  onInputEnabledChanged: if (inputEnabled) forceActiveFocus()

  function fileUrl(path) {
    if (!path) return ""
    var encoded = String(path).split("/").map(encodeURIComponent).join("/")
    return "file://" + encoded + "?v=" + backgroundVersion
  }

  Timer {
    interval: 1000
    repeat: true
    running: true
    triggeredOnStart: true
    onTriggered: {
      root.timeText = Qt.formatDateTime(new Date(), "HH:mm")
      root.dateText = Qt.formatDateTime(new Date(), "dddd, MMMM d")
    }
  }

  Process {
    id: hibernateCheck
    command: ["busctl", "call", "org.freedesktop.login1", "/org/freedesktop/login1", "org.freedesktop.login1.Manager", "CanHibernate"]
    running: true
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: root.hibernateAvailable = String(text || "").includes("\"yes\"")
    }
  }

  Keys.onPressed: event => {
    root.wakeRequested()
    if (event.key === Qt.Key_Space && !root.passwordVisible) {
      root.passwordVisible = true
      event.accepted = true
    } else if (event.key === Qt.Key_Escape) {
      root.passwordTextEdited("")
      root.clearFailureRequested()
      root.passwordVisible = false
      event.accepted = true
    } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
      if (!root.passwordVisible) {
        root.passwordVisible = true
        root.forceActiveFocus()
      } else {
        root.submitPassword(root.passwordText)
      }
      event.accepted = true
    }
  }

  Image {
    id: wallpaper
    anchors.fill: parent
    source: root.loadBackground ? root.fileUrl(root.backgroundPath) : ""
    fillMode: Image.PreserveAspectCrop
    asynchronous: true
    cache: false
    smooth: true
    visible: false
  }

  MultiEffect {
    anchors.fill: parent
    source: wallpaper
    blurEnabled: root.loadBackground && root.blurWallpaper && wallpaper.status === Image.Ready
    blur: 1.0
    blurMax: 96
    blurMultiplier: 1.0
    saturation: -0.08
  }

  Rectangle {
    anchors.fill: parent
    color: "#000000"
    opacity: root.darkenAmount
  }

  Rectangle {
    anchors.fill: parent
    gradient: Gradient {
      GradientStop { position: 0.0; color: Qt.rgba(0, 0, 0, 0.0) }
      GradientStop { position: 0.55; color: Qt.rgba(0, 0, 0, 0.0) }
      GradientStop { position: 1.0; color: Qt.rgba(0, 0, 0, 0.25) }
    }
  }

  MouseArea {
    id: lockSurfaceInput
    anchors.fill: parent
    acceptedButtons: Qt.LeftButton
    hoverEnabled: true
    cursorShape: root.blanked ? Qt.BlankCursor : Qt.ArrowCursor
    onPressed: {
      root.wakeRequested()
      root.passwordVisible = true
      root.forceActiveFocus()
    }
    onPositionChanged: {
      if (root.blanked) root.wakeRequested()
    }
  }

  Column {
    anchors.top: parent.top
    anchors.topMargin: Math.max(64, parent.height * 0.09)
    anchors.horizontalCenter: parent.horizontalCenter
    spacing: 2

    Text {
      anchors.horizontalCenter: parent.horizontalCenter
      text: root.dateText
      color: "#a0ffffff"
      font.family: Style.font.family
      font.pixelSize: 15
    }

    Text {
      anchors.horizontalCenter: parent.horizontalCenter
      text: root.timeText
      color: "#f5ffffff"
      font.family: Style.font.family
      font.pixelSize: Math.min(104, Math.max(68, root.height * 0.12))
      font.weight: Font.Light
    }
  }

  Column {
    anchors.centerIn: parent
    anchors.verticalCenterOffset: Math.max(28, parent.height * 0.05)
    width: Math.min(320, parent.width - 64)
    spacing: 12

    Item {
      anchors.horizontalCenter: parent.horizontalCenter
      width: 104
      height: 104

      Item {
        id: avatarLayer
        anchors.fill: parent
        anchors.margins: 1
        layer.enabled: true
        layer.smooth: true
        layer.effect: MultiEffect {
          maskEnabled: true
          maskSource: avatarMask
          maskThresholdMin: 0.5
          maskSpreadAtMin: 0.15
        }

        Image {
          id: avatarImage
          anchors.fill: parent
          source: root.avatarSource
          fillMode: Image.PreserveAspectCrop
          asynchronous: true
          smooth: true
          visible: root.avatarLoaded
          onStatusChanged: {
            if (status === Image.Ready) {
              root.avatarLoaded = true
            } else if (status === Image.Error || status === Image.Null) {
              root.avatarLoaded = false
              if (root.avatarIndex + 1 < root.avatarCandidates.length)
                root.avatarIndex += 1
            }
          }
          onSourceChanged: root.avatarLoaded = false
        }

        Item {
          id: avatarMask
          anchors.fill: parent
          visible: false
          layer.enabled: true

          Rectangle {
            anchors.fill: parent
            radius: width / 2
            color: "white"
          }
        }
      }

      Rectangle {
        anchors.fill: parent
        radius: width / 2
        color: "transparent"
        border.width: 1.5
        border.color: "#38ffffff"
      }

      Text {
        anchors.centerIn: parent
        text: "󰀄"
        color: "#e0ffffff"
        font.family: Style.font.family
        font.pixelSize: 42
        visible: !root.avatarLoaded
      }
    }

    Text {
      anchors.horizontalCenter: parent.horizontalCenter
      text: root.displayName.length > 0 ? root.displayName : (Quickshell.env("USER") || "")
      color: "#e0ffffff"
      font.family: Style.font.family
      font.pixelSize: 16
    }

    Text {
      anchors.horizontalCenter: parent.horizontalCenter
      visible: !root.passwordVisible
      text: root.fingerprintConfigured ? "Click or press Space · fingerprint ready" : "Click or press Space"
      color: "#80ffffff"
      font.family: Style.font.family
      font.pixelSize: 13
    }

    Rectangle {
      id: passwordCard
      anchors.horizontalCenter: parent.horizontalCenter
      width: Math.min(236, parent.width)
      height: 36
      visible: root.inputEnabled && root.passwordVisible
      radius: height / 2
      color: "#70000000"
      border.width: 1
      border.color: root.failureMessage.length > 0 ? "#b8ff7770" : "#38ffffff"

      TextInput {
        id: passwordInput
        anchors.left: parent.left
        anchors.leftMargin: 16
        anchors.right: submitLabel.left
        anchors.rightMargin: 8
        anchors.verticalCenter: parent.verticalCenter
        height: parent.height
        verticalAlignment: TextInput.AlignVCenter
        // Keep long passwords inside the pill: clip to the field and scroll
        // with the cursor instead of drawing over the border and arrow.
        clip: true
        autoScroll: true
        color: "#f5ffffff"
        font.family: Style.font.family
        font.pixelSize: 13
        echoMode: root.showPassword ? TextInput.Normal : TextInput.Password
        passwordCharacter: "•"
        text: root.passwordText
        enabled: root.inputEnabled && !root.authenticatingPassword
        focus: root.inputEnabled && root.passwordVisible
        activeFocusOnPress: false
        inputMethodHints: Qt.ImhSensitiveData | Qt.ImhNoPredictiveText
        onTextChanged: {
          if (root.passwordText !== text) root.passwordTextEdited(text)
        }
        onAccepted: root.submitPassword(text)
        Keys.onPressed: root.wakeRequested()
      }

      Text {
        id: submitLabel
        anchors.right: parent.right
        anchors.rightMargin: 14
        anchors.verticalCenter: parent.verticalCenter
        text: root.authenticatingPassword ? "…" : "󰜴"
        color: "#eaffffff"
        font.family: Style.font.family
        font.pixelSize: 19
        MouseArea {
          anchors.fill: parent
          anchors.margins: -8
          enabled: root.inputEnabled && !root.authenticatingPassword
          onClicked: root.submitPassword(root.passwordText)
        }
      }

      Text {
        anchors.left: parent.left
        anchors.leftMargin: 16
        anchors.verticalCenter: parent.verticalCenter
        visible: passwordInput.text.length === 0 && root.failureMessage.length === 0
        text: "Enter Password"
        color: "#70ffffff"
        font.family: Style.font.family
        font.pixelSize: 13
      }
    }

    Text {
      anchors.horizontalCenter: parent.horizontalCenter
      visible: root.failureMessage.length > 0
      text: root.failureMessage
      color: "#e8aaa0"
      font.family: Style.font.family
      font.pixelSize: 12
    }
  }

  Row {
    anchors.left: parent.left
    anchors.bottom: parent.bottom
    anchors.leftMargin: Math.max(28, parent.width * 0.03)
    anchors.bottomMargin: Math.max(22, parent.height * 0.04)
    spacing: 8

    LockCornerButton {
      visible: root.batteryAvailable
      icon: root.batteryCharging ? "󰂄" : "󰁹"
      label: root.batteryPercent + "%"
      showLabel: true
    }

    LockCornerButton {
      visible: root.fingerprintConfigured
      icon: "󰈷"
      label: "Fingerprint"
      showLabel: false
    }

    LockCornerButton {
      icon: "󰄀"
      tooltip: "Screenshot"
      onClicked: Quickshell.execDetached(["omarchy-capture-screenshot", "fullscreen", "save"])
    }
  }

  Row {
    anchors.right: parent.right
    anchors.bottom: parent.bottom
    anchors.rightMargin: Math.max(28, parent.width * 0.03)
    anchors.bottomMargin: Math.max(22, parent.height * 0.04)
    spacing: 6

    LockCornerButton {
      icon: "󰒲"
      tooltip: "Sleep"
      onClicked: Quickshell.execDetached(["omarchy-system-sleep-lock"])
    }

    LockCornerButton {
      visible: root.hibernateAvailable
      icon: "󰤄"
      tooltip: "Hibernate"
      onClicked: Quickshell.execDetached(["busctl", "call", "org.freedesktop.login1", "/org/freedesktop/login1", "org.freedesktop.login1.Manager", "Hibernate", "b", "true"])
    }

    LockCornerButton {
      icon: "󰜉"
      tooltip: "Restart"
      onClicked: Quickshell.execDetached(["omarchy-system-reboot"])
    }

    LockCornerButton {
      icon: "󰐥"
      tooltip: "Shut Down"
      onClicked: Quickshell.execDetached(["omarchy-system-shutdown"])
    }
  }

  component LockCornerButton: Item {
    id: action
    property string icon: ""
    property string label: ""
    property string tooltip: ""
    property bool showLabel: false
    signal clicked()

    implicitWidth: showLabel ? 68 : 36
    implicitHeight: 36

    Rectangle {
      anchors.fill: parent
      radius: height / 2
      color: actionMouse.containsMouse ? "#24ffffff" : "#38000000"
      border.width: 1
      border.color: "#18ffffff"
    }

    Row {
      anchors.centerIn: parent
      spacing: 5

      Text {
        text: action.icon
        color: "#e0ffffff"
        font.family: Style.font.family
        font.pixelSize: 17
        anchors.verticalCenter: parent.verticalCenter
      }

      Text {
        visible: action.showLabel
        text: action.label
        color: "#cfffffff"
        font.family: Style.font.family
        font.pixelSize: 12
        anchors.verticalCenter: parent.verticalCenter
      }
    }

    MouseArea {
      id: actionMouse
      anchors.fill: parent
      hoverEnabled: true
      cursorShape: Qt.PointingHandCursor
      onClicked: action.clicked()
    }

Text {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.top
        anchors.bottomMargin: 8
        visible: actionMouse.containsMouse && !action.showLabel && action.tooltip.length > 0
        text: action.tooltip
        color: "#cfffffff"
        font.family: Style.font.family
        font.pixelSize: 11
      }
  }

  Rectangle {
    anchors.fill: parent
    color: "#000000"
    opacity: root.blanked ? 0.85 : 0
    Behavior on opacity { NumberAnimation { duration: 800; easing.type: Easing.InOutQuad } }
  }
}
