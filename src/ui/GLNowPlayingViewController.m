#import "GLNowPlayingViewController.h"
#import <MediaPlayer/MediaPlayer.h>
#import "GLFormat.h"
#import "GLIcons.h"
#import "GLImageLoader.h"
#import "GLLibrary.h"
#import "GLNavigationController.h"
#import "GLPlayback.h"
#import "GLQueueViewController.h"
#import "GLSettings.h"
#import "GLAppDelegate.h"
#import "GLPaths.h"
#import "GLTheme.h"
#import "GLPrompt.h"

static UIFont *GLPlayerFont(CGFloat size, BOOL bold) {
    if (GLUsesModernAppearance()) return bold ? GLBoldFont(size) : GLFont(size);
    return [UIFont fontWithName:(bold ? @"HelveticaNeue-Bold" : @"HelveticaNeue") size:size]
        ?: (bold ? [UIFont boldSystemFontOfSize:size] : [UIFont systemFontOfSize:size]);
}

static UIColor *GLPlayerAccentColor(void) {
    return GLAccentColor();
}

@interface GLNowPlayingViewController ()
@property (nonatomic, strong) UIImageView *background;
@property (nonatomic, strong) CALayer *art;
@property (nonatomic, strong) UILabel *titleLabel;
@property (nonatomic, strong) UIButton *artistButton;
@property (nonatomic, strong) UIButton *albumButton;
@property (nonatomic, strong) UISlider *scrubber;
@property (nonatomic, strong) UILabel *elapsedLabel;
@property (nonatomic, strong) UILabel *remainingLabel;
@property (nonatomic, strong) UIButton *playButton;
@property (nonatomic, strong) UIButton *shuffleButton;
@property (nonatomic, strong) UIButton *repeatButton;
@property (nonatomic, strong) NSTimer *timer;
@property (nonatomic, copy) NSString *artKey;
@property (nonatomic, copy) NSString *favoritePath;
@property (nonatomic) BOOL scrubbing;
@property (nonatomic, strong) UILabel *headingLabel;
@property (nonatomic, strong) UIButton *closeButton;
@property (nonatomic, strong) UIButton *queueButton;
@property (nonatomic, strong) UIButton *moreButton;
@property (nonatomic, strong) UIButton *previousButton;
@property (nonatomic, strong) UIButton *nextButton;
@property (nonatomic, strong) UIButton *rewindButton;
@property (nonatomic, strong) UIButton *fastForwardButton;
@property (nonatomic, strong) UIButton *heartButton;
@property (nonatomic, strong) CALayer *artShadow;
@property (nonatomic, strong) UIView *classicHeader;
@property (nonatomic, strong) UIView *classicBackdropTint;
@property (nonatomic, strong) CAGradientLayer *classicHeaderGradient;
@property (nonatomic, strong) UIView *airPlayPanel;
@property (nonatomic, strong) UIView *airPlayDimmer;
@end

@implementation GLNowPlayingViewController

- (UIButton *)buttonWithIcon:(GLIcon)icon size:(CGFloat)size frame:(CGRect)frame action:(SEL)action {
    UIButton *button = [UIButton buttonWithType:UIButtonTypeCustom];
    button.frame = frame;
    [button setImage:GLIconImage(icon, size, GLTextColor()) forState:UIControlStateNormal];
    switch (icon) {
        case GLIconPlay: button.accessibilityLabel = @"Play"; break;
        case GLIconPause: button.accessibilityLabel = @"Pause"; break;
        case GLIconNext: button.accessibilityLabel = @"Next track"; break;
        case GLIconPrevious: button.accessibilityLabel = @"Previous track"; break;
        case GLIconShuffle: button.accessibilityLabel = @"Shuffle"; break;
        case GLIconRepeat: button.accessibilityLabel = @"Repeat"; break;
        case GLIconRepeatOne: button.accessibilityLabel = @"Repeat one"; break;
        case GLIconQueue: button.accessibilityLabel = @"Queue"; break;
        case GLIconTimer: button.accessibilityLabel = @"Sleep timer"; break;
        case GLIconClose: button.accessibilityLabel = @"Close player"; break;
        case GLIconMore: button.accessibilityLabel = @"More"; break;
        case GLIconHeart: button.accessibilityLabel = @"Add to Favorites"; break;
        case GLIconSeekBack: button.accessibilityLabel = @"Rewind 7 seconds"; break;
        case GLIconSeekForward: button.accessibilityLabel = @"Forward 7 seconds"; break;
    }
    button.showsTouchWhenHighlighted = YES;
    [button addTarget:self action:action forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:button];
    return button;
}

