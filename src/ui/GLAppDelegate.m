#import "GLAppDelegate.h"
#import "GLAlbumViewController.h"
#import "GLArtistViewController.h"
#import "GLAlbumsViewController.h"
#import "GLArtistsViewController.h"
#import "GLDebug.h"
#import "GLFoldersViewController.h"
#import "GLDecoders.h"
#import "GLImport.h"
#import "GLIcons.h"
#import "GLLibrary.h"
#import "GLLibraryUpdater.h"
#import "GLLink.h"
#import "GLLog.h"
#import "GLMoreViewController.h"
#import "GLNavigationController.h"
#import "GLPaths.h"
#import "GLPlayback.h"
#import "GLPrompt.h"
#import "GLPlaylistViewController.h"
#import "GLPlaylistsViewController.h"
#import "GLSearchViewController.h"
#import "GLSettings.h"
#import "GLSongsViewController.h"
#import "GLTabBarController.h"
#import "GLTheme.h"

@interface GLAppDelegate ()
@property (nonatomic, strong) GLTabBarController *tabs;
@property (nonatomic, copy) NSArray *scannedMusicFolders;
@property (nonatomic, copy) NSArray *scannedTabBarItems;
@property (nonatomic, copy) NSDictionary *tabNavigations;
@property (nonatomic) BOOL tabBarRebuildPending;
- (BOOL)isTabBarSettingsVisible;
- (void)tabBarSettingsDidClose;
- (void)applyPendingTabRebuild;
- (BOOL)handleOpenURL:(NSURL *)url;
@end

@implementation GLAppDelegate

- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
    GLLog(@"launch");
    // The new bundle ID has a separate defaults domain. Import the old app's
    // preferences before theme setup so existing Light/Dark and library choices survive.
    [GLSettings shared];
    GLApplyTheme();
    [GLLibrary shared].ignoreArticles = [GLSettings shared].ignoreArticles;
    self.scannedMusicFolders = [GLSettings shared].musicFolders;
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(settingsChanged)
                                                 name:GLSettingsDidChangeNotification object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(themeChanged)
                                                 name:GLThemeDidChangeNotification object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(tabBarSettingsDidClose)
                                                 name:GLTabBarSettingsDidCloseNotification object:nil];

    self.window = [[UIWindow alloc] initWithFrame:[UIScreen mainScreen].bounds];
    self.window.backgroundColor = GLBackgroundColor();
    if (GLUsesModernAppearance()) self.window.tintColor = GLAccentColor();
    self.tabs = [GLTabBarController new];
    self.tabs.delegate = self;
    self.tabNavigations = @{};
    [self rebuildTabs];
    self.window.rootViewController = self.tabs;
    [self.window makeKeyAndVisible];

    [[GLPlayback shared] restore];
    [application beginReceivingRemoteControlEvents];
    [self becomeFirstResponder];
    return YES;
}

- (void)applicationDidEnterBackground:(UIApplication *)application {
    [[GLPlayback shared] save];
}

- (void)applicationWillTerminate:(UIApplication *)application {
    [[GLPlayback shared] save];
}

- (void)applicationDidBecomeActive:(UIApplication *)application {
    // New files can come over USB while the app is away.
    [[GLLibraryUpdater shared] scan];
}

- (void)settingsChanged {
    NSArray *tabBarItems = [GLSettings shared].tabBarItems;
    if (![self.scannedTabBarItems isEqualToArray:tabBarItems]) {
        if ([self isTabBarSettingsVisible]) self.tabBarRebuildPending = YES;
        else [self rebuildTabs];
    }

    NSArray *folders = [GLSettings shared].musicFolders;
    if (![self.scannedMusicFolders isEqualToArray:folders]) {
        self.scannedMusicFolders = folders;
        [[GLLibrary shared] postChange];
        [[GLLibraryUpdater shared] scan];
    }
    if ([GLLibrary shared].ignoreArticles != [GLSettings shared].ignoreArticles) {
        [GLLibrary shared].ignoreArticles = [GLSettings shared].ignoreArticles;
        [[GLLibrary shared] postChange];
    }
}

