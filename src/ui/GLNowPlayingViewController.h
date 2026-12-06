// Now Playing exposes the same playback actions on both OS paths. Modern iOS
// uses a quiet solid background and secondary action row; iOS 5 keeps the
// artwork backdrop, system volume slider, and legacy control layout.

#import <UIKit/UIKit.h>

@interface GLNowPlayingViewController : UIViewController
// Opens the queue over the player screen.
- (void)showQueue;
@end