- (UILabel *)labelWithFrame:(CGRect)frame font:(UIFont *)font color:(UIColor *)color {
    UILabel *label = [[UILabel alloc] initWithFrame:frame];
    label.font = font;
    label.textColor = color;
    label.backgroundColor = [UIColor clearColor];
    label.textAlignment = 1;
    [self.view addSubview:label];
    return label;
}

- (UIButton *)textButtonWithFrame:(CGRect)frame action:(SEL)action {
    UIButton *button = [UIButton buttonWithType:UIButtonTypeCustom];
    button.frame = frame;
    button.titleLabel.font = GLFont(13);
    button.titleLabel.textAlignment = NSTextAlignmentCenter;
    button.contentHorizontalAlignment = UIControlContentHorizontalAlignmentCenter;
    button.titleLabel.lineBreakMode = NSLineBreakByTruncatingTail;
    [button setTitleColor:GLSecondaryTextColor() forState:UIControlStateNormal];
    [button addTarget:self action:action forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:button];
    return button;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = GLBackgroundColor();
    self.background = [[UIImageView alloc] initWithFrame:self.view.bounds];
    self.background.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    self.background.contentMode = UIViewContentModeScaleAspectFill;
    self.background.clipsToBounds = YES;
    [self.view addSubview:self.background];

    self.classicBackdropTint = [[UIView alloc] initWithFrame:self.view.bounds];
    self.classicBackdropTint.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    self.classicBackdropTint.backgroundColor = [UIColor colorWithWhite:0 alpha:0.28];
    [self.view addSubview:self.classicBackdropTint];

    self.classicHeader = [[UIView alloc] initWithFrame:CGRectZero];
    self.classicHeader.userInteractionEnabled = NO;
    self.classicHeaderGradient = [CAGradientLayer layer];
    self.classicHeaderGradient.colors = @[
        (id)[UIColor colorWithWhite:0.29 alpha:0.98].CGColor,
        (id)[UIColor colorWithWhite:0.10 alpha:0.99].CGColor
    ];
    self.classicHeaderGradient.locations = @[ @0, @1 ];
    [self.classicHeader.layer addSublayer:self.classicHeaderGradient];
    UIView *headerEdge = [[UIView alloc] initWithFrame:CGRectZero];
    headerEdge.tag = 9001;
    [self.classicHeader addSubview:headerEdge];
    [self.view addSubview:self.classicHeader];

    self.closeButton = [self buttonWithIcon:GLIconClose size:24 frame:CGRectMake(4, 2, 44, 44) action:@selector(close)];
    self.headingLabel = [self labelWithFrame:CGRectMake(60, 14, 200, 18) font:GLBoldFont(12)
                                       color:GLSecondaryTextColor()];
    self.queueButton = [self buttonWithIcon:GLIconQueue size:24 frame:CGRectMake(272, 2, 44, 44) action:@selector(showQueue)];
    self.moreButton = [self buttonWithIcon:GLIconMore size:24 frame:CGRectMake(272, 2, 44, 44)
                                    action:@selector(showPlayerActions)];
    [self.moreButton setImage:GLIconImage(GLIconMore, 24, GLAccentColor()) forState:UIControlStateNormal];

    self.art = [CALayer layer];
    // Layout is updated from the actual view bounds for both 3.5 and 4 inch screens.
    self.art.frame = CGRectMake(60, 48, 200, 200);
    self.art.contentsGravity = kCAGravityResizeAspectFill;
    self.art.masksToBounds = YES;
    self.art.cornerRadius = GLUsesModernAppearance() ? 2 : 6;
    self.art.actions = @{ @"contents": [NSNull null] };
    CALayer *shadow = [CALayer layer];
    shadow.frame = self.art.frame;
    shadow.backgroundColor = [UIColor blackColor].CGColor;
    shadow.cornerRadius = 6;
    shadow.shadowColor = [UIColor blackColor].CGColor;
    shadow.shadowOpacity = GLUsesModernAppearance() ? 0 : 0.6;
    shadow.shadowRadius = 12;
    shadow.shadowOffset = CGSizeMake(0, 6);
    shadow.shadowPath = [UIBezierPath bezierPathWithRoundedRect:CGRectMake(0, 0, 200, 200) cornerRadius:6].CGPath;
    [self.view.layer addSublayer:shadow];
    self.artShadow = shadow;
    [self.view.layer addSublayer:self.art];

    self.titleLabel = [self labelWithFrame:CGRectMake(20, 262, 280, 24)
                                      font:GLPlayerFont(GLUsesModernAppearance() ? 21 : 18, YES) color:GLTextColor()];
    self.artistButton = [self textButtonWithFrame:CGRectMake(20, 286, 136, 20) action:@selector(openArtist)];
    self.albumButton = [self textButtonWithFrame:CGRectMake(164, 286, 136, 20) action:@selector(openAlbum)];

    self.scrubber = [[UISlider alloc] initWithFrame:CGRectMake(20, 314, 280, 24)];
    [self.scrubber setThumbImage:GLThumbImage(12, GLTextColor()) forState:UIControlStateNormal];
    [self.scrubber setThumbImage:GLThumbImage(16, GLTextColor()) forState:UIControlStateHighlighted];
    [self.scrubber setMinimumTrackImage:GLBarImage(GLPlayerAccentColor()) forState:UIControlStateNormal];
    UIColor *trackColor = GLUsesDarkAppearance() ? [UIColor colorWithWhite:1 alpha:0.25]
                                                  : [UIColor colorWithWhite:0 alpha:0.16];
    [self.scrubber setMaximumTrackImage:GLBarImage(trackColor) forState:UIControlStateNormal];
    [self.scrubber addTarget:self action:@selector(scrubBegan) forControlEvents:UIControlEventTouchDown];
    [self.scrubber addTarget:self action:@selector(scrubMoved) forControlEvents:UIControlEventValueChanged];
    [self.scrubber addTarget:self action:@selector(scrubEnded)
            forControlEvents:UIControlEventTouchUpInside | UIControlEventTouchUpOutside | UIControlEventTouchCancel];
    [self.view addSubview:self.scrubber];
    self.elapsedLabel = [self labelWithFrame:CGRectMake(20, 338, 80, 14) font:GLFont(11) color:GLSecondaryTextColor()];
    self.elapsedLabel.textAlignment = 0;
    self.remainingLabel = [self labelWithFrame:CGRectMake(220, 338, 80, 14) font:GLFont(11)
                                         color:GLSecondaryTextColor()];
    self.remainingLabel.textAlignment = 2;

    CGFloat row = 360;
    self.shuffleButton = [self buttonWithIcon:GLIconShuffle size:20 frame:CGRectMake(14, row + 4, 44, 44)
                                       action:@selector(toggleShuffle)];
    self.previousButton = [self buttonWithIcon:GLIconPrevious size:28 frame:CGRectMake(72, row, 52, 52) action:@selector(previous)];
    self.playButton = [self buttonWithIcon:GLIconPlay size:40 frame:CGRectMake(130, row - 4, 60, 60)
                                    action:@selector(togglePlay)];
    self.nextButton = [self buttonWithIcon:GLIconNext size:28 frame:CGRectMake(196, row, 52, 52) action:@selector(next)];
    self.repeatButton = [self buttonWithIcon:GLIconRepeat size:20 frame:CGRectMake(262, row + 4, 44, 44)
                                      action:@selector(cycleRepeat)];
    self.rewindButton = [self buttonWithIcon:GLIconSeekBack size:22 frame:CGRectZero action:@selector(rewindSeven)];
    self.fastForwardButton = [self buttonWithIcon:GLIconSeekForward size:22 frame:CGRectZero action:@selector(forwardSeven)];
    self.heartButton = [self buttonWithIcon:GLIconHeart size:22 frame:CGRectZero action:@selector(toggleFavorite)];

    self.shuffleButton.hidden = NO;
    self.repeatButton.hidden = NO;
    self.queueButton.hidden = NO;
    self.moreButton.hidden = NO;
    self.heartButton.hidden = NO;
    self.headingLabel.text = @"NOW PLAYING";
    self.headingLabel.font = GLPlayerFont(GLUsesModernAppearance() ? 11 : 12, YES);

    UISwipeGestureRecognizer *swipe = [[UISwipeGestureRecognizer alloc] initWithTarget:self action:@selector(close)];
    swipe.direction = UISwipeGestureRecognizerDirectionDown;
    [self.view addGestureRecognizer:swipe];

    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(update)
                                                 name:GLPlaybackDidChangeNotification object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(applyTheme)
                                                 name:GLThemeDidChangeNotification object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(settingsChanged)
                                                 name:GLSettingsDidChangeNotification object:nil];
    [self applyTheme];
    [self layoutPlayer];
    [self update];
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    [self layoutPlayer];
}

