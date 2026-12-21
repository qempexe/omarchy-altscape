import QtQuick
import QtTest
import "../qml/js/Model.js" as Model

TestCase {
    name: "Model"

    readonly property var mon: ({ id: 0, name: "DP-1", focused: true, x: 0, y: 0, width: 1920, height: 1080,
                                  scale: 1, transform: 0 })

    function client(address, ws) {
        return { address: address, mapped: true, workspace: ws, monitor: 0, at: [0, 0], size: [100, 100],
                 "class": "app", focusHistoryID: 0 }
    }

    // Hyprland 0.57: only numbered workspaces carry an id
    function test_workspaces_without_an_id() {
        const two = { address: "2", id: 2, type: "normal", name: "2" }
        const magic = { address: "special:magic", type: "special", name: "special:magic" }
        const web = { address: "name:web", type: "normal", name: "web" }
        const m = Object.assign({}, mon, { activeWorkspace: two })
        const info = Model.parseSnapshot({
            monitors: [m],
            workspaces: [Object.assign({ monitor: "DP-1" }, two), Object.assign({ monitor: "DP-1" }, magic),
                         Object.assign({ monitor: "DP-1" }, web)],
            clients: [client("0xa", two), client("0xb", magic), client("0xc", web),
                      client("0xd", { address: "", type: "", name: "" })]
        })
        compare(info.activeWorkspace, 2)
        compare(info.windows.length, 3, "a window on no workspace is left out")
        const b = info.windows[1], c = info.windows[2]
        verify(isFinite(b.ws) && b.ws < 0)
        compare(b.special, true)
        compare(b.wsLabel, "Scratchpad magic")
        verify(isFinite(c.ws) && c.ws !== b.ws)
        compare(c.special, false)
        compare(c.wsLabel, "web")
        compare(Model.wsId(magic), b.ws, "the same workspace gets the same id every time")
    }

    // Hyprland 0.56 and earlier: every workspace has an id
    function test_workspaces_with_an_id() {
        const info = Model.parseSnapshot({
            monitors: [Object.assign({}, mon, { activeWorkspace: { id: 1, name: "1" } })],
            workspaces: [{ id: 1, name: "1", monitor: "DP-1" }, { id: -98, name: "special:magic", monitor: "DP-1" }],
            clients: [client("0xa", { id: 1, name: "1" }), client("0xb", { id: -98, name: "special:magic" })]
        })
        compare(info.windows[0].ws, 1)
        compare(info.windows[1].ws, -98)
        compare(info.windows[1].special, true)
        compare(info.windows[1].wsLabel, "Scratchpad magic")
    }
}
