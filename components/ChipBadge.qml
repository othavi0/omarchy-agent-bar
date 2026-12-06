import QtQuick
import qs.Commons
import "Tokens.js" as Tokens

// Slightly rounded square badge (`w` for weekly, `5` for 5-hour) rendered
// ahead of a bar percentage and beside the matching Settings toggle.
Rectangle {
  id: root

  property string text: ""
  property color foreground: Color.foreground
  property string fontFamily: Style.font.family

  readonly property int boxSize: Style.font.body + Style.space(2)

  implicitWidth: Math.max(boxSize, label.implicitWidth + Style.space(4))
  implicitHeight: boxSize
  width: implicitWidth
  height: implicitHeight
  radius: Style.space(3)
  color: Util.alpha(root.foreground, Tokens.BADGE_FILL)
  border.width: Style.spacing.hairline
  border.color: Util.alpha(root.foreground, Tokens.BADGE_BORDER)

  Text {
    id: label
    anchors.centerIn: parent
    text: root.text
    color: root.foreground
    font.family: root.fontFamily
    font.pixelSize: Style.font.caption
    font.bold: true
    renderType: Text.NativeRendering
    textFormat: Text.PlainText
    Accessible.ignored: true
  }
}