- (void)layoutPlayer {
    CGFloat width = self.view.bounds.size.width;
    CGFloat height = self.view.bounds.size.height;
    if (width <= 0 || height <= 0) return;
    if (self.airPlayDimmer) self.airPlayDimmer.frame = self.view.bounds;
    if (self.airPlayPanel) self.airPlayPanel.frame = CGRectMake((width - 190) / 2, height - 126, 190, 54);
    UIApplication *application = [UIApplication sharedApplication];
    CGFloat statusInset = GLUsesModernAppearance() && !application.statusBarHidden ? application.statusBarFrame.size.height : 0;
    self.classicHeader.frame = CGRectMake(0, statusInset, width, 44);
    self.classicHeaderGradient.frame = self.classicHeader.bounds;
    UIView *headerEdge = [self.classicHeader viewWithTag:9001];
    headerEdge.frame = CGRectMake(0, 43, width, 1);
    CGFloat artTop = statusInset + 44;
    CGFloat side = 20;
    CGFloat secondaryY = height - 66;
    CGFloat controlsY = secondaryY - 64 - 12;
    CGFloat scrubY = controlsY - 72;
    CGFloat titleY = scrubY - 56;
    CGFloat artSize = MIN(MIN(width - 96, (height - statusInset) * 0.42), titleY - artTop - 10);
    self.art.frame = CGRectMake((width - artSize) / 2, artTop, artSize, artSize);
    self.artShadow.frame = self.art.frame;
    self.artShadow.shadowPath = [UIBezierPath bezierPathWithRoundedRect:CGRectMake(0, 0, artSize, artSize)
                                                               cornerRadius:6].CGPath;
    self.titleLabel.frame = CGRectMake(side, titleY, width - side * 2, 24);
    CGFloat metadataGap = 10;
    CGFloat maxMetadataWidth = (width - side * 2 - metadataGap) / 2;
    NSString *artist = [self.artistButton titleForState:UIControlStateNormal] ?: @"";
    NSString *album = [self.albumButton titleForState:UIControlStateNormal] ?: @"";
    CGFloat artistWidth = MIN(maxMetadataWidth, [artist sizeWithFont:self.artistButton.titleLabel.font].width + 4);
    CGFloat albumWidth = MIN(maxMetadataWidth, [album sizeWithFont:self.albumButton.titleLabel.font].width + 4);
    CGFloat metadataWidth = artistWidth + metadataGap + albumWidth;
    CGFloat metadataX = (width - metadataWidth) / 2;
    self.artistButton.frame = CGRectMake(metadataX, titleY + 22, artistWidth, 20);
    self.albumButton.frame = CGRectMake(metadataX + artistWidth + metadataGap, titleY + 22, albumWidth, 20);
    self.scrubber.frame = CGRectMake(side, scrubY, width - side * 2, 24);
    self.elapsedLabel.frame = CGRectMake(side, scrubY + 24, 80, 16);
    self.remainingLabel.frame = CGRectMake(width - side - 80, scrubY + 24, 80, 16);
    BOOL skips = [GLSettings shared].showsSevenSecondSkipButtons;
    self.rewindButton.frame = skips ? CGRectMake(width * 0.10 - 22, controlsY + 4, 44, 48) : CGRectZero;
    self.rewindButton.hidden = !skips;
    self.previousButton.frame = skips ? CGRectMake(width * 0.30 - 24, controlsY + 4, 48, 48)
                                      : CGRectMake(width / 2 - 106, controlsY + 4, 48, 48);
    self.playButton.frame = CGRectMake((width - 64) / 2, controlsY - 4, 64, 64);
    self.nextButton.frame = skips ? CGRectMake(width * 0.70 - 24, controlsY + 4, 48, 48)
                                  : CGRectMake(width / 2 + 58, controlsY + 4, 48, 48);
    self.fastForwardButton.frame = skips ? CGRectMake(width * 0.90 - 22, controlsY + 4, 44, 48) : CGRectZero;
    self.fastForwardButton.hidden = !skips;
    BOOL modern = GLUsesModernAppearance();
    self.classicBackdropTint.hidden = modern;
    self.playButton.backgroundColor = [UIColor clearColor];
    [self.playButton setBackgroundImage:nil forState:UIControlStateNormal];
    [self.playButton setBackgroundImage:nil forState:UIControlStateHighlighted];
    self.playButton.layer.cornerRadius = 0;
    self.playButton.layer.borderWidth = 0;
    self.playButton.layer.shadowOpacity = 0;
    self.playButton.clipsToBounds = NO;
    NSArray *transportButtons = @[ self.previousButton, self.nextButton, self.rewindButton, self.fastForwardButton ];
    for (UIButton *button in transportButtons) {
        button.backgroundColor = [UIColor clearColor];
        button.layer.cornerRadius = 0;
        button.layer.borderWidth = 0;
        button.layer.shadowOpacity = 0;
    }
    self.shuffleButton.frame = CGRectMake(width * 0.10 - 22, secondaryY, 44, 44);
    self.queueButton.frame = CGRectMake(width * 0.30 - 22, secondaryY, 44, 44);
    self.heartButton.frame = CGRectMake(width * 0.50 - 22, secondaryY, 44, 44);
    self.repeatButton.frame = CGRectMake(width * 0.70 - 22, secondaryY, 44, 44);
    self.moreButton.frame = CGRectMake(width * 0.90 - 22, secondaryY, 44, 44);
    self.headingLabel.frame = CGRectMake(60, statusInset + 13, width - 120, 18);
    self.closeButton.frame = CGRectMake(4, statusInset + 2, 44, 44);
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    self.timer = [NSTimer scheduledTimerWithTimeInterval:0.5 target:self selector:@selector(updateTime) userInfo:nil
                                                 repeats:YES];
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    [self.timer invalidate];
    self.timer = nil;
}

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

