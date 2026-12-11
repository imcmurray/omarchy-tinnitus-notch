import QtQuick
import Quickshell
import qs.Commons
import qs.Commons as Commons
import qs.Ui

BarWidget {
  id: root
  moduleName: "ianm.tinnitus"

  readonly property string ctl: Quickshell.env("HOME") + "/.config/omarchy/plugins/ianm.tinnitus/bin/tinnitus-notch"
  readonly property bool opened: panelLoader.item ? panelLoader.item.opened === true : false
  readonly property bool popoutSwitchClosing: panelLoader.item ? panelLoader.item.popoutSwitchClosing === true : false

  function injectPanel() {
    var target = panelLoader.item
    if (!target) return
    if ("bar" in target) target.bar = root.bar
    if ("settings" in target) target.settings = root.settings
    if ("anchorItem" in target) target.anchorItem = button
    if ("hostWidget" in target) target.hostWidget = root
  }

  function open() {
    if (panelLoader.item && panelLoader.item.openFromHotkey) panelLoader.item.openFromHotkey()
  }

  function close() {
    if (panelLoader.item && panelLoader.item.close) panelLoader.item.close()
  }

  function toggle() {
    if (panelLoader.item && panelLoader.item.toggle) panelLoader.item.toggle()
  }

  function closeForPopoutSwitch() {
    if (panelLoader.item) panelLoader.item.closeForPopoutSwitch()
  }

  readonly property string barText: panelLoader.item ? panelLoader.item.barLabel : "— k"

  // A left or right bar is a thin column. The slot takes the bar thickness
  // on the cross axis, and the mark stays on the edge that does not move.
  implicitWidth: root.vertical ? root.barSize : button.implicitWidth
  implicitHeight: root.vertical ? button.implicitHeight : root.barSize

  onBarChanged: injectPanel()
  onSettingsChanged: injectPanel()
  Component.onCompleted: Quickshell.execDetached([ctl, "ensure-unit"])

  Loader {
    id: panelLoader
    active: true
    source: Qt.resolvedUrl("Panel.qml")
    visible: false
    onLoaded: {
      root.injectPanel()
      Qt.callLater(root.injectPanel)
    }
  }

  WidgetButton {
    id: button
    anchors.horizontalCenter: root.vertical || root.fixedEdge === "center" ? root.horizontalCenter : undefined
    anchors.verticalCenter: !root.vertical || root.fixedEdge === "center" ? root.verticalCenter : undefined
    anchors.left: !root.vertical && root.fixedEdge === "start" ? root.left : undefined
    anchors.right: !root.vertical && root.fixedEdge === "end" ? root.right : undefined
    anchors.top: root.vertical && root.fixedEdge === "start" ? root.top : undefined
    anchors.bottom: root.vertical && root.fixedEdge === "end" ? root.bottom : undefined
    bar: root.bar
    // The frequency is wider than a side bar, so that bar stacks one character per line.
    text: root.vertical ? "" : root.barText
    labelVisible: !root.vertical
    hasVisualContent: root.vertical ? verticalMarks.count > 0 : text !== ""
    fixedHeight: root.vertical ? verticalMarks.count * Style.bar.iconSlot : -1
    fontSize: Style.font.caption
    active: panelLoader.item ? panelLoader.item.enabled === true : false
    activeColor: Commons.Color.accent
    dimmed: !(panelLoader.item && panelLoader.item.enabled)
    tooltipText: panelLoader.item ? panelLoader.item.tooltip : "Tinnitus notch"

    onPressed: function(buttonCode) {
      if (!panelLoader.item) return
      if (buttonCode === Qt.RightButton) panelLoader.item.setEnabled(!panelLoader.item.enabled)
      else panelLoader.item.toggle()
    }

    onWheelMoved: function(delta) {
      if (panelLoader.item) panelLoader.item.nudgeFromWheel(delta)
    }

    Column {
      visible: root.vertical
      anchors.fill: parent

      Repeater {
        id: verticalMarks
        model: root.barText.split("")

        OpticalGlyph {
          required property string modelData
          width: button.width
          height: Style.bar.iconSlot
          text: modelData
          fontFamily: button.fontFamily
          fontSize: button.fontSize
          color: button.active ? button.activeColor : button.foreground
        }
      }
    }
  }
}
