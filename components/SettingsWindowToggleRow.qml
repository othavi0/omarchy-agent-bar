import QtQuick
import QtQuick.Layouts
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "Tokens.js" as Tokens

// Compact toggle row for one bar-chip window (`w` weekly or `5` 5-hour).
RowLayout {
  id: root

  property string badgeText: ""
  property string label: ""
  property string accessibleName: ""
  property string toggleObjectName: ""
  property bool checked: true
  property bool locked: false
  property color foreground: Commons.Color.foreground
  property string fontFamily: Style.font.family

  readonly property alias switchControl: toggle

  signal toggled()

  spacing: Style.space(8)

  ChipBadge {
    Layout.alignment: Qt.AlignVCenter
    text: root.badgeText
    foreground: root.checked
        ? root.foreground
        : Util.alpha(root.foreground, Tokens.TEXT_TERTIARY)
    fontFamily: root.fontFamily
  }

  Text {
    Layout.fillWidth: true
    Layout.alignment: Qt.AlignVCenter
    text: root.label
    color: root.checked
        ? root.foreground
        : Util.alpha(root.foreground, Tokens.TEXT_TERTIARY)
    font.family: root.fontFamily
    font.pixelSize: Style.font.body
    textFormat: Text.PlainText
  }

  // The host switch has no focus handling of its own; this row supplies
  // the Tab stop, keys, and cursor ring, matching SettingsProviderRow.
  ToggleSwitch {
    id: toggle
    objectName: root.toggleObjectName
    Layout.alignment: Qt.AlignVCenter
    checked: root.checked
    interactive: !root.locked
    hasCursor: activeFocus
    activeFocusOnTab: !root.locked
    foreground: root.foreground
    function focusActivate() {
      if (!root.locked)
        root.toggled()
    }
    onToggled: focusActivate()
    Keys.onSpacePressed: focusActivate()
    Keys.onReturnPressed: focusActivate()
    Keys.onEnterPressed: focusActivate()
    Accessible.role: Accessible.CheckBox
    Accessible.name: root.accessibleName
    Accessible.checked: root.checked
    Accessible.onPressAction: focusActivate()
    Accessible.onToggleAction: focusActivate()
  }
}