- (void)applyTheme {
    self.view.backgroundColor = GLBackgroundColor();
    self.background.backgroundColor = GLBackgroundColor();
    BOOL modern = GLUsesModernAppearance();
    if (modern) self.background.image = nil;
    self.classicHeader.hidden = modern;
    self.classicHeader.backgroundColor = [UIColor clearColor];
    UIView *headerEdge = [self.classicHeader viewWithTag:9001];
    headerEdge.backgroundColor = [UIColor colorWithWhite:1 alpha:0.18];
    self.headingLabel.textColor = modern ? GLSecondaryTextColor() : GLTextColor();
    self.titleLabel.textColor = GLTextColor();
    UIColor *metadataColor = modern ? GLSecondaryTextColor() : GLAccentColor();
    [self.artistButton setTitleColor:metadataColor forState:UIControlStateNormal];
    [self.albumButton setTitleColor:metadataColor forState:UIControlStateNormal];
    self.artistButton.titleLabel.font = GLPlayerFont(modern ? 13 : 14, NO);
    self.albumButton.titleLabel.font = GLPlayerFont(modern ? 13 : 14, NO);
    [self.scrubber setThumbImage:GLThumbImage(12, GLTextColor()) forState:UIControlStateNormal];
    [self.scrubber setThumbImage:GLThumbImage(16, GLTextColor()) forState:UIControlStateHighlighted];
    [self.scrubber setMinimumTrackImage:GLBarImage(GLPlayerAccentColor()) forState:UIControlStateNormal];
    UIColor *trackColor = GLUsesDarkAppearance() ? [UIColor colorWithWhite:1 alpha:0.25]
                                                  : [UIColor colorWithWhite:0 alpha:0.16];
    [self.scrubber setMaximumTrackImage:GLBarImage(trackColor) forState:UIControlStateNormal];
    [self layoutPlayer];
    [self update];
}

