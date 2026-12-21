import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.Ui
import qs.Commons
import qs.Commons as Commons
import "CoreView.js" as Core
import "CoreService.js" as Service
import "components"
import "components/Tokens.js" as Tokens

BarWidget {
  id: root
  moduleName: "othavi0.agent-bar"

  readonly property var agentService: bar && bar.shell
      ? bar.shell.serviceFor(moduleName)
      : null

  readonly property var resolvedSettings: agentService
      ? agentService.resolvedSettings
      : Service.defaultSettings()

  readonly property string displayMetric: Core.displayMetric(resolvedSettings)

  readonly property var chipProviders: agentService
      ? agentService.visibleProviders
      : Core.visibleProviders(null, resolvedSettings)

  readonly property color chipForeground: bar && bar.barForeground !== undefined
      ? bar.barForeground
      : (bar && bar.foreground !== undefined ? bar.foreground : Commons.Color.foreground)
  readonly property string chipFontFamily: bar ? bar.fontFamily : "monospace"

  readonly property double nowMs: agentService ? agentService.nowMs : Date.now()

  readonly property bool foreignDismissActive: Service.foreignPopupOpen(
    agentService ? agentService.popupOwner : null,
    root
  )

  function iconUrl(providerId) {
    return Core.iconUrl(providerId)
  }

  function handleChipPress(providerId, button) {
    if (!agentService)
      return
    var route = Core.routeChipClick(button, root, providerId, agentService.popupOwner)
    if (route.action === "refreshAll") {
      agentService.refreshAll(!!route.force)
      return
    }
    if (route.action === "openSettings") {
      agentService.openSettings(root)
      return
    }
    if (route.action === "closePopup") {
      agentService.closePopup(root)
      return
    }
    if (route.action === "requestPopup") {
      agentService.requestPopup(root, route.providerId, route.view || "usage")
    }
  }

  implicitWidth: root.vertical
      ? root.barSize
      : Math.max(12, chips.implicitWidth + Style.space(12))
  implicitHeight: root.vertical
      ? Math.max(root.barSize, chips.implicitHeight + Style.space(12))
      : root.barSize

  Grid {
    id: chips
    anchors.centerIn: parent
    columns: root.vertical ? 1 : Math.max(1, root.chipProviders.length)
    columnSpacing: Style.spacing.md
    rowSpacing: Style.spacing.md

    WidgetButton {
      objectName: "emptyBarSettings"
      visible: root.chipProviders.length === 0 && !!root.agentService
      bar: root.bar
      text: Tokens.GLYPH_SETTINGS
      foreground: root.chipForeground
      Accessible.role: Accessible.Button
      Accessible.name: "Agent Bar settings"
      Accessible.onPressAction: triggerPress(Qt.LeftButton)
      onPressed: function (button) {
        if (root.agentService && (button === Qt.LeftButton || button === Qt.RightButton))
          root.agentService.openSettings(root)
      }
    }

    Repeater {
      model: root.chipProviders

      ProviderChip {
        id: chip
        required property var modelData

        bar: root.bar
        providerId: String(modelData.id || "")
        displayName: modelData.name ? String(modelData.name) : Core.providerDisplayName(providerId)
        numeralText: Core.chipNumeralText(modelData, root.displayMetric, root.nowMs)
        stateCue: Core.chipStateCue(modelData)
        cueLabel: Core.chipCueLabel(modelData)
        severityUrgent: Core.chipSeverityUrgent(modelData)
        accessibleLabel: Core.chipAccessibleLabel(modelData, root.displayMetric, root.nowMs)
        iconSource: root.iconUrl(providerId)
        tinted: Core.iconTinted(providerId)
        iconScale: Core.iconOpticalScale(providerId)
        foreground: root.chipForeground
        fontFamily: root.chipFontFamily
        dimmed: Core.chipDimmed(modelData)

        onPressed: function (button) {
          root.handleChipPress(chip.providerId, button)
        }
      }
    }
  }

  // Do not wrap in Loader+Component: under Quattro that path leaves
  // KeyboardPanel required anchorItem/bar unset (Loader Error, no panel).
  Popup {
    anchorItem: root
    bar: root.bar
    owner: root
    agentService: root.agentService
  }

  PanelWindow {
    id: foreignDismiss
    property var anchorWindow: root.QsWindow ? root.QsWindow.window : null
    screen: anchorWindow ? anchorWindow.screen : null
    visible: root.foreignDismissActive && root.bar !== null
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "agent-bar-foreign-dismiss"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    anchors {
      top: true
      bottom: true
      left: true
      right: true
    }

    readonly property string barPos: root.bar ? root.bar.position : "top"
    readonly property real barH: anchorWindow ? anchorWindow.height : (root.bar ? root.bar.barSize : Style.bar.sizeHorizontal)
    readonly property real barW: anchorWindow ? anchorWindow.width : 0
    readonly property real screenW: screen ? screen.width : 0
    readonly property real screenH: screen ? screen.height : 0
    readonly property real barStripSize: {
      if (!root.bar)
        return 0
      var actual = (barPos === "top" || barPos === "bottom") ? barH : barW
      return Math.max(root.bar.barSize || 0, actual)
    }

    MouseArea {
      id: foreignDismissArea
      anchors.fill: parent
      enabled: root.foreignDismissActive
      hoverEnabled: true
      acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton

      function inBarRegion(px, py) {
        if (foreignDismiss.barPos === "bottom")
          return py >= foreignDismiss.screenH - foreignDismiss.barStripSize
        if (foreignDismiss.barPos === "left")
          return px <= foreignDismiss.barStripSize
        if (foreignDismiss.barPos === "right")
          return px >= foreignDismiss.screenW - foreignDismiss.barStripSize
        return py <= foreignDismiss.barStripSize
      }

      function barPoint(px, py) {
        if (foreignDismiss.barPos === "bottom")
          return Qt.point(px, py - (foreignDismiss.screenH - foreignDismiss.barH))
        if (foreignDismiss.barPos === "right")
          return Qt.point(px - (foreignDismiss.screenW - foreignDismiss.barW), py)
        return Qt.point(px, py)
      }

      function forwardBarClick(px, py, button) {
        if (!foreignDismiss.anchorWindow || !root.bar || !root.bar.clickTargets)
          return false
        var p = barPoint(px, py)
        var targets = root.bar.clickTargets
        for (var i = targets.length - 1; i >= 0; i--) {
          var target = targets[i]
          if (!target || typeof target.triggerPress !== "function")
            continue
          if (target.visible === false || target.opacity === 0)
            continue
          if (root.bar.targetBelongsToWindow
              && !root.bar.targetBelongsToWindow(target, foreignDismiss.anchorWindow))
            continue
          if (!foreignDismiss.anchorWindow.itemPosition)
            continue
          var pos = foreignDismiss.anchorWindow.itemPosition(target)
          if (!pos)
            continue
          if (p.x >= pos.x && p.x <= pos.x + target.width
              && p.y >= pos.y && p.y <= pos.y + target.height) {
            target.triggerPress(button)
            return true
          }
        }
        return false
      }

      function runDismiss() {
        if (!root.agentService)
          return
        root.agentService.dismissPopup()
      }

      onPressed: function (mouse) {
        // Prefer pressed over clicked: some layer-shell surfaces drop click
        // composition when focus stays exclusive on the owner monitor panel.
        if (inBarRegion(mouse.x, mouse.y)
            && forwardBarClick(mouse.x, mouse.y, mouse.button)) {
          mouse.accepted = true
          return
        }
        runDismiss()
        mouse.accepted = true
      }
    }
  }
}
