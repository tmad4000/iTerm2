# Workspace tabs for the left tab bar

A workspace is a top-level iTerm tab group in one window. The horizontal row shows its native tabs, including tabs in subgroups. Each tab keeps its own split panes. Ungrouped tabs share a separate row.

## Use the row

1. Use the left tab bar. The Workspaces app shows the row by default when that bar is visible. In a standard build, right-click a sidebar tab or group and choose **Show Workspace Tabs**. The row uses 34 points above the terminal, so toggling it can resize the terminal grid.
2. Click **New Workspace** next to the workspace menu. Enter a name to create a separate top-level group with one new tab. Cancelling leaves all tabs in place.
3. Click **New Tab** at the right edge to add a tab to the current group. In Ungrouped, the new tab stays ungrouped. For ⌘T at the end of the current group, enable end placement and the Advanced setting **NewTabsOpenAtEndOfCurrentGroup**.
4. Split the selected tab with the usual iTerm commands. Hover over the tab for its full name, tiled pane count and default split shortcuts.
5. Use the workspace menu to return to the last selected tab in that workspace. The window remembers this selection while the row exists. A closed tab falls back to the first remaining tab. A bell marks both the tab and its workspace until iTerm clears the bell.

In a narrow window, the buttons keep their distinct folder-plus and plus symbols. Hover to see the full action names. Both controls stay visible as the tab list scrolls.

The native sidebar remains available for search, group editing, dragging and closing tabs. Right-click a sidebar tab to turn the row off. This leaves every tab and split in place. The row follows native tab order and does not change the arrangement format.

## Test on macOS

A separate preview can specify its own settings and socket namespace with the `iTermWorkspacePreviewSuite` string in its Info.plist. Set a unique bundle identifier before signing. For a Finder launch, initialize the preview suite with TabViewType 2, HideTab false, AddNewTabAtEndOfTabs true and NewTabsOpenAtEndOfCurrentGroup true. An explicit `-suite` overrides that namespace.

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

The native `MultiTabSelectionActionsTests/testWorkspaceCreationButtons` test clicks both buttons. It cancels the name prompt, adds a tab inside a group, creates a named workspace and adds a second tab there. It checks that the original split panes stay together.
