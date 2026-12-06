#import "GLPlaylistPicker.h"
#import "GLPrompt.h"
#import "GLLibrary.h"

@implementation GLPlaylistPicker

+ (void)askForNameWithTitle:(NSString *)title name:(NSString *)name presenter:(UIViewController *)presenter
                  completion:(void (^)(NSString *name))completion {
    GLShowTextPrompt(presenter, title, @"Name", name, completion);
}

+ (void)addTracks:(NSArray *)tracks presenter:(UIViewController *)presenter {
    NSArray *playlists = [[[GLLibrary shared] playlists]
        filteredArrayUsingPredicate:[NSPredicate predicateWithFormat:@"kind == %d", GLPlaylistUser]];
    NSMutableArray *titles = [NSMutableArray arrayWithObject:@"New Playlist"];
    for (GLPlaylist *playlist in playlists) [titles addObject:playlist.name];
    NSInteger cancelIndex = titles.count;
    [titles addObject:@"Cancel"];
    GLShowChoice(presenter, @"Add to Playlist", titles, -1, cancelIndex, ^(NSInteger index) {
        if (index == 0) {
            [self askForNameWithTitle:@"New Playlist" name:nil presenter:presenter completion:^(NSString *name) {
                GLPlaylist *playlist = [[GLLibrary shared] createPlaylistNamed:name];
                [[GLLibrary shared] addTracks:tracks toPlaylist:playlist];
            }];
        } else if ((NSUInteger)index - 1 < playlists.count) {
            [[GLLibrary shared] addTracks:tracks toPlaylist:playlists[index - 1]];
        }
    });
}

@end
