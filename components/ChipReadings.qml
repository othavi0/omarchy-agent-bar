import QtQuick
import qs.Commons

// Ordered chip readings: each entry draws an optional rounded-square badge
// (`w` or `5`) in front of its percentage text.
Row {
  id: root

  property var readings: []
  property color foreground: Color.foreground
  property string fontFamily: Style.font.family

  spacing: Style.spacing.md

  Repeater {
    model: root.readings

    Row {
      required property var modelData
      spacing: Style.spacing.xs
      anchors.verticalCenter: parent.verticalCenter

      ChipBadge {
        visible: String(modelData.badge || "").length > 0
        text: String(modelData.badge || "")
        foreground: root.foreground
        fontFamily: root.fontFamily
        anchors.verticalCenter: parent.verticalCenter
      }

      Text {
        text: String(modelData.text || "")
        color: root.foreground
        font.family: root.fontFamily
        font.pixelSize: Style.font.body
        anchors.verticalCenter: parent.verticalCenter
        renderType: Text.NativeRendering
        textFormat: Text.PlainText
        Accessible.ignored: true
      }
    }
  }
}