- (void)settingsChanged {
    [self layoutPlayer];
}

- (UIInterfaceOrientationMask)supportedInterfaceOrientations {
    return UIInterfaceOrientationMaskPortrait;
}

#pragma mark Updates

- (void)update {
    GLPlayback *playback = [GLPlayback shared];
    GLTrack *track = playback.currentTrack;
    if (!track) {
        [self close];
        return;
    }
    self.titleLabel.text = track.title;
    [self.artistButton setTitle:track.displayAlbumArtist forState:UIControlStateNormal];
    [self.albumButton setTitle:track.displayAlbum forState:UIControlStateNormal];
    [self layoutPlayer];
    CGFloat playGlyphSize = GLUsesModernAppearance() ? 40 : 42;
    [self.playButton setImage:GLIconImage(playback.playing ? GLIconPause : GLIconPlay, playGlyphSize, GLTextColor())
                     forState:UIControlStateNormal];
    [self.rewindButton setImage:GLIconImage(GLIconSeekBack, 22, GLTextColor()) forState:UIControlStateNormal];
    [self.fastForwardButton setImage:GLIconImage(GLIconSeekForward, 22, GLTextColor()) forState:UIControlStateNormal];
    self.playButton.accessibilityLabel = playback.playing ? @"Pause" : @"Play";
    UIColor *off = GLUsesModernAppearance() ? GLSecondaryTextColor() : [UIColor colorWithWhite:1 alpha:0.48];
    UIColor *accent = GLPlayerAccentColor();
    [self.shuffleButton setImage:GLIconImage(GLIconShuffle, 20, playback.shuffle ? accent : off)
                        forState:UIControlStateNormal];
    self.shuffleButton.accessibilityLabel = playback.shuffle ? @"Shuffle on" : @"Shuffle off";
    GLIcon repeatIcon = playback.repeat == GLRepeatOne ? GLIconRepeatOne : GLIconRepeat;
    [self.repeatButton setImage:GLIconImage(repeatIcon, 20, playback.repeat != GLRepeatOff ? accent : off)
                       forState:UIControlStateNormal];
    self.repeatButton.accessibilityLabel = playback.repeat == GLRepeatOff ? @"Repeat off" :
        (playback.repeat == GLRepeatOne ? @"Repeat one" : @"Repeat all");
    BOOL sleeping = playback.sleepDate || playback.sleepAtEndOfTrack;
    if (![self.artKey isEqualToString:track.albumKey]) {
        self.artKey = track.albumKey;
        [[GLImageLoader shared] showArtOfAlbum:track.albumKey path:track.path points:240 inLayer:self.art];
        if (!GLUsesModernAppearance()) {
            NSString *key = track.albumKey;
            [[GLImageLoader shared] loadBackgroundOfAlbum:key path:track.path completion:^(UIImage *image) {
                if (![self.artKey isEqualToString:key]) return;
                [UIView transitionWithView:self.background duration:0.3
                                   options:UIViewAnimationOptionTransitionCrossDissolve
                                animations:^{ self.background.image = image; } completion:nil];
            }];
        }
    }
    [self.moreButton setImage:GLIconImage(GLIconMore, 24, sleeping ? accent : off)
                     forState:UIControlStateNormal];
    if (![self.favoritePath isEqualToString:track.path]) {
        self.favoritePath = track.path;
        [self updateFavoriteButton];
    }
    [self updateTime];
}

