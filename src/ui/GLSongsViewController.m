#import "GLSongsViewController.h"
#import "GLFormat.h"
#import "GLImageLoader.h"
#import "GLLibrary.h"
#import "GLPlayback.h"
#import "GLTheme.h"
#import "GLIcons.h"

@interface GLSongsViewController ()
@property (nonatomic, strong) UIButton *shuffleButton;
@property (nonatomic, strong) UISearchBar *songsSearchBar;
@property (nonatomic) BOOL searchExpanded;
@end

@implementation GLSongsViewController

- (instancetype)init {
    if ((self = [super init])) {
        self.title = @"Songs";
        self.tabBarItem.image = [UIImage imageNamed:@"Tab-songs.png"];
    }
    return self;
}

- (UIView *)tableHeaderViewForSearchBar:(UISearchBar *)searchBar {
    self.songsSearchBar = searchBar;
    CGFloat width = MAX(320, self.tableView.bounds.size.width);
    CGFloat searchHeight = searchBar.bounds.size.height;
    UIView *header = [[UIView alloc] initWithFrame:CGRectMake(0, 0, width, searchHeight)];
    header.backgroundColor = GLBackgroundColor();
    BOOL modern = GLUsesModernAppearance();
    if (!modern) {
        // Draw the classic chrome across the whole row, including behind Shuffle.
        UIToolbar *chrome = [[UIToolbar alloc] initWithFrame:header.bounds];
        chrome.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
        chrome.barStyle = searchBar.barStyle;
        chrome.tintColor = GLBarColor();
        chrome.userInteractionEnabled = NO;
        [header addSubview:chrome];

        UIGraphicsBeginImageContextWithOptions(CGSizeMake(1, 1), NO, 0);
        searchBar.backgroundImage = UIGraphicsGetImageFromCurrentImageContext();
        UIGraphicsEndImageContext();
    }
    CGFloat searchWidth = self.searchExpanded ? width - 24 : width - 124;
    searchBar.frame = CGRectMake(12, 0, searchWidth, searchHeight);
    [header addSubview:searchBar];

    if (!self.shuffleButton) {
        self.shuffleButton = [UIButton buttonWithType:UIButtonTypeCustom];
        [self.shuffleButton addTarget:self action:@selector(shuffleAll) forControlEvents:UIControlEventTouchUpInside];
    }
    self.shuffleButton.frame = self.searchExpanded ? CGRectZero : CGRectMake(width - 104, (searchHeight - 32) / 2, 92, 32);
    self.shuffleButton.hidden = self.searchExpanded;
    self.shuffleButton.backgroundColor = modern ? GLAccentColor() : GLSurfaceColor();
    self.shuffleButton.layer.cornerRadius = modern ? 16 : 6;
    self.shuffleButton.layer.borderWidth = modern ? 0 : 1;
    self.shuffleButton.layer.borderColor = GLSeparatorColor().CGColor;
    self.shuffleButton.titleLabel.font = GLBoldFont(12);
    [self.shuffleButton setTitle:@"Shuffle" forState:UIControlStateNormal];
    UIColor *shuffleColor = modern ? GLBackgroundColor() : GLTextColor();
    [self.shuffleButton setTitleColor:shuffleColor forState:UIControlStateNormal];
    UIColor *shuffleIconColor = modern ? shuffleColor : GLAccentColor();
    [self.shuffleButton setImage:GLIconImage(GLIconShuffle, 15, shuffleIconColor) forState:UIControlStateNormal];
    self.shuffleButton.imageEdgeInsets = UIEdgeInsetsMake(0, -5, 0, 3);
    self.shuffleButton.accessibilityLabel = @"Shuffle all songs";
    [header addSubview:self.shuffleButton];
    return header;
}

- (CGFloat)searchBarWidthForAvailableWidth:(CGFloat)width {
    return self.searchExpanded ? width - 24 : width - 124;
}

- (BOOL)startsWithSearchBarVisible {
    return YES;
}

- (void)refreshSongsHeader {
    CGPoint offset = self.tableView.contentOffset;
    self.tableView.tableHeaderView = [self tableHeaderViewForSearchBar:self.songsSearchBar];
    [self.tableView setContentOffset:offset animated:NO];
}

- (void)searchBarTextDidBeginEditing:(UISearchBar *)searchBar {
    [super searchBarTextDidBeginEditing:searchBar];
    if (!self.searchExpanded) {
        self.searchExpanded = YES;
        [self refreshSongsHeader];
    }
}

- (void)searchBarTextDidEndEditing:(UISearchBar *)searchBar {
    [super searchBarTextDidEndEditing:searchBar];
    if (self.searchExpanded) {
        self.searchExpanded = NO;
        [self refreshSongsHeader];
    }
}

- (void)shuffleAll {
    [[GLPlayback shared] shuffleTracks:[[GLLibrary shared] allTracks]];
}

- (NSArray *)loadItems {
    return [[GLLibrary shared] allTracks];
}

- (NSString *)sortKeyForItem:(GLTrack *)track {
    return track.sortKey ?: @"";
}

- (NSString *)searchTextForItem:(GLTrack *)track {
    return [NSString stringWithFormat:@"%@ %@ %@", track.title, track.displayArtist, track.displayAlbum];
}

- (void)configureCell:(GLTrackCell *)cell forItem:(GLTrack *)track {
    cell.titleLabel.text = track.title;
    cell.subtitleLabel.text = track.displayArtist;
    cell.timeLabel.text = GLTimeText(track.duration);
    cell.current = [[GLPlayback shared].currentTrack.path isEqualToString:track.path];
    [[GLImageLoader shared] showArtOfAlbum:track.albumKey path:track.path points:[GLTrackCell artSize] inLayer:cell.artLayer];
}

- (void)didSelectItem:(GLTrack *)track {
    NSArray *tracks = self.visibleItems;
    [[GLPlayback shared] playTracks:tracks startAtIndex:[tracks indexOfObjectIdenticalTo:track]];
}

- (NSString *)emptyText {
    return @"No music yet.\n\nCopy files into Media/Groovelet over USB, or use Upload in More.";
}

- (BOOL)showsCurrentTrack {
    return YES;
}

@end
