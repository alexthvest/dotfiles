pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
  id: root

  property var workspaceState: []
  property var windowState: []

  readonly property string focusedOutput: root.workspaceState.find(workspace => workspace.is_focused)?.output ?? Quickshell.screens[0]?.name ?? ""
  readonly property string exitCommand: "niri msg action quit --skip-confirmation"
  readonly property string mode: ""
  readonly property var windows: root.windowState.map(window => ({
    appId: window.app_id ?? "",
    title: window.title ?? "",
    urgent: window.is_urgent,
    focused: window.is_focused,
    activate: () => Quickshell.execDetached(["niri", "msg", "action", "focus-window", "--id", String(window.id)])
  }))

  function workspaces(output: string): var {
    return root.workspaceState
      .filter(workspace => workspace.output === output)
      .sort((a, b) => a.idx - b.idx)
      .map(workspace => ({
        name: workspace.name ?? String(workspace.idx),
        focused: workspace.is_focused,
        active: workspace.is_active,
        monitor: workspace.output,
        number: workspace.idx,
        urgent: workspace.is_urgent,
        activate: () => root.focusWorkspace(workspace.id)
      }));
  }

  function focusWorkspace(id): void {
    // Workspace IDs are unique across outputs, unlike the CLI workspace indexes.
    const request = JSON.stringify({ Action: { FocusWorkspace: { reference: { Id: id } } } });
    Quickshell.execDetached(["sh", "-c", 'printf "%s\\n" "$1" | socat - "UNIX-CONNECT:$NIRI_SOCKET"', "mesa-shell", request]);
  }

  function handleEvent(event): void {
    if (event.WorkspacesChanged) {
      root.workspaceState = event.WorkspacesChanged.workspaces;
    } else if (event.WorkspaceActivated) {
      const { id, focused } = event.WorkspaceActivated;
      const activated = root.workspaceState.find(workspace => workspace.id === id);
      if (!activated) return;

      root.workspaceState = root.workspaceState.map(workspace => Object.assign({}, workspace, {
        is_active: workspace.output === activated.output ? workspace.id === id : workspace.is_active,
        is_focused: focused ? workspace.id === id : workspace.is_focused
      }));
    } else if (event.WorkspaceUrgencyChanged) {
      const { id, urgent } = event.WorkspaceUrgencyChanged;
      root.workspaceState = root.workspaceState.map(workspace =>
        workspace.id === id ? Object.assign({}, workspace, { is_urgent: urgent }) : workspace);
    } else if (event.WindowsChanged) {
      root.windowState = event.WindowsChanged.windows;
    } else if (event.WindowOpenedOrChanged) {
      const window = event.WindowOpenedOrChanged.window;
      const known = root.windowState.some(existing => existing.id === window.id);
      root.windowState = root.windowState.map(existing => {
        if (existing.id === window.id) return window;
        return window.is_focused ? Object.assign({}, existing, { is_focused: false }) : existing;
      });
      if (!known) root.windowState = root.windowState.concat(window);
    } else if (event.WindowClosed) {
      root.windowState = root.windowState.filter(window => window.id !== event.WindowClosed.id);
    } else if (event.WindowFocusChanged) {
      root.windowState = root.windowState.map(window => Object.assign({}, window, {
        is_focused: window.id === event.WindowFocusChanged.id
      }));
    } else if (event.WindowUrgencyChanged) {
      const { id, urgent } = event.WindowUrgencyChanged;
      root.windowState = root.windowState.map(window =>
        window.id === id ? Object.assign({}, window, { is_urgent: urgent }) : window);
    }
  }

  Process {
    id: events

    command: ["niri", "msg", "--json", "event-stream"]
    running: true

    stdout: SplitParser {
      onRead: line => root.handleEvent(JSON.parse(line))
    }

    onExited: {
      root.workspaceState = [];
      root.windowState = [];
      reconnect.start();
    }
  }

  Timer {
    id: reconnect

    interval: 1000
    onTriggered: events.running = true
  }
}