- (GLPlaylist *)favoritesPlaylistCreatingIfNeeded:(BOOL)create {
    for (GLPlaylist *playlist in [[GLLibrary shared] playlists]) {
        if (playlist.kind == GLPlaylistUser && [playlist.name caseInsensitiveCompare:@"Favorites"] == NSOrderedSame) {
            return playlist;
        }
    }
    return create ? [[GLLibrary shared] createPlaylistNamed:@"Favorites"] : nil;
}

- (BOOL)isCurrentTrackFavorite {
    GLTrack *track = [GLPlayback shared].currentTrack;
    GLPlaylist *playlist = [self favoritesPlaylistCreatingIfNeeded:NO];
    if (!track || !playlist) return NO;
    for (GLTrack *favorite in [[GLLibrary shared] tracksOfPlaylist:playlist musicDirectory:GLMusicDirectory()]) {
        if ([favorite.path isEqualToString:track.path]) return YES;
    }
    return NO;
}

- (void)updateFavoriteButton {
    BOOL favorite = [self isCurrentTrackFavorite];
    UIColor *off = GLUsesModernAppearance() ? GLSecondaryTextColor() : [UIColor colorWithWhite:1 alpha:0.48];
    [self.heartButton setImage:GLIconImage(GLIconHeart, 22, favorite ? GLPlayerAccentColor() : off)
                      forState:UIControlStateNormal];
    self.heartButton.accessibilityLabel = favorite ? @"Remove from Favorites" : @"Add to Favorites";
}

