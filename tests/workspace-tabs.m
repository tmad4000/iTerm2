// Run with the command in WORKSPACE-TABS.md. No live terminal or preferences.
#import "iTermWorkspaceTabStrip.h"
#import <assert.h>

static iTermWorkspaceTab *tab(int number, NSString *key, NSString *name, NSString *title, NSUInteger panes, BOOL bell) {
    iTermWorkspaceTab *t = [iTermWorkspaceTab new];
    t.tabID = number;
    t.workspaceID = key;
    t.workspaceName = name;
    t.title = title;
    t.panes = panes;
    t.bell = bell;
    return t;
}

int main(int argc, const char *argv[]) {
    @autoreleasepool {
        [NSApplication sharedApplication];
        NSRect frame = NSMakeRect(0, 0, 710, iTermWorkspaceTabStripHeight);
        NSWindow *window = [[NSWindow alloc] initWithContentRect:frame styleMask:NSWindowStyleMaskBorderless
                                                          backing:NSBackingStoreBuffered defer:NO];
        iTermWorkspaceTabStrip *strip = [[iTermWorkspaceTabStrip alloc] initWithFrame:frame];
        window.contentView = strip;
        __block int selected = 0, added = 0, created = 0;
        strip.selectTab = ^(int value) { selected = value; };
        strip.newTab = ^{ added++; };
        strip.newWorkspace = ^{ created++; };
        NSArray *tabs = @[tab(1, @"A", @"Project", @"Editor", 1, NO),
                          tab(2, @"A", @"Project", @"Build", 2, NO),
                          tab(3, @"A", @"Project", @"Review", 1, YES),
                          tab(4, @"B", @"Project", @"Docs", 3, NO),
                          tab(5, @"", @"Ungrouped", @"Shell", 1, NO)];
        [strip updateTabs:tabs selectedID:2];
        [strip layoutSubtreeIfNeeded];
        NSPopUpButton *picker = (id)strip.subviews[0];
        NSScrollView *scroll = (id)strip.subviews[1];
        NSButton *add = (id)strip.subviews[2];
        NSButton *workspace = (id)strip.subviews[3];
        assert([workspace.title isEqualToString:@"New Workspace"] && [add.title isEqualToString:@"New Tab"]);
        assert(workspace.action != add.action && workspace.image && add.image);
        assert(NSMaxX(picker.frame) <= NSMinX(workspace.frame));
        assert(NSMaxX(workspace.frame) <= NSMinX(scroll.frame) && NSMaxX(scroll.frame) <= NSMinX(add.frame));
        assert(workspace.imagePosition == NSImageLeading && add.imagePosition == NSImageLeading);
        NSView *document = scroll.documentView;
        assert(picker.numberOfItems == 5 && picker.indexOfSelectedItem == 0);
        assert(document.subviews.count == 3 && picker.selectedItem.image);
        NSButton *build = (id)document.subviews[1];
        assert(build.tag == 2 && build.state == NSControlStateValueOn && [build.toolTip containsString:@"2 panes"]);
        assert([(NSButton *)document.subviews[2] image]);
        if (argc == 2) {
            for (NSString *theme in @[NSAppearanceNameAqua, NSAppearanceNameDarkAqua]) {
                window.appearance = [NSAppearance appearanceNamed:theme];
                [strip displayIfNeeded];
                NSBitmapImageRep *rep = [strip bitmapImageRepForCachingDisplayInRect:strip.bounds];
                [strip cacheDisplayInRect:strip.bounds toBitmapImageRep:rep];
                NSString *path = [NSString stringWithFormat:@"%s/workspace-tabs-%@.png", argv[1], theme];
                assert([[rep representationUsingType:NSBitmapImageFileTypePNG properties:@{}] writeToFile:path atomically:YES]);
            }
        }
        [(NSButton *)document.subviews[0] performClick:nil];
        assert(selected == 1);
        [add performClick:nil];
        assert(added == 1 && created == 0);
        [workspace performClick:nil];
        assert(created == 1 && added == 1);
        [strip updateTabs:tabs selectedID:4];
        assert(document.subviews.count == 1 && document.subviews[0].tag == 4);
        [picker selectItemAtIndex:0];
        [picker sendAction:picker.action to:picker.target];
        assert(selected == 2); // Back to the last selected tab in the first workspace.
        [strip updateTabs:tabs selectedID:5];
        assert(document.subviews.count == 1 && document.subviews[0].tag == 5);
        [picker selectItemAtIndex:4];
        [picker sendAction:picker.action to:picker.target];
        assert(created == 2 && picker.indexOfSelectedItem == 2);
        [strip updateTabs:@[tabs[0], tabs[4]] selectedID:5];
        [picker selectItemAtIndex:0];
        [picker sendAction:picker.action to:picker.target];
        assert(selected == 1); // The remembered tab closed.
        NSMutableArray *many = [NSMutableArray array];
        for (int i = 1; i <= 24; i++) {
            [many addObject:tab(i, @"A", @"App", @"Long title for a terminal with several panes", 3, NO)];
        }
        [strip setFrameSize:NSMakeSize(350, 34)];
        [strip updateTabs:many selectedID:24];
        [strip layoutSubtreeIfNeeded];
        assert(NSIntersectsRect(document.visibleRect, document.subviews.lastObject.frame));
        assert(workspace.imagePosition == NSImageOnly && add.imagePosition == NSImageOnly);
        assert(NSMaxX(workspace.frame) <= NSMinX(scroll.frame) && NSMaxX(scroll.frame) <= NSMinX(add.frame));
        assert([workspace.toolTip containsString:@"New Workspace"] && [add.toolTip containsString:@"New Tab"]);
        [workspace performClick:nil];
        [add performClick:nil];
        assert(created == 3 && added == 2);
        if (argc == 2) {
            NSBitmapImageRep *rep = [strip bitmapImageRepForCachingDisplayInRect:strip.bounds];
            [strip cacheDisplayInRect:strip.bounds toBitmapImageRep:rep];
            NSString *path = [NSString stringWithFormat:@"%s/workspace-tabs-compact.png", argv[1]];
            assert([[rep representationUsingType:NSBitmapImageFileTypePNG properties:@{}] writeToFile:path atomically:YES]);
        }
        [strip updateTabs:many selectedID:1];
        [strip layoutSubtreeIfNeeded];
        assert(NSIntersectsRect(document.visibleRect, document.subviews.firstObject.frame));
        puts("PASS: scoped tabs, pane count, bell, separate creation buttons, compact buttons, workspace memory, duplicate labels, cancellation, closed tabs, overflow");
    }
}