- (void)themeChanged {
    NSUInteger selectedIndex = self.tabs.selectedIndex;
    // Recreate the screen stacks after the current Settings action sheet closes
    // so every view and UIKit appearance proxy reads the selected palette.
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.3 * NSEC_PER_SEC)),
                   dispatch_get_main_queue(), ^{
        GLApplyTheme();
        self.window.backgroundColor = GLBackgroundColor();
        if (GLUsesModernAppearance()) self.window.tintColor = GLAccentColor();
        self.tabNavigations = @{};
        [self rebuildTabs];
        if (selectedIndex < self.tabs.viewControllers.count) self.tabs.selectedIndex = selectedIndex;
    });
}

- (BOOL)isTabBarSettingsVisible {
    Class settingsClass = NSClassFromString(@"GLTabBarSettingsViewController");
    UINavigationController *navigation = (UINavigationController *)self.tabs.selectedViewController;
    if (!settingsClass || ![navigation isKindOfClass:[UINavigationController class]]) return NO;
    for (UIViewController *viewController in navigation.viewControllers) {
        if ([viewController isKindOfClass:settingsClass]) return YES;
    }
    return NO;
}

- (void)tabBarSettingsDidClose {
    [self applyPendingTabRebuild];
}

- (void)applyPendingTabRebuild {
    if (!self.tabBarRebuildPending || [self isTabBarSettingsVisible]) return;
    self.tabBarRebuildPending = NO;
    [self rebuildTabs];
}

- (void)tabBarController:(UITabBarController *)tabBarController didSelectViewController:(UIViewController *)viewController {
    [self applyPendingTabRebuild];
}

- (UIViewController *)controllerForTab:(NSString *)item {
    if ([item isEqualToString:@"artists"]) return [GLArtistsViewController new];
    if ([item isEqualToString:@"albums"]) return [GLAlbumsViewController new];
    if ([item isEqualToString:@"songs"]) return [GLSongsViewController new];
    if ([item isEqualToString:@"folders"]) return [[GLFoldersViewController alloc] initWithFolder:@""];
    if ([item isEqualToString:@"playlists"]) return [GLPlaylistsViewController new];
    if ([item isEqualToString:@"search"]) return [GLSearchViewController new];
    return nil;
}

- (void)rebuildTabs {
    NSString *selectedItem = nil;
    UIViewController *selected = self.tabs.selectedViewController;
    for (NSString *item in self.tabNavigations) {
        if (self.tabNavigations[item] == selected) { selectedItem = item; break; }
    }

    NSArray *items = [GLSettings shared].tabBarItems;
    NSMutableDictionary *navigationsByItem = [NSMutableDictionary dictionary];
    NSMutableArray *navigations = [NSMutableArray array];
    for (NSString *item in items) {
        UINavigationController *navigation = self.tabNavigations[item];
        if (!navigation) {
            UIViewController *root = [self controllerForTab:item];
            UIBarButtonItem *more;
            if (GLUsesModernAppearance()) {
                more = [[UIBarButtonItem alloc] initWithImage:GLIconImage(GLIconMore, 22, GLAccentColor())
                    style:UIBarButtonItemStylePlain target:self action:@selector(showMore)];
                more.accessibilityLabel = @"More";
            } else {
                more = [[UIBarButtonItem alloc] initWithTitle:@"More"
                    style:UIBarButtonItemStyleBordered target:self action:@selector(showMore)];
            }
            root.navigationItem.rightBarButtonItem = more;
            navigation = [[GLNavigationController alloc] initWithRootViewController:root];
        }
        navigationsByItem[item] = navigation;
        [navigations addObject:navigation];
    }
    self.scannedTabBarItems = items;
    self.tabNavigations = navigationsByItem;
    self.tabs.viewControllers = navigations;
    NSUInteger index = [items indexOfObject:selectedItem ?: @"songs"];
    self.tabs.selectedIndex = index == NSNotFound ? 0 : index;
}

- (NSArray *)hiddenTabItems {
    NSMutableArray *hidden = [NSMutableArray array];
    for (NSString *item in [GLSettings availableTabBarItems]) {
        if (![[GLSettings shared].tabBarItems containsObject:item]) [hidden addObject:item];
    }
    return hidden;
}

- (GLMoreViewController *)pushMoreWithScreen:(NSString *)screenName animated:(BOOL)animated {
    UINavigationController *navigation = (UINavigationController *)self.tabs.selectedViewController;
    GLMoreViewController *more = [[GLMoreViewController alloc] initWithHiddenTabs:[self hiddenTabItems]];
    [navigation pushViewController:more animated:animated];
    if (screenName) [more openScreen:screenName];
    return more;
}

