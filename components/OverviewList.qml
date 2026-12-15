import QtQuick
import qs.Commons
import qs.Commons as Commons

// The active provider's windows and the empty state for a filtered bar.
Column {
  id: root

  property var provider: null
  property color foreground: Commons.Color.foreground
  property string fontFamily: Style.font.family

  signal actionRequested(string id, var action)

  readonly property int contentWidth: Math.max(0, root.width - Style.spacing.popupPadding * 2)

  // Stack the reset text when it would otherwise squeeze the usage meter.
  readonly property var columns: {
    var labelWidth = labelMetrics.advanceWidth("Claude/GPT · 7d")
    var resetWidth = 0
    var windows = root.provider ? root.provider.windows : []
    for (var w = 0; w < windows.length; w++) {
      labelWidth = Math.max(labelWidth, labelMetrics.advanceWidth(windows[w].label))
      resetWidth = Math.max(resetWidth, resetMetrics.advanceWidth(windows[w].resetText))
    }
    var label = Math.ceil(Math.min(labelWidth, root.contentWidth / 3))
    var percent = Math.ceil(percentMetrics.advanceWidth("100%"))
    return {
      label: label,
      percent: percent,
      reset: Math.ceil(resetWidth),
      stackedReset: resetWidth > 0 && root.contentWidth
          < label + percent + resetWidth + Style.space(72)
    }
  }

  width: parent ? parent.width : implicitWidth

  function collectFocusTargets() {
    return providerRow.visible ? providerRow.collectFocusTargets() : []
  }

  FontMetrics {
    id: labelMetrics
    font.family: root.fontFamily
    font.pixelSize: Style.font.body
  }

  FontMetrics {
    id: percentMetrics
    font.family: root.fontFamily
    font.pixelSize: Style.font.body
    font.weight: Font.DemiBold
    font.features: ({ "tnum": 1 })
  }

  FontMetrics {
    id: resetMetrics
    font.family: root.fontFamily
    font.pixelSize: Style.font.bodySmall
    font.features: ({ "tnum": 1 })
  }

  Text {
    x: Style.spacing.popupPadding
    width: root.contentWidth
    visible: !root.provider
    topPadding: Style.space(16)
    bottomPadding: Style.space(16)
    text: "Show providers from Settings to see their usage here."
    wrapMode: Text.WordWrap
    color: root.foreground
    font.family: root.fontFamily
    font.pixelSize: Style.font.body
    textFormat: Text.PlainText
  }

  ProviderRow {
    id: providerRow
    visible: !!root.provider
    width: root.width
    row: root.provider
    columns: root.columns
    foreground: root.foreground
    fontFamily: root.fontFamily
    onActionRequested: function (id, action) { root.actionRequested(id, action) }
  }
}
