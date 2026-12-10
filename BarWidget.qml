import QtQuick
import Quickshell.Io
import qs.Commons
import qs.Commons as Commons
import qs.Ui

BarWidget {
  id: root
  moduleName: "mehmed.walls"
  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  readonly property string helper: decodeURIComponent(String(Qt.resolvedUrl("walls")).replace(/^file:\/\//, ""))
  property bool popupOpen: false
  property string source: "stalenhag"
  property var collections: []
  property bool loading: false
  property bool failed: false

  readonly property var shownCollections: collections.filter(c => c.source === root.source)
  // Collection groups in listing order (the GitHub tab groups by repo; the others have one unnamed group).
  readonly property var shownGroups: shownCollections.map(c => c.group || "").filter((g, i, a) => a.indexOf(g) === i)

  function close() { popupOpen = false }

  function quote(s) { return "'" + String(s).replace(/'/g, "'\\''") + "'" }

  function load() {
    if (loading || collections.length > 0) return
    loading = true
    failed = false
    listProc.running = true
  }

  function openCollection(c) {
    popupOpen = false
    root.bar.run(quote(helper) + " open " + quote(c.source + "/" + c.id))
  }

  Translations { id: strings; directory: Qt.resolvedUrl("i18n") }

  Process {
    id: listProc
    command: [root.helper, "collections"]
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: {
        try {
          const list = JSON.parse(text)
          root.collections = Array.isArray(list) ? list : []
        } catch (e) {
          root.collections = []
        }
        root.failed = root.collections.length === 0
        root.loading = false
      }
    }
    onExited: function(exitCode) {
      if (exitCode !== 0) { root.failed = true; root.loading = false }
    }
  }

  WidgetButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: "󰸉"
    tooltipText: root.popupOpen ? "" : strings.t("tooltip")
    onPressed: function(mouseButton) {
      root.popupOpen = !root.popupOpen
      if (root.popupOpen) root.load()
    }
  }

  PopupCard {
    id: popup
    anchorItem: root
    bar: root.bar
    owner: root
    open: root.popupOpen
    contentWidth: popup.fittedContentWidth(Style.space(480))
    contentHeight: popup.fittedContentHeight(column.implicitHeight)

    Column {
      id: column
      width: parent.width
      spacing: Style.space(8)

      Text {
        textFormat: Text.PlainText
        text: strings.t("title")
        color: Commons.Color.popups.text
        font.family: Style.font.family
        font.pixelSize: Style.font.subtitle
        font.bold: true
      }

      ButtonGroup {
        options: [
          { value: "stalenhag", label: "Stålenhag" },
          { value: "github", label: "GitHub" },
          { value: "wallhaven", label: "Wallhaven" },
          { value: "commons", label: "Commons" },
          { value: "nasa", label: "NASA" },
          { value: "bing", label: "Bing" },
          { value: "esa", label: "ESA" }
        ]
        value: root.source
        foreground: Commons.Color.popups.text
        onChanged: function(v) { root.source = v }
      }

      PanelSectionHeader {
        width: parent.width
        wrapMode: Text.WordWrap
        foreground: Commons.Color.popups.text
        text: strings.t("note." + root.source)
      }

      Text {
        visible: root.loading || root.failed
        width: parent.width
        wrapMode: Text.WordWrap
        textFormat: Text.PlainText
        text: root.loading ? strings.t("loading") : strings.t("failed")
        color: Commons.Color.popups.text
        font.family: Style.font.family
        font.pixelSize: Style.font.body
      }

      Flickable {
        width: parent.width
        height: Math.min(groups.implicitHeight, Style.space(360))
        contentHeight: groups.implicitHeight
        boundsBehavior: Flickable.StopAtBounds
        clip: true
        visible: root.shownCollections.length > 0

        Column {
          id: groups
          width: parent.width
          spacing: Style.space(8)

          Repeater {
            model: root.shownGroups

            Column {
              id: group
              required property string modelData
              width: groups.width
              spacing: Style.space(4)

              PanelSectionHeader {
                visible: group.modelData !== ""
                foreground: Commons.Color.popups.text
                text: group.modelData
              }

              Flow {
                width: parent.width
                spacing: Style.space(4)

                Repeater {
                  model: root.shownCollections.filter(c => (c.group || "") === group.modelData)
                  Button {
                    required property var modelData
                    text: modelData.label
                    bordered: true
                    foreground: Commons.Color.popups.text
                    onClicked: root.openCollection(modelData)
                  }
                }
              }
            }
          }
        }
      }

      Button {
        visible: root.failed && !root.loading
        text: strings.t("retry")
        bordered: true
        foreground: Commons.Color.popups.text
        onClicked: root.load()
      }
    }
  }
}