- (void)showMore {
    UINavigationController *navigation = (UINavigationController *)self.tabs.selectedViewController;
    if ([navigation.topViewController isKindOfClass:[GLMoreViewController class]]) return;
    [self pushMoreWithScreen:nil animated:YES];
}

- (BOOL)application:(UIApplication *)application openURL:(NSURL *)url options:(NSDictionary *)options {
    return [self handleOpenURL:url];
}

// Keep the iOS 5.1 delegate entry point while sharing URL handling with the
// iOS 9+ callback above.
- (BOOL)application:(UIApplication *)application openURL:(NSURL *)url sourceApplication:(NSString *)sourceApplication
         annotation:(id)annotation {
    return [self handleOpenURL:url];
}

- (BOOL)handleOpenURL:(NSURL *)url {
    GLLog(@"link %@", url);
    if (url.isFileURL) return [self importFile:url];
    if (GLHandleDebugLink(url, self.tabs)) return YES;
    GLLink *link = GLParseLink(url);
    if (!link) return NO;
    GLPlayback *playback = [GLPlayback shared];
    switch (link.kind) {
        case GLLinkPlay: [self playFolderOfPath:link.path atTime:link.time]; break;
        case GLLinkPause: [playback pause]; break;
        case GLLinkResume: [playback play]; break;
        case GLLinkNext: [playback next]; break;
        case GLLinkPrevious: [playback previous]; break;
        case GLLinkSeek: [playback seekToTime:link.time]; break;
        case GLLinkOpen: [self openScreen:link.name path:link.path]; break;
        case GLLinkSleep:
            if ([link.name isEqualToString:@"end"]) [playback sleepAtEndOfCurrentTrack];
            else [playback sleepAfterSeconds:link.time];
            break;
    }
    return YES;
}

// Another app opened a file in Groovelet. iOS put it in Documents/Inbox.
- (BOOL)importFile:(NSURL *)url {
    NSError *error = nil;
    NSString *path = GLImportFile(url.path, GLMusicDirectory(), &error);
    GLShowAlert(self.tabs, path ? @"Added" : @"Not added",
                path ? [NSString stringWithFormat:@"%@ is in Imported.", path.lastPathComponent]
                     : error.localizedDescription, @"OK");
    if (path) [[GLLibraryUpdater shared] scan];
    return path != nil;
}

// Opens a visible tab, a hidden destination from More, or a detail screen.
- (void)openScreen:(NSString *)name path:(NSString *)path {
    [self.tabs dismissViewControllerAnimated:NO completion:nil];
    NSArray *tabs = [GLSettings shared].tabBarItems;
    NSUInteger tab = [tabs indexOfObject:name];
    if (tab != NSNotFound) {
        self.tabs.selectedIndex = tab;
        [(UINavigationController *)self.tabs.selectedViewController popToRootViewControllerAnimated:NO];
        return;
    }
    if ([[GLSettings availableTabBarItems] containsObject:name]) {
        [self pushMoreWithScreen:name animated:NO];
        return;
    }
    if ([name isEqualToString:@"more"]) {
        [(UINavigationController *)self.tabs.selectedViewController popToRootViewControllerAnimated:NO];
        [self pushMoreWithScreen:nil animated:NO];
        return;
    }
    if ([name isEqualToString:@"player"]) {
        [self.tabs showPlayer];
        return;
    }
    if ([name isEqualToString:@"queue"]) {
        [self.tabs showQueue];
        return;
    }
    if ([@[ @"upload", @"settings" ] containsObject:name]) {
        [(UINavigationController *)self.tabs.selectedViewController popToRootViewControllerAnimated:NO];
        [self pushMoreWithScreen:name animated:NO];
        return;
    }
    if ([name isEqualToString:@"playlist"] && path) {
        GLPlaylist *playlist = [GLPlaylist new];
        playlist.kind = GLPlaylistFile;
        playlist.path = path;
        playlist.name = path.lastPathComponent.stringByDeletingPathExtension;
        NSUInteger playlistTab = [[GLSettings shared].tabBarItems indexOfObject:@"playlists"];
        if (playlistTab != NSNotFound) self.tabs.selectedIndex = playlistTab;
        UINavigationController *navigation = (UINavigationController *)self.tabs.selectedViewController;
        [navigation popToRootViewControllerAnimated:NO];
        if (playlistTab == NSNotFound) [self pushMoreWithScreen:@"playlists" animated:NO];
        navigation = (UINavigationController *)self.tabs.selectedViewController;
        [navigation pushViewController:[[GLPlaylistViewController alloc] initWithPlaylist:playlist] animated:NO];
        return;
    }
    if ([name isEqualToString:@"album"] && path) {
        [self openLibraryItemNamed:name trackPath:path];
    } else if ([name isEqualToString:@"artist"] && path) {
        [self openLibraryItemNamed:name trackPath:path];
    }
}

