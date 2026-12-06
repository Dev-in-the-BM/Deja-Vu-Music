#import "GLNavigationController.h"

@implementation GLNavigationController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.toolbarHidden = YES;
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    UIViewController *top = self.topViewController;
    if (!top || !self.toolbarHidden) return;
    CGRect frame = top.view.frame;
    frame.size.width = self.view.bounds.size.width;
    frame.size.height = MAX(0, self.view.bounds.size.height - frame.origin.y);
    top.view.frame = frame;
}

- (UIInterfaceOrientationMask)supportedInterfaceOrientations {
    return UIInterfaceOrientationMaskPortrait;
}

- (BOOL)shouldAutorotate {
    return NO;
}

@end
