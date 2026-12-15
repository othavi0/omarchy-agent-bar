import QtQuick
import QtQuick.Layouts
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "Tokens.js" as Tokens

// UX-084: a full-width row with its own inset and a rule to the popup edge.
// detailText carries the status, or the plan when there is none, so the
// plan prints once.
Item {
  id: root
  objectName: "settingsProviderRow"

  property string providerId: ""
  property string displayName: ""
  property string detailText: ""
  property bool shownOnBar: true
  property bool locked: false
  property bool movable: true
  property bool canMoveUp: true
  property bool canMoveDown: true
  property color foreground: Commons.Color.foreground
  property string fontFamily: Style.font.family

  signal enableToggled()
  signal moveUp()
  signal moveDown()

  readonly property int bodyHeight: Style.space(40)

  width: parent ? parent.width : implicitWidth
  implicitHeight: root.bodyHeight + rule.height
  height: implicitHeight

  function collectFocusTargets() {
    return root.movable ? [enableSwitch, upButton, downButton] : [enableSwitch]
  }

  function focusTarget(control) {
    if (control === "up")
      return upButton
    if (control === "down")
      return downButton
    return enableSwitch
  }

  RowLayout {
    id: controls
    readonly property bool compact: root.width < Style.space(280)
    x: compact ? Style.space(6) : Style.spacing.popupPadding
    width: root.width - x * 2
    height: root.bodyHeight
    spacing: Style.space(compact ? 3 : 8)

    ProviderIcon {
      Layout.alignment: Qt.AlignVCenter
      providerId: root.providerId
      size: Style.font.iconLarge
      dimmed: !root.shownOnBar
      foreground: root.foreground
    }

    Text {
      Layout.alignment: Qt.AlignVCenter
      Layout.fillWidth: controls.compact
      Layout.minimumWidth: 0
      text: root.displayName
      color: root.shownOnBar ? root.foreground : Util.alpha(root.foreground, Tokens.TEXT_SECONDARY)
      font.family: root.fontFamily
      font.pixelSize: Style.font.body
      font.bold: true
      elide: Text.ElideRight
      textFormat: Text.PlainText
      Accessible.name: root.displayName
    }

    Text {
      Layout.alignment: Qt.AlignVCenter
      Layout.fillWidth: true
      visible: !controls.compact
      text: root.detailText
      color: Util.alpha(root.foreground, Tokens.TEXT_TERTIARY)
      font.family: root.fontFamily
      font.pixelSize: Style.font.caption
      elide: Text.ElideRight
      textFormat: Text.PlainText
    }

    Item {
      id: enableSwitch
      objectName: "providerSwitch"
      Layout.alignment: Qt.AlignVCenter
      readonly property bool checked: root.shownOnBar
      readonly property bool hasCursor: activeFocus
      readonly property color surface: Commons.Color.popups.background
      readonly property int trackHeight: Math.max(22, Math.round(Style.spacing.controlHeight * 0.55))
      implicitWidth: Math.round(trackHeight * 1.9) + Style.space(12)
      implicitHeight: trackHeight + Style.space(12)
      activeFocusOnTab: !root.locked
      enabled: !root.locked
      opacity: enabled ? 1 : Tokens.LOCKED

      Rectangle {
        anchors.centerIn: parent
        width: track.width + Style.space(6)
        height: track.height + Style.space(6)
        radius: height / 2
        color: "transparent"
        visible: enableSwitch.hasCursor || pointer.containsMouse
        border.width: enableSwitch.hasCursor ? 2 : 1
        border.color: enableSwitch.hasCursor ? root.foreground : Util.alpha(root.foreground, Tokens.DIMMED)
      }

      Rectangle {
        id: track
        objectName: "providerSwitchTrack"
        anchors.centerIn: parent
        width: parent.width - Style.space(12)
        height: enableSwitch.trackHeight
        radius: height / 2
        color: enableSwitch.checked ? Commons.Color.accent
            : Tokens.mix(enableSwitch.surface, root.foreground, 0.22)

        Rectangle {
          readonly property int inset: Math.round(track.height * 0.14)
          width: track.height - 2 * inset
          height: width
          radius: width / 2
          x: enableSwitch.checked !== LayoutMirroring.enabled ? track.width - width - inset : inset
          y: inset
          color: Tokens.contrast(track.color, enableSwitch.surface) > Tokens.contrast(track.color, root.foreground)
              ? enableSwitch.surface : root.foreground
        }
      }

      MouseArea {
        id: pointer
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: enableSwitch.focusActivate()
      }

      function focusActivate() {
        if (!root.locked)
          root.enableToggled()
      }
      Keys.onSpacePressed: focusActivate()
      Keys.onReturnPressed: focusActivate()
      Keys.onEnterPressed: focusActivate()
      Accessible.role: Accessible.CheckBox
      Accessible.name: root.displayName + " on the bar"
      Accessible.description: root.detailText
      Accessible.checked: root.shownOnBar
      Accessible.onPressAction: focusActivate()
      Accessible.onToggleAction: focusActivate()
    }

    PanelActionButton {
      id: upButton
      visible: root.movable
      Layout.alignment: Qt.AlignVCenter
      iconText: Tokens.GLYPH_UP
      tooltipText: "Move up"
      foreground: root.foreground
      enabled: !root.locked && root.canMoveUp
      focusable: true
      Accessible.name: "Move " + root.displayName + " up"
      function focusActivate() {
        root.moveUp()
      }
      Accessible.onPressAction: focusActivate()
      onClicked: focusActivate()
    }

    PanelActionButton {
      id: downButton
      visible: root.movable
      Layout.alignment: Qt.AlignVCenter
      iconText: Tokens.GLYPH_DOWN
      tooltipText: "Move down"
      foreground: root.foreground
      enabled: !root.locked && root.canMoveDown
      focusable: true
      Accessible.name: "Move " + root.displayName + " down"
      function focusActivate() {
        root.moveDown()
      }
      Accessible.onPressAction: focusActivate()
      onClicked: focusActivate()
    }

    // Keeps hidden rows' switches in the same column as the rows above,
    // which carry two chevrons in this space.
    Item {
      visible: !root.movable
      Layout.preferredWidth: upButton.implicitWidth + downButton.implicitWidth + controls.spacing
      Layout.preferredHeight: Style.spacing.hairline
    }
  }

  PanelSeparator {
    id: rule
    objectName: "edgeRule"
    y: root.bodyHeight
    width: root.width
    foreground: root.foreground
  }
}
