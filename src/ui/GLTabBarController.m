#import "GLTabBarController.h"
#import "GLMiniPlayer.h"
#import "GLNavigationController.h"
#import "GLNowPlayingViewController.h"
#import "GLPlayback.h"
#import "GLTheme.h"

@interface GLTabBarController ()
@property (nonatomic, strong) GLMiniPlayer *miniPlayer;
@end

@implementation GLTabBarController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = GLBackgroundColor();
    self.miniPlayer = [[GLMiniPlayer alloc] initWithFrame:CGRectMake(0, 0, 320, [GLMiniPlayer height])];
    __weak GLTabBarController *weakSelf = self;
    self.miniPlayer.onOpen = ^{ [weakSelf showPlayer]; };
    [self.view addSubview:self.miniPlayer];
    [[NSNotificationCenter defaultCenter] addObserver:self.view selector:@selector(setNeedsLayout)
                                                 name:GLPlaybackDidChangeNotification object:nil];
}

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self.view];
}

// Use the selected controller's public view reference so list content stops
// above the mini-player without depending on UIKit's subview ordering.
- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    BOOL show = [GLPlayback shared].currentTrack != nil;
    CGFloat mini = show ? [GLMiniPlayer height] : 0;
    CGRect bar = self.tabBar.frame;
    self.miniPlayer.hidden = !show;
    self.miniPlayer.frame = CGRectMake(0, bar.origin.y - mini, bar.size.width, mini);
    UIView *content = self.selectedViewController.view;
    if (content && content != self.tabBar && content != self.miniPlayer) {
        CGRect frame = content.frame;
        frame.origin = CGPointZero;
        frame.size.width = self.view.bounds.size.width;
        frame.size.height = MAX(0, bar.origin.y - mini);
        content.frame = frame;
    }
    [self.view bringSubviewToFront:self.miniPlayer];
}

- (void)showPlayer {
    if (self.presentedViewController || ![GLPlayback shared].currentTrack) return;
    [self presentViewController:[GLNowPlayingViewController new] animated:YES completion:nil];
}

- (void)showQueue {
    [self showPlayer];
    GLNowPlayingViewController *player = (GLNowPlayingViewController *)self.presentedViewController;
    if ([player isKindOfClass:[GLNowPlayingViewController class]]) {
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            [player showQueue];
        });
    }
}

- (UIInterfaceOrientationMask)supportedInterfaceOrientations {
    return UIInterfaceOrientationMaskPortrait;
}

- (BOOL)shouldAutorotate {
    return NO;
}

@end