- (void)updateTime {
    GLPlayback *playback = [GLPlayback shared];
    if (playback.sleepAtEndOfTrack) {
        self.headingLabel.text = @"SLEEP AT THE END OF THE TRACK";
    } else if (playback.sleepDate) {
        long minutes = lround(ceil([playback.sleepDate timeIntervalSinceNow] / 60));
        self.headingLabel.text = [NSString stringWithFormat:@"SLEEP IN %ld MIN", MAX(1L, minutes)];
    } else {
        self.headingLabel.text = @"NOW PLAYING";
    }
    if (self.scrubbing) return;
    double duration = playback.duration;
    self.scrubber.maximumValue = duration > 0 ? duration : 1;
    self.scrubber.value = playback.currentTime;
    [self showTime:playback.currentTime duration:duration];
}

- (void)showTime:(double)time duration:(double)duration {
    self.elapsedLabel.text = GLTimeText(time);
    self.remainingLabel.text = [@"-" stringByAppendingString:GLTimeText(MAX(0, duration - time))];
}

#pragma mark Actions

- (void)close {
    [self.presentingViewController dismissViewControllerAnimated:YES completion:nil];
}

- (void)togglePlay {
    [[GLPlayback shared] togglePlay];
}

- (void)next {
    [[GLPlayback shared] next];
}

- (void)previous {
    [[GLPlayback shared] previous];
}

- (void)rewindSeven {
    GLPlayback *playback = [GLPlayback shared];
    [playback seekToTime:MAX(0, playback.currentTime - 7)];
}

- (void)forwardSeven {
    GLPlayback *playback = [GLPlayback shared];
    [playback seekToTime:MIN(playback.duration, playback.currentTime + 7)];
}

- (void)toggleFavorite {
    GLTrack *track = [GLPlayback shared].currentTrack;
    if (!track) return;
    GLPlaylist *playlist = [self favoritesPlaylistCreatingIfNeeded:YES];
    NSArray *tracks = [[GLLibrary shared] tracksOfPlaylist:playlist musicDirectory:GLMusicDirectory()];
    BOOL exists = NO;
    NSMutableArray *remaining = [NSMutableArray array];
    for (GLTrack *favorite in tracks) {
        if ([favorite.path isEqualToString:track.path]) exists = YES;
        else [remaining addObject:favorite];
    }
    if (exists) {
        [[GLLibrary shared] setTracks:remaining ofPlaylist:playlist];
    } else {
        [[GLLibrary shared] addTracks:@[ track ] toPlaylist:playlist];
    }
    [[GLLibrary shared] postChange];
    [self updateFavoriteButton];
}

- (void)openLibraryItemNamed:(NSString *)name {
    NSString *path = [GLPlayback shared].currentTrack.path;
    if (!path.length) return;
    [self.presentingViewController dismissViewControllerAnimated:YES completion:^{
        GLAppDelegate *delegate = (GLAppDelegate *)[UIApplication sharedApplication].delegate;
        [delegate openLibraryItemNamed:name trackPath:path];
    }];
}

- (void)openArtist { [self openLibraryItemNamed:@"artist"]; }
- (void)openAlbum { [self openLibraryItemNamed:@"album"]; }

