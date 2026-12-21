import QtQuick
import qs.Commons
import qs.Commons as Commons
import "Tokens.js" as Tokens

// One provider group, drawn as a slab. A header line carries the icon, the
// name and plan, with the state and actions on its right when space permits.
// Each window uses the shared label, bar, percentage and reset columns.
// Text below the window names low quotas and keeps narrow reset times legible.
// A provider without a reading shows its state in place of the windows.
Item {
  id: root
  objectName: "providerRow"

  property var row: null
  property var columns: ({ label: 0, percent: 0, reset: 0 })
  property color foreground: Commons.Color.foreground
  property string fontFamily: Style.font.family

  signal actionRequested(string id, var action)

  readonly property string rowId: root.row ? root.row.id : ""
  readonly property var windows: root.row && root.row.windows ? root.row.windows : []
  readonly property var actions: root.row && root.row.actions ? root.row.actions : []
  readonly property string note: root.row && root.row.note ? root.row.note : ""
  readonly property string detail: root.row ? root.row.detail : ""
  readonly property color secondary: Util.alpha(root.foreground, Tokens.TEXT_SECONDARY)
  readonly property color tertiary: Util.alpha(root.foreground, Tokens.TEXT_TERTIARY)
  readonly property int inset: Style.spacing.popupPadding
  readonly property int gap: Style.space(8)
  readonly property int contentWidth: Math.max(0, root.width - root.inset * 2)
  readonly property int barX: root.columns.label + root.gap
  readonly property int resetRoom: root.columns.reset > 0 && !root.columns.stackedReset
      ? root.columns.reset + root.gap : 0
  readonly property int barWidth: Math.max(0, root.contentWidth - root.barX
      - root.gap - root.columns.percent - root.resetRoom)

  width: parent ? parent.width : implicitWidth
  implicitHeight: body.implicitHeight
  height: implicitHeight

  Accessible.role: Accessible.Grouping
  Accessible.name: root.row ? root.row.accessibleName : ""
  Accessible.description: root.detail

  function collectFocusTargets() {
    var out = []
    for (var i = 0; i < actionRepeater.count; i++) {
      var button = actionRepeater.itemAt(i)
      if (button && button.visible && button.enabled)
        out.push(button)
    }
    return out
  }

  Rectangle {
    id: plate
    objectName: "rowPlate"
    anchors.fill: parent
    radius: Style.space(12)
    color: Tokens.mix(Commons.Color.popups.background, root.foreground, Tokens.DETAIL_LIFT)
  }

  Column {
    id: body
    width: parent.width

    Item {
      width: parent.width
      height: content.implicitHeight + Style.space(12) * 2

      Column {
        id: content
        x: root.inset
        y: Style.space(12)
        width: root.contentWidth
        spacing: Style.space(8)

        Item {
          id: header
          width: parent.width
          readonly property bool wrapActions: actionRow.visible && width
              < name.x + name.implicitWidth + actionRow.implicitWidth + Style.space(80)
          readonly property real identityHeight: Math.max(icon.height, name.implicitHeight, noteText.implicitHeight,
                           !wrapActions && actionRow.visible ? actionRow.implicitHeight : 0)
          height: identityHeight + (wrapActions ? actionRow.implicitHeight + root.gap : 0)

          ProviderIcon {
            id: icon
            objectName: "providerIcon"
            y: (header.identityHeight - height) / 2
            providerId: root.rowId
            size: Style.font.iconLarge
            dimmed: !!(root.row && root.row.dimIcon)
            foreground: root.foreground
          }

          Text {
            id: name
            objectName: "rowName"
            anchors.left: icon.right
            anchors.leftMargin: root.gap
            y: (header.identityHeight - height) / 2
            text: root.row ? root.row.name : ""
            color: root.foreground
            font.family: root.fontFamily
            font.pixelSize: Style.font.subtitle
            font.weight: Font.DemiBold
            textFormat: Text.PlainText
            Accessible.ignored: true
          }

          // The plan yields first: it elides before the note or an action
          // gives up room.
          Text {
            id: plan
            objectName: "rowPlan"
            readonly property int room: header.width - (name.x + name.width + root.gap)
                - (noteText.text.length ? noteText.width + root.gap : 0)
                - (actionRow.visible && !header.wrapActions ? actionRow.width + root.gap : 0)
            visible: text.length > 0 && room >= Style.space(24)
            anchors.left: name.right
            anchors.leftMargin: root.gap
            anchors.baseline: name.baseline
            width: Math.min(implicitWidth, Math.max(0, room))
            text: root.row ? root.row.plan : ""
            color: root.tertiary
            font.family: root.fontFamily
            font.pixelSize: Style.font.bodySmall
            elide: Text.ElideRight
            textFormat: Text.PlainText
            Accessible.ignored: true
          }

          Text {
            id: noteText
            objectName: "groupNote"
            readonly property int room: header.width - (name.x + name.width + root.gap)
                - (actionRow.visible && !header.wrapActions ? actionRow.width + root.gap : 0)
            visible: text.length > 0
            anchors.right: actionRow.visible && !header.wrapActions ? actionRow.left : parent.right
            anchors.rightMargin: actionRow.visible && !header.wrapActions ? root.gap : 0
            y: (header.identityHeight - height) / 2
            width: Math.min(implicitWidth, Math.max(0, room))
            horizontalAlignment: Text.AlignRight
            text: root.note
            color: root.secondary
            font.family: root.fontFamily
            font.pixelSize: Style.font.bodySmall
            wrapMode: Text.Wrap
            textFormat: Text.PlainText
            Accessible.ignored: true
          }

          Row {
            id: actionRow
            visible: root.actions.length > 0
            anchors.right: parent.right
            y: header.wrapActions ? header.identityHeight + root.gap
                : (header.identityHeight - height) / 2
            spacing: Style.space(4)

            Repeater {
              id: actionRepeater
              model: root.actions.length

              ActionButton {
                required property int index
                readonly property var action: root.actions[index] || null
                objectName: "groupAction"
                visible: !!action
                enabled: !!(action && action.enabled)
                surface: plate.color
                text: action ? action.label : ""
                fontFamily: root.fontFamily
                onActivated: root.actionRequested(root.rowId, action)
              }
            }
          }
        }

        Item {
          visible: root.windows.length > 0
          width: parent.width
          height: windowHeading.implicitHeight

          Text {
            id: windowHeading
            text: "Window"
            color: root.secondary
            font.family: root.fontFamily
            font.pixelSize: Style.font.bodySmall
          }

          Text {
            visible: root.resetRoom > 0
            anchors.right: parent.right
            text: "Renews in"
            color: root.secondary
            font.family: root.fontFamily
            font.pixelSize: Style.font.bodySmall
          }
        }

        Repeater {
          model: root.windows.length

          Item {
            id: windowLine
            required property int index
            readonly property var line: root.windows[index] || null
            objectName: "windowLine"
            width: content.width
            readonly property real lineHeight: Math.max(windowLabel.implicitHeight,
                windowPercent.implicitHeight, meter.implicitHeight)
            height: lineHeight + (lineAnnotation.visible ? lineAnnotation.implicitHeight + Style.space(2) : 0)

            Text {
              id: windowLabel
              objectName: "windowLabel"
              y: (windowLine.lineHeight - height) / 2
              width: root.columns.label
              text: windowLine.line ? windowLine.line.label : ""
              color: root.secondary
              font.family: root.fontFamily
              font.pixelSize: Style.font.body
              elide: Text.ElideRight
              textFormat: Text.PlainText
              Accessible.ignored: true
            }

            UsageMeter {
              id: meter
              objectName: "windowMeter"
              x: root.barX
              y: (windowLine.lineHeight - height) / 2
              width: root.barWidth
              percent: windowLine.line ? windowLine.line.percent : -1
              critical: !!(windowLine.line && windowLine.line.critical)
              foreground: root.foreground
            }

            Text {
              id: windowPercent
              objectName: "windowPercent"
              x: root.barX + root.barWidth + root.gap
              y: (windowLine.lineHeight - height) / 2
              width: root.columns.percent
              horizontalAlignment: Text.AlignRight
              text: windowLine.line ? windowLine.line.percentText : ""
              color: windowLine.line && windowLine.line.critical ? Commons.Color.urgent : root.foreground
              font.family: root.fontFamily
              font.pixelSize: Style.font.body
              font.weight: Font.DemiBold
              font.features: ({ "tnum": 1 })
              textFormat: Text.PlainText
              Accessible.ignored: true
            }

            Text {
              objectName: "windowReset"
              visible: root.resetRoom > 0
              anchors.right: parent.right
              y: (windowLine.lineHeight - height) / 2
              width: root.columns.reset
              horizontalAlignment: Text.AlignRight
              text: windowLine.line ? windowLine.line.resetText : ""
              color: root.secondary
              font.family: root.fontFamily
              font.pixelSize: Style.font.bodySmall
              font.features: ({ "tnum": 1 })
              textFormat: Text.PlainText
              Accessible.ignored: true
            }

            Text {
              id: lineAnnotation
              visible: text.length > 0
              y: windowLine.lineHeight + Style.space(2)
              width: parent.width
              horizontalAlignment: Text.AlignRight
              text: windowLine.line ? [
                windowLine.line.critical ? "Critical" : windowLine.line.severity === "low" ? "Low quota" : "",
                root.columns.stackedReset && windowLine.line.resetText
                    ? (windowLine.line.resetText === "now" ? "Resets now" : "Resets in " + windowLine.line.resetText) : ""
              ].filter(Boolean).join(" · ") : ""
              color: windowLine.line && windowLine.line.critical ? Commons.Color.urgent : root.secondary
              font.family: root.fontFamily
              font.pixelSize: Style.font.bodySmall
              wrapMode: Text.WordWrap
              textFormat: Text.PlainText
              Accessible.ignored: true
            }
          }
        }

        Text {
          objectName: "groupDetail"
          visible: text.length > 0
          width: parent.width
          text: root.detail
          color: root.secondary
          font.family: root.fontFamily
          font.pixelSize: Style.font.body
          wrapMode: Text.Wrap
          textFormat: Text.PlainText
          Accessible.ignored: true
        }
      }
    }

  }
}
