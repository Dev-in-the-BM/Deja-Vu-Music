#import "GLQueueViewController.h"
#import "GLFormat.h"
#import "GLImageLoader.h"
#import "GLPlayback.h"
#import "GLTheme.h"
#import "GLTrackCell.h"
#import "GLPrompt.h"

@implementation GLQueueViewController

- (instancetype)init {
    if ((self = [super initWithStyle:UITableViewStylePlain])) self.title = @"Queue";
    return self;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    GLStyleTable(self.tableView);
    self.tableView.rowHeight = GLUsesModernAppearance() ? 58 : [GLTrackCell height];
    self.tableView.editing = YES;
    self.tableView.allowsSelectionDuringEditing = YES;
    self.navigationItem.rightBarButtonItem =
        [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemDone target:self action:@selector(close)];
    [[NSNotificationCenter defaultCenter] addObserver:self.tableView selector:@selector(reloadData)
                                                 name:GLPlaybackDidChangeNotification object:nil];
}

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self.tableView];
}

- (void)close {
    [self.presentingViewController dismissViewControllerAnimated:YES completion:nil];
}

// Section 0 is the current track. Section 1 holds the tracks after it.
- (NSUInteger)queueIndexForIndexPath:(NSIndexPath *)path {
    GLPlayQueue *queue = [GLPlayback shared].queue;
    return path.section == 0 ? queue.index : queue.index + 1 + path.row;
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 2;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    GLPlayQueue *queue = [GLPlayback shared].queue;
    if (queue.index == NSNotFound) return 0;
    return section == 0 ? 1 : queue.entries.count - queue.index - 1;
}

- (UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section {
    NSString *title = section == 0 ? @"NOW PLAYING" : @"UP NEXT";
    if (!GLUsesModernAppearance()) {
        UILabel *legacy = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, tableView.bounds.size.width, 26)];
        legacy.autoresizingMask = UIViewAutoresizingFlexibleWidth;
        legacy.backgroundColor = GLSurfaceColor();
        legacy.textColor = GLAccentColor();
        legacy.font = GLBoldFont(12);
        legacy.text = [@"   " stringByAppendingString:title];
        return legacy;
    }
    UIView *container = [[UIView alloc] initWithFrame:CGRectMake(0, 0, tableView.bounds.size.width, 24)];
    container.backgroundColor = GLBackgroundColor();
    UILabel *label = [[UILabel alloc] initWithFrame:CGRectMake(16, 0, tableView.bounds.size.width - 32, 24)];
    label.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    label.backgroundColor = [UIColor clearColor];
    label.textColor = GLSecondaryTextColor();
    label.font = GLBoldFont(11);
    label.text = title;
    [container addSubview:label];
    return container;
}

- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
    return GLUsesModernAppearance() ? 24 : 26;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    GLTrackCell *cell = [tableView dequeueReusableCellWithIdentifier:@"row"];
    if (!cell) {
        cell = [[GLTrackCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"row"];
        if (GLUsesModernAppearance()) {
            UILongPressGestureRecognizer *press = [[UILongPressGestureRecognizer alloc] initWithTarget:self
                                                                                                action:@selector(longPress:)];
            press.minimumPressDuration = 0.6;
            press.cancelsTouchesInView = NO;
            [cell.contentView addGestureRecognizer:press];
        }
    }
    GLQueueEntry *entry = [GLPlayback shared].queue.entries[[self queueIndexForIndexPath:indexPath]];
    GLTrack *track = entry.track;
    cell.plain = GLUsesModernAppearance();
    cell.titleLabel.text = track.title;
    cell.subtitleLabel.text = track.displayArtist;
    cell.current = indexPath.section == 0;
    if (!GLUsesModernAppearance()) {
        [[GLImageLoader shared] showArtOfAlbum:track.albumKey path:track.path points:[GLTrackCell artSize] inLayer:cell.artLayer];
    }
    return cell;
}

- (BOOL)tableView:(UITableView *)tableView canEditRowAtIndexPath:(NSIndexPath *)indexPath {
    return indexPath.section == 1;
}

- (BOOL)tableView:(UITableView *)tableView canMoveRowAtIndexPath:(NSIndexPath *)indexPath {
    return indexPath.section == 1;
}

- (UITableViewCellEditingStyle)tableView:(UITableView *)tableView editingStyleForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (GLUsesModernAppearance()) return UITableViewCellEditingStyleNone;
    return indexPath.section == 1 ? UITableViewCellEditingStyleDelete : UITableViewCellEditingStyleNone;
}

- (void)longPress:(UILongPressGestureRecognizer *)gesture {
    if (gesture.state != UIGestureRecognizerStateBegan) return;
    NSIndexPath *path = [self.tableView indexPathForRowAtPoint:[gesture locationInView:self.tableView]];
    if (!path || path.section != 1) return;
    GLPlayQueue *queue = [GLPlayback shared].queue;
    NSUInteger index = [self queueIndexForIndexPath:path];
    if (index >= queue.entries.count) return;
    GLQueueEntry *entry = queue.entries[index];
    GLShowChoice(self, entry.track.title, @[@"Remove from Queue", @"Cancel"], 0, 1, ^(NSInteger choice) {
        if (choice < 0) return;
        GLPlayQueue *currentQueue = [GLPlayback shared].queue;
        NSUInteger currentIndex = [currentQueue.entries indexOfObjectIdenticalTo:entry];
        if (currentIndex != NSNotFound && currentIndex > currentQueue.index) {
            [[GLPlayback shared] removeEntryAtIndex:currentIndex];
        }
    });
}

- (BOOL)tableView:(UITableView *)tableView shouldIndentWhileEditingRowAtIndexPath:(NSIndexPath *)indexPath {
    return NO;
}

- (NSIndexPath *)tableView:(UITableView *)tableView targetIndexPathForMoveFromRowAtIndexPath:(NSIndexPath *)source
       toProposedIndexPath:(NSIndexPath *)proposed {
    // A track cannot move above the track that plays now.
    return proposed.section == 0 ? [NSIndexPath indexPathForRow:0 inSection:1] : proposed;
}

- (void)tableView:(UITableView *)tableView moveRowAtIndexPath:(NSIndexPath *)from toIndexPath:(NSIndexPath *)to {
    GLPlayback *playback = [GLPlayback shared];
    [[NSNotificationCenter defaultCenter] removeObserver:self.tableView];
    [playback moveEntryAtIndex:[self queueIndexForIndexPath:from] toIndex:[self queueIndexForIndexPath:to]];
    [[NSNotificationCenter defaultCenter] addObserver:self.tableView selector:@selector(reloadData)
                                                 name:GLPlaybackDidChangeNotification object:nil];
}

- (void)tableView:(UITableView *)tableView commitEditingStyle:(UITableViewCellEditingStyle)style
    forRowAtIndexPath:(NSIndexPath *)indexPath {
    if (style != UITableViewCellEditingStyleDelete) return;
    [[NSNotificationCenter defaultCenter] removeObserver:self.tableView];
    [[GLPlayback shared] removeEntryAtIndex:[self queueIndexForIndexPath:indexPath]];
    [tableView deleteRowsAtIndexPaths:@[ indexPath ] withRowAnimation:UITableViewRowAnimationAutomatic];
    [[NSNotificationCenter defaultCenter] addObserver:self.tableView selector:@selector(reloadData)
                                                 name:GLPlaybackDidChangeNotification object:nil];
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    if (indexPath.section == 1) [[GLPlayback shared] playEntryAtIndex:[self queueIndexForIndexPath:indexPath]];
}

@end
