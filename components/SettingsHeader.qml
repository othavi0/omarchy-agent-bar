import QtQuick
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "Tokens.js" as Tokens

// UX-084: the pinned Settings header. Back returns to the usage view with
// the selection and the draft kept.
Column {
  id: root

  property int innerRadius: 0
  property color foreground: Commons.Color.foreground
  property string fontFamily: Style.font.family

  signal backRequested()

  width: parent ? parent.width : implicitWidth

  function collectFocusTargets() {
    return root.visible ? [backButton] : []
  }

  Rectangle {
    width: parent.width
    height: titleRow.implicitHeight + Style.space(16)
    color: Commons.Color.popups.background
    topLeftRadius: root.innerRadius
    topRightRadius: root.innerRadius

    Row {
      id: titleRow
      x: Style.space(8)
      anchors.verticalCenter: parent.verticalCenter
      spacing: Style.space(8)

      Button {
        id: backButton
        iconText: Tokens.GLYPH_BACK
        focusable: true
        foreground: root.foreground
        fontFamily: root.fontFamily
        Accessible.name: "Back to usage"
        function focusActivate() {
          root.backRequested()
        }
        Accessible.onPressAction: focusActivate()
        onClicked: focusActivate()
      }

      Text {
        anchors.verticalCenter: parent.verticalCenter
        text: "Settings"
        color: root.foreground
        font.family: root.fontFamily
        font.pixelSize: Style.font.subtitle
        font.weight: Font.DemiBold
        textFormat: Text.PlainText
        Accessible.role: Accessible.Heading
        Accessible.name: text
      }
    }
  }

  PanelSeparator {
    objectName: "edgeRule"
    width: parent.width
    foreground: root.foreground
  }
}