- (void)toggleShuffle {
    GLPlayback *playback = [GLPlayback shared];
    playback.shuffle = !playback.shuffle;
}

- (void)cycleRepeat {
    GLPlayback *playback = [GLPlayback shared];
    playback.repeat = (playback.repeat + 1) % 3;
}

- (void)showQueue {
    if (self.presentedViewController) return;
    GLNavigationController *navigation =
        [[GLNavigationController alloc] initWithRootViewController:[GLQueueViewController new]];
    [self presentViewController:navigation animated:YES completion:nil];
}

- (void)chooseSleep {
    NSArray *titles = @[@"Off", @"15 Minutes", @"30 Minutes", @"45 Minutes", @"1 Hour", @"End of Track", @"Cancel"];
    GLShowChoice(self, @"Sleep Timer", titles, -1, 6, ^(NSInteger index) {
        [self chooseSleepAtIndex:index];
    });
}

- (void)showPlayerActions {
    GLShowChoice(self, @"Player", @[@"AirPlay", @"Sleep Timer", @"Cancel"], -1, 2, ^(NSInteger index) {
        if (index == 0) {
            [self showAirPlayPicker];
        } else if (index == 1) {
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.25 * NSEC_PER_SEC)),
                           dispatch_get_main_queue(), ^{ [self chooseSleep]; });
        }
    });
}

- (void)showAirPlayPicker {
    if (self.airPlayPanel) return;
    CGFloat width = self.view.bounds.size.width;
    CGFloat height = self.view.bounds.size.height;
    UIView *dimmer = [[UIView alloc] initWithFrame:self.view.bounds];
    dimmer.backgroundColor = [UIColor colorWithWhite:0 alpha:0.18];
    dimmer.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    UIButton *outside = [UIButton buttonWithType:UIButtonTypeCustom];
    outside.frame = dimmer.bounds;
    outside.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    [outside addTarget:self action:@selector(hideAirPlayPicker) forControlEvents:UIControlEventTouchUpInside];
    [dimmer addSubview:outside];
    UIView *panel = [[UIView alloc] initWithFrame:CGRectMake((width - 190) / 2, height - 126, 190, 54)];
    panel.backgroundColor = GLUsesDarkAppearance() ? [UIColor colorWithWhite:0.14 alpha:0.98]
                                                   : [UIColor colorWithWhite:1 alpha:0.98];
    panel.layer.cornerRadius = 12;
    panel.layer.borderWidth = 1;
    panel.layer.borderColor = GLSeparatorColor().CGColor;
    UILabel *label = [[UILabel alloc] initWithFrame:CGRectMake(12, 0, 104, 54)];
    label.text = @"AirPlay";
    label.font = GLBoldFont(14);
    label.textColor = GLTextColor();
    [panel addSubview:label];
    MPVolumeView *routePicker = [[MPVolumeView alloc] initWithFrame:CGRectMake(116, 7, 64, 40)];
    routePicker.showsVolumeSlider = NO;
    routePicker.showsRouteButton = YES;
    [panel addSubview:routePicker];
    [self.view addSubview:dimmer];
    [self.view addSubview:panel];
    self.airPlayDimmer = dimmer;
    self.airPlayPanel = panel;
}

- (void)hideAirPlayPicker {
    [self.airPlayDimmer removeFromSuperview];
    [self.airPlayPanel removeFromSuperview];
    self.airPlayDimmer = nil;
    self.airPlayPanel = nil;
}

- (void)chooseSleepAtIndex:(NSInteger)index {
    if (index < 0) return;
    GLPlayback *playback = [GLPlayback shared];
    if (index == 5) {
        [playback sleepAtEndOfCurrentTrack];
    } else {
        [playback sleepAfterSeconds:[@[ @0, @15, @30, @45, @60 ][index] integerValue] * 60];
    }
    [self update];
}

- (void)scrubBegan {
    self.scrubbing = YES;
}

- (void)scrubMoved {
    [self showTime:self.scrubber.value duration:self.scrubber.maximumValue];
}

- (void)scrubEnded {
    self.scrubbing = NO;
    [[GLPlayback shared] seekToTime:self.scrubber.value];
}

@end
