import QtQuick
import QtTest
import "../qml/js/Displays.js" as Displays
import "../qml/js/Schema.js" as Schema
import "../qml/js/Model.js" as Model

TestCase {
    name: "Displays"
    readonly property var leftScreen: ({ name: "DP-2" })
    readonly property var middleScreen: ({ name: "DP-3" })
    readonly property var rightScreen: ({ name: "DP-1" })
    readonly property var screens: [leftScreen, middleScreen, rightScreen]

    function test_defaultFollowsFocus() {
        compare(Schema.resolve({}).display, "")
        compare(Displays.pick(screens, "", "DP-1"), rightScreen)
        compare(Displays.pick(screens, "", "DP-2"), leftScreen)
    }

    function test_preferredOverridesFocus() {
        compare(Displays.pick(screens, "DP-3", "DP-1"), middleScreen)
        compare(Displays.pick(screens, "DP-3", "DP-2"), middleScreen)
        compare(Displays.pick(screens, "DP-3", ""), middleScreen)
    }

    function test_disconnectAndReconnectKeepPreference() {
        const saved = JSON.stringify({ display: "DP-3" })
        const cfg = Schema.resolve(JSON.parse(saved))
        compare(Displays.pick([leftScreen, rightScreen], cfg.display, "DP-1"), rightScreen)
        compare(cfg.display, "DP-3")
        compare(Displays.pick(screens, cfg.display, "DP-1"), middleScreen)
        compare(Schema.resolve(JSON.parse(saved)).display, "DP-3")
    }

    function test_unavailableOutputsUseDefaultScreen() {
        compare(Displays.pick([], "DP-3", "DP-1"), null)
        compare(Displays.pick(null, "DP-3", "DP-1"), null)
        compare(Displays.pick([null, leftScreen], "missing", "missing"), null)
    }

    function test_choicesIncludeDefaultAndConnectedOutputs() {
        const choices = Displays.choices(screens, "DP-3")
        compare(choices.options, ["", "DP-2", "DP-3", "DP-1"])
        compare(choices.labels[""], "Focused monitor")
        compare(choices.labels["DP-3"], "DP-3")
    }

    function test_disconnectedChoiceRemainsVisible() {
        const choices = Displays.choices([leftScreen, rightScreen], "DP-3")
        compare(choices.options, ["", "DP-2", "DP-1", "DP-3"])
        compare(choices.labels["DP-3"], "DP-3 (disconnected)")
        compare(Displays.choices(screens, "DP-3").labels["DP-3"], "DP-3")
    }

    function test_choicesHandleEmptyAndDuplicateOutputs() {
        compare(Displays.choices([], "").options, [""])
        compare(Displays.choices([null, { name: "" }, leftScreen, leftScreen], "").options, ["", "DP-2"])
    }

    function test_displayDoesNotChangeWindowScope() {
        const state = {
            focusedMonitor: "DP-1", activeWorkspace: 1,
            activeByMonitor: { "DP-1": 1, "DP-3": 2 }, workspaces: [],
            windows: [
                { key: "a", monitor: "DP-1", ws: 1, focusId: 0 },
                { key: "b", monitor: "DP-3", ws: 2, focusId: 1 }
            ]
        }
        const cfg = Schema.resolve({ display: "DP-3", scope: "monitor" })
        const result = Model.build(state, cfg)
        compare(result.items.length, 1)
        compare(result.items[0].key, "a")
    }
}
