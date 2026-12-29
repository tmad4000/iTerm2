# Workspace tabs for the left tab bar

A workspace is a top-level iTerm tab group in one window. The horizontal row shows its native tabs, including tabs in subgroups. Each tab keeps its own split panes. Ungrouped tabs share a separate row.

## Use the row

1. Show the tab bar on the left. Right-click a tab or a group and choose **Show Workspace Tabs**. The toggle applies to this window. The row uses 34 points above the terminal, so changing it can resize the terminal grid.
2. Choose **New Workspace…** in the workspace menu. Name the workspace. iTerm creates a new tab in its own group. You can also use the native group commands to organize existing tabs.
3. Click **+** to add a tab to the current group. For ⌘T at the end of that group, enable end placement and the Advanced setting **NewTabsOpenAtEndOfCurrentGroup**.
4. Split the selected tab with the usual iTerm commands. Hover over the tab for its full name, tiled pane count and default split shortcuts.
5. Use the workspace menu to return to the last selected tab in that workspace. The window remembers this selection while the row exists. A closed tab falls back to the first remaining tab. A bell marks both the tab and its workspace until iTerm clears the bell.

The native sidebar remains available for search, group editing, dragging and closing tabs. Right-click a sidebar tab to turn the row off. This leaves every tab and split in place. The row follows native tab order and does not change the arrangement format.

## Test on macOS

For a separate development instance, launch a distinct build with its own suite. These arguments apply to the preview process.

```sh
open "/path/to/Preview.app" --args -suite workspace-tabs-sample -ShowWorkspaceTabs YES \
    -TabViewType 2 -HideTab NO -AddNewTabAtEndOfTabs YES -NewTabsOpenAtEndOfCurrentGroup YES
```

Run the AppKit control test from the repository root. The optional directory argument saves two sample images without showing a window.

```sh
out=$(mktemp -d)
clang -Werror -Wall -fobjc-arc -framework Cocoa -I sources/TerminalView \
    tests/workspace-tabs.m sources/TerminalView/iTermWorkspaceTabStrip.m -o "$out/test"
"$out/test" "$out"
```

The ModernTests scheme includes `MultiTabSelectionActionsTests/testWorkspaceTabsPreserveNativeSplits`. It opens its own fixture window. It checks a nested group, tab selection, a native vertical split and turning the row off.
