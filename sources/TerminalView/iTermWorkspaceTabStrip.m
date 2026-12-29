#import "iTermWorkspaceTabStrip.h"

@implementation iTermWorkspaceTab
@end

@implementation iTermWorkspaceTabStrip {
    NSPopUpButton *_picker;
    NSScrollView *_scroll;
    NSButton *_add;
    NSMutableDictionary<NSString *, NSNumber *> *_lastTab;
    int _selectedID;
    NSButton *_selectedButton;
    BOOL _revealSelection;
}

- (instancetype)initWithFrame:(NSRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.autoresizingMask = NSViewMinXMargin | NSViewWidthSizable | NSViewMaxXMargin | NSViewMinYMargin;
        _lastTab = [NSMutableDictionary dictionary];
        _picker = [[NSPopUpButton alloc] initWithFrame:NSZeroRect pullsDown:NO];
        _picker.controlSize = NSControlSizeSmall;
        _picker.target = self;
        _picker.action = @selector(pick:);
        _picker.toolTip = @"Switch workspace or create a new one";
        _picker.accessibilityLabel = @"Workspace";
        [self addSubview:_picker];

        _scroll = [[NSScrollView alloc] initWithFrame:NSZeroRect];
        _scroll.drawsBackground = NO;
        _scroll.documentView = [[NSView alloc] initWithFrame:NSZeroRect];
        _scroll.automaticallyAdjustsContentInsets = NO;
        [self addSubview:_scroll];

        _add = [NSButton buttonWithImage:[NSImage imageNamed:NSImageNameAddTemplate]
                                  target:self action:@selector(add:)];
        _add.bordered = NO;
        _add.toolTip = @"New tab in this workspace";
        _add.accessibilityLabel = _add.toolTip;
        [self addSubview:_add];
    }
    return self;
}

- (void)drawRect:(NSRect)dirtyRect {
    [NSColor.windowBackgroundColor setFill];
    NSRectFill(dirtyRect);
    [NSColor.separatorColor setFill];
    NSRectFill(NSMakeRect(0, 0, NSWidth(self.bounds), 1));
}

- (void)layout {
    [super layout];
    CGFloat width = NSWidth(self.bounds);
    CGFloat pickerWidth = MIN(154, floor(width * 0.30));
    _picker.frame = NSMakeRect(6, 5, pickerWidth, 24);
    _add.frame = NSMakeRect(MAX(0, width - 32), 4, 26, 26);
    _scroll.frame = NSMakeRect(pickerWidth + 12, 0, MAX(0, width - pickerWidth - 48), iTermWorkspaceTabStripHeight);
    if (_revealSelection && NSWidth(_scroll.frame) > 0) {
        [_selectedButton scrollRectToVisible:_selectedButton.bounds];
        _revealSelection = NO;
    }
}

- (void)pick:(NSPopUpButton *)sender {
    NSNumber *target = sender.selectedItem.representedObject;
    if (target) {
        self.selectTab(target.intValue);
    } else {
        // Keep the current selection if the name prompt is cancelled.
        [sender selectItemAtIndex:[sender.menu indexOfItemWithRepresentedObject:@(_selectedID)]];
        self.newWorkspace();
    }
}

- (void)add:(id)sender {
    self.newTab();
}

- (void)choose:(NSButton *)sender {
    sender.state = NSControlStateValueOn;
    self.selectTab((int)sender.tag);
}

