// Now Playing uses the same responsive control layout on both OS paths.
// Modern iOS uses a quiet solid background; iOS 5 keeps the artwork backdrop
// and classic UIKit styling.

#import <UIKit/UIKit.h>

@interface GLNowPlayingViewController : UIViewController
// Opens the queue over the player screen.
- (void)showQueue;
@end
