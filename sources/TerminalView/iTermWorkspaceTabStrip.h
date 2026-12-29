#import <Cocoa/Cocoa.h>

static const CGFloat iTermWorkspaceTabStripHeight = 34;

// This view owns no sessions or tab views. IDs are local to the host window.
@interface iTermWorkspaceTab : NSObject
@property(nonatomic) int tabID;
@property(nonatomic, copy) NSString *workspaceID;
@property(nonatomic, copy) NSString *workspaceName;
@property(nonatomic, copy) NSString *title;
@property(nonatomic) NSUInteger panes;
@property(nonatomic) BOOL bell;
@end

@interface iTermWorkspaceTabStrip : NSView
@property(nonatomic, copy) void (^selectTab)(int tabID);
@property(nonatomic, copy) void (^newTab)(void);
@property(nonatomic, copy) void (^newWorkspace)(void);
- (void)updateTabs:(NSArray<iTermWorkspaceTab *> *)tabs selectedID:(int)selectedID;
@end
