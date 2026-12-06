// Now Playing shares its layout and playback state across OS versions. Modern
// iOS uses a quiet solid background, smaller artwork, primary transport
// controls, and a secondary shuffle/queue/repeat row. The sleep timer is in
// the top-right menu. iOS 5 keeps the artwork backdrop and full control row.

#import <UIKit/UIKit.h>

@interface GLNowPlayingViewController : UIViewController
// Opens the queue over the player screen.
- (void)showQueue;
@end