- (void)updateTabs:(NSArray<iTermWorkspaceTab *> *)tabs selectedID:(int)selectedID {
    NSMutableOrderedSet<NSString *> *groups = [NSMutableOrderedSet orderedSet];
    NSMutableDictionary<NSString *, iTermWorkspaceTab *> *targets = [NSMutableDictionary dictionary];
    NSMutableSet<NSString *> *bells = [NSMutableSet set];
    NSString *active = nil;
    for (iTermWorkspaceTab *tab in tabs) {
        NSString *key = tab.workspaceID;
        [groups addObject:key];
        if (tab.bell) {
            [bells addObject:key];
        }
        if (tab.tabID == selectedID) {
            active = key;
            _lastTab[key] = @(selectedID);
        }
        if (!targets[key] || _lastTab[key].intValue == tab.tabID) {
            targets[key] = tab;
        }
    }
    if (!active) {
        return; // A native drag or restore may transiently have no selection.
    }

    [_picker removeAllItems];
    [_lastTab removeAllObjects];
    for (NSString *key in groups) {
        iTermWorkspaceTab *target = targets[key];
        _lastTab[key] = @(target.tabID);
        // Explicit menu items allow two unrelated groups with the same name.
        NSMenuItem *item = [[NSMenuItem alloc] initWithTitle:target.workspaceName action:nil keyEquivalent:@""];
        item.representedObject = @(target.tabID);
        if ([bells containsObject:key]) {
            item.image = [NSImage imageWithSystemSymbolName:@"bell.fill" accessibilityDescription:@"Bell"];
        }
        [_picker.menu addItem:item];
    }
    [_picker.menu addItem:NSMenuItem.separatorItem];
    [_picker.menu addItemWithTitle:@"New Workspace…" action:nil keyEquivalent:@""];
    [_picker selectItemAtIndex:[groups indexOfObject:active]];

    _revealSelection |= selectedID != _selectedID;
    _selectedID = selectedID;
    NSView *document = _scroll.documentView;
    NSArray<NSButton *> *old = document.subviews;
    NSMutableArray<NSButton *> *buttons = [NSMutableArray array];
    CGFloat x = 0;
    for (iTermWorkspaceTab *tab in tabs) {
        if (![tab.workspaceID isEqualToString:active]) {
            continue;
        }
        BOOL selected = tab.tabID == selectedID;
        NSButton *button = buttons.count < old.count ? old[buttons.count] : nil;
        if (!button || button.tag != tab.tabID) {
            button = [NSButton buttonWithTitle:@"" target:self action:@selector(choose:)];
            button.bezelStyle = NSBezelStyleRounded;
            [button setButtonType:NSButtonTypePushOnPushOff];
            button.controlSize = NSControlSizeSmall;
            button.tag = tab.tabID;
            button.cell.lineBreakMode = NSLineBreakByTruncatingTail;
        }
        button.state = selected ? NSControlStateValueOn : NSControlStateValueOff;
        button.bezelColor = selected ? NSColor.controlAccentColor : nil;
        button.font = selected ? [NSFont boldSystemFontOfSize:12] : [NSFont systemFontOfSize:12];
        button.title = tab.panes > 1 ? [NSString stringWithFormat:@"%@  ·  %lu panes", tab.title, (unsigned long)tab.panes] : tab.title;
        button.image = tab.bell ? [NSImage imageWithSystemSymbolName:@"bell.fill" accessibilityDescription:@"Bell"] : nil;
        button.imagePosition = tab.bell ? NSImageLeft : NSNoImage;
        button.toolTip = [NSString stringWithFormat:@"%@ · %lu %@%@\nSplit vertically ⌘D · Split horizontally ⇧⌘D",
                          tab.title, (unsigned long)tab.panes, tab.panes == 1 ? @"pane" : @"panes",
                          tab.bell ? @" · Bell" : @""];
        button.accessibilityLabel = button.toolTip;
        CGFloat width = MAX(72, MIN(195, ceil(button.intrinsicContentSize.width) + 8));
        button.frame = NSMakeRect(x, 4, width, 26);
        if (selected) {
            _selectedButton = button;
        }
        [buttons addObject:button];
        x += width + 4;
    }
    if (![old isEqualToArray:buttons]) {
        document.subviews = buttons;
        _revealSelection = YES;
    }
    document.frame = NSMakeRect(0, 0, x, iTermWorkspaceTabStripHeight);
    self.needsLayout = YES;
}
@end