- (void)openLibraryItemNamed:(NSString *)name trackPath:(NSString *)path {
    if (!path.length) return;
    GLTrack *track = [[GLLibrary shared] trackWithPath:path];
    if (!track) return;
    if ([name isEqualToString:@"album"]) {
        GLAlbum *album = nil;
        for (GLAlbum *candidate in [[GLLibrary shared] albumsOfArtist:track.displayAlbumArtist]) {
            if ([candidate.key isEqualToString:track.albumKey]) album = candidate;
        }
        if (!album) return;
        NSUInteger albumTab = [[GLSettings shared].tabBarItems indexOfObject:@"albums"];
        if (albumTab != NSNotFound) self.tabs.selectedIndex = albumTab;
        UINavigationController *navigation = (UINavigationController *)self.tabs.selectedViewController;
        [navigation popToRootViewControllerAnimated:NO];
        if (albumTab == NSNotFound) [self pushMoreWithScreen:@"albums" animated:NO];
        navigation = (UINavigationController *)self.tabs.selectedViewController;
        [navigation pushViewController:[[GLAlbumViewController alloc] initWithAlbum:album] animated:NO];
    } else if ([name isEqualToString:@"artist"]) {
        GLArtist *artist = nil;
        for (GLArtist *candidate in [[GLLibrary shared] artists]) {
            if ([candidate.name isEqualToString:track.displayAlbumArtist]) { artist = candidate; break; }
        }
        if (!artist) return;
        NSUInteger artistTab = [[GLSettings shared].tabBarItems indexOfObject:@"artists"];
        if (artistTab != NSNotFound) self.tabs.selectedIndex = artistTab;
        UINavigationController *navigation = (UINavigationController *)self.tabs.selectedViewController;
        [navigation popToRootViewControllerAnimated:NO];
        if (artistTab == NSNotFound) [self pushMoreWithScreen:@"artists" animated:NO];
        navigation = (UINavigationController *)self.tabs.selectedViewController;
        [navigation pushViewController:[[GLArtistViewController alloc] initWithArtist:artist] animated:NO];
    }
}

// Plays the audio files of the folder of `path`, from `path`.
- (void)playFolderOfPath:(NSString *)path atTime:(double)seconds {
    NSString *folder = path.stringByDeletingLastPathComponent;
    NSArray *tracks = [[GLLibrary shared] contentOfFolder:folder].tracks;
    if (!tracks.count) {
        // The scan has not seen the folder yet. Use the files on disk.
        NSArray *names = [[NSFileManager defaultManager] contentsOfDirectoryAtPath:GLAbsolutePath(folder) error:NULL];
        NSMutableArray *found = [NSMutableArray array];
        for (NSString *name in [names sortedArrayUsingSelector:@selector(localizedStandardCompare:)]) {
            if (GLIsAudioPath(name)) [found addObject:[GLTrack trackWithPath:[folder stringByAppendingPathComponent:name]]];
        }
        tracks = found;
    }
    NSUInteger start = [[tracks valueForKey:@"path"] indexOfObject:path];
    if (start == NSNotFound) return;
    [[GLPlayback shared] playTracks:tracks startAtIndex:start];
    if (seconds > 0) [[GLPlayback shared] seekToTime:seconds];
}

// The app delegate is the last responder, so the remote control events
// that no view takes come here.
- (BOOL)canBecomeFirstResponder {
    return YES;
}

- (void)remoteControlReceivedWithEvent:(UIEvent *)event {
    [[GLPlayback shared] handleRemoteControlEvent:event];
}

@end
