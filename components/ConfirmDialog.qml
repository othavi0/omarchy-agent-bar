import QtQuick
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "Tokens.js" as Tokens

Item {
  id: root

  property bool opened: false
  property string title: ""
  property string message: ""
  property string cancelText: "Cancel"
  property string confirmText: "Confirm"
  property bool destructive: false
  property bool confirmEnabled: true
  // A choice dialog acts through its own extra content and offers only Cancel.
  property bool confirmVisible: true
  property color foreground: Commons.Color.foreground
  property string fontFamily: Style.font.family

  default property alias extraContent: extraCol.data
  readonly property alias cancelControl: cancelButton
  readonly property string focusShape: [extraCol.children.length, confirmVisible, confirmEnabled].join("|")

  signal canceled()
  signal confirmed()

  // Full-screen dim layer behind the card. The host already exposes this
  // exact surface — Color.menu.scrim composes the theme's background at a
  // fixed alpha, so it dims regardless of whether foreground is light or
  // dark. A foreground-based wash would invert on light-foreground themes.
  readonly property color scrimColor: Commons.Color.menu.scrim

  anchors.fill: parent
  visible: opened
  z: 100
  Accessible.role: Accessible.Dialog
  Accessible.name: root.title
  Accessible.description: root.message

  function collectFocusTargets() {
    var targets = [cancelButton]
    for (var i = 0; i < extraCol.children.length; i++) {
      var item = extraCol.children[i]
      if (item.focusable || typeof item.clicked === "function")
        targets.push(item)
    }
    if (confirmButton.visible)
      targets.push(confirmButton)
    return targets
  }

  Rectangle {
    anchors.fill: parent
    color: root.scrimColor
    MouseArea {
      anchors.fill: parent
      onClicked: root.canceled()
    }
  }

  Rectangle {
    id: card
    anchors.centerIn: parent
    width: Math.max(0, Math.min(parent.width - Style.space(32), Style.space(380)))
    height: col.implicitHeight + Style.space(28)
    radius: Math.max(Style.cornerRadius, Style.space(12))
    color: Commons.Color.popups.background
    border.width: Style.spacing.hairline
    border.color: root.destructive
        ? Util.alpha(Commons.Color.urgent, Tokens.URGENT_RULE)
        : Style.normalBorderColor

    MouseArea {
      anchors.fill: parent
      onClicked: {}
    }

    Column {
      id: col
      anchors.left: parent.left
      anchors.right: parent.right
      anchors.top: parent.top
      anchors.margins: Style.space(14)
      spacing: Style.space(10)

      Text {
        width: parent.width
        visible: root.title.length > 0
        text: root.title
        color: root.foreground
        font.family: root.fontFamily
        font.pixelSize: Style.font.subtitle
        font.bold: true
        wrapMode: Text.WordWrap
        textFormat: Text.PlainText
      }

      Text {
        width: parent.width
        visible: root.message.length > 0
        text: root.message
        color: Util.alpha(root.foreground, Tokens.TEXT_SECONDARY)
        font.family: root.fontFamily
        font.pixelSize: Style.font.caption
        wrapMode: Text.WordWrap
        textFormat: Text.PlainText
      }

      Column {
        id: extraCol
        width: parent.width
        spacing: Style.space(6)
      }

      Row {
        anchors.right: parent.right
        spacing: Style.space(8)

        Button {
          id: cancelButton
          text: root.cancelText
          bordered: true
          focusable: true
          foreground: root.foreground
          fontFamily: root.fontFamily
          Accessible.name: root.cancelText
          onClicked: root.canceled()
        }

        Button {
          id: confirmButton
          visible: root.confirmVisible
          text: root.confirmText
          bordered: true
          focusable: true
          selected: !root.destructive
          enabled: root.confirmEnabled
          foreground: root.destructive ? Commons.Color.urgent : root.foreground
          fontFamily: root.fontFamily
          Accessible.name: root.confirmText
          onClicked: root.confirmed()
        }
      }
    }
  }
}
