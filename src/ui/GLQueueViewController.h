// The queue: the track that plays now and the tracks that follow. Reordering
// stays available from the row handles. Modern iOS removes a track from the
// long-press menu; legacy iOS keeps its native delete controls.

#import <UIKit/UIKit.h>

@interface GLQueueViewController : UITableViewController
@end
