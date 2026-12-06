#import "GLTheme.h"

NSString *const GLThemeDidChangeNotification = @"GLThemeDidChange";
static NSString *const GLThemeStyleKey = @"GLThemeStyle";

static UIColor *GLColor(unsigned rgb) {
    return [UIColor colorWithRed:((rgb >> 16) & 0xff) / 255.0 green:((rgb >> 8) & 0xff) / 255.0
                            blue:(rgb & 0xff) / 255.0 alpha:1];
}

BOOL GLUsesModernAppearance(void) {
    return [[[UIDevice currentDevice] systemVersion] floatValue] >= 7.0;
}

GLThemeStyle GLCurrentThemeStyle(void) {
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    if (![defaults objectForKey:GLThemeStyleKey] && !GLUsesModernAppearance()) return GLThemeStyleDark;
    NSInteger style = [defaults integerForKey:GLThemeStyleKey];
    return style == GLThemeStyleDark ? GLThemeStyleDark : GLThemeStyleLight;
}

BOOL GLUsesDarkAppearance(void) {
    return GLCurrentThemeStyle() == GLThemeStyleDark;
}

void GLSetThemeStyle(GLThemeStyle style) {
    if (style != GLThemeStyleDark) style = GLThemeStyleLight;
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    if ([defaults integerForKey:GLThemeStyleKey] == style &&
        [defaults objectForKey:GLThemeStyleKey] != nil) return;
    [defaults setInteger:style forKey:GLThemeStyleKey];
    [defaults synchronize];
    [[NSNotificationCenter defaultCenter] postNotificationName:GLThemeDidChangeNotification object:nil];
}

UIColor *GLBackgroundColor(void) {
    if (!GLUsesModernAppearance()) return GLUsesDarkAppearance() ? GLColor(0x111111) : GLColor(0xf5f1ec);
    return GLUsesDarkAppearance() ? GLColor(0x111319) : GLColor(0xffffff);
}

UIColor *GLSurfaceColor(void) {
    if (!GLUsesModernAppearance()) return GLUsesDarkAppearance() ? GLColor(0x1c1c1c) : GLColor(0xffffff);
    return GLUsesDarkAppearance() ? GLColor(0x1d2029) : GLColor(0xf6f6f8);
}

UIColor *GLBarColor(void) {
    if (!GLUsesModernAppearance()) return GLUsesDarkAppearance() ? GLColor(0x161616) : GLColor(0xe8e8e8);
    return GLUsesDarkAppearance() ? GLColor(0x181a22) : GLColor(0xf8f8fa);
}

UIColor *GLSeparatorColor(void) {
    if (!GLUsesModernAppearance()) return GLUsesDarkAppearance() ? GLColor(0x262626) : GLColor(0xd1d1d1);
    return GLUsesDarkAppearance() ? GLColor(0x2b2e39) : GLColor(0xd6d6dc);
}

UIColor *GLTextColor(void) {
    if (!GLUsesModernAppearance()) return GLUsesDarkAppearance() ? GLColor(0xf5f1ec) : GLColor(0x1c1c1e);
    return GLUsesDarkAppearance() ? GLColor(0xf5f5f7) : GLColor(0x1c1c1e);
}

UIColor *GLSecondaryTextColor(void) {
    if (!GLUsesModernAppearance()) return GLUsesDarkAppearance() ? GLColor(0x8e8a86) : GLColor(0x6d6d72);
    return GLUsesDarkAppearance() ? GLColor(0x9da2af) : GLColor(0x6d6d72);
}

UIColor *GLAccentColor(void) {
    // The classic system blue used throughout Apple's flat iOS 7 design.
    return GLColor(0x007aff);
}

BOOL GLSupportsUIAlertController(void) {
    return NSClassFromString(@"UIAlertController") != Nil;
}

void GLStyleSearchBar(UISearchBar *searchBar) {
    if (GLUsesModernAppearance()) {
        searchBar.barStyle = GLUsesDarkAppearance() ? UIBarStyleBlack : UIBarStyleDefault;
        searchBar.searchBarStyle = UISearchBarStyleMinimal;
        searchBar.tintColor = GLAccentColor();
        searchBar.barTintColor = GLBarColor();
        searchBar.keyboardAppearance = GLUsesDarkAppearance() ? UIKeyboardAppearanceDark : UIKeyboardAppearanceDefault;
    } else {
        searchBar.barStyle = GLUsesDarkAppearance() ? UIBarStyleBlack : UIBarStyleDefault;
        searchBar.keyboardAppearance = GLUsesDarkAppearance() ? UIKeyboardAppearanceDark : UIKeyboardAppearanceDefault;
        searchBar.tintColor = GLBarColor();
    }
}

UIFont *GLFont(CGFloat size) {
    return [UIFont fontWithName:@"Inter-Regular" size:size] ?: [UIFont systemFontOfSize:size];
}

UIFont *GLBoldFont(CGFloat size) {
    return [UIFont fontWithName:@"Inter-SemiBold" size:size] ?: [UIFont boldSystemFontOfSize:size];
}

void GLApplyTheme(void) {
    UIColor *bar = GLBarColor();
    BOOL modern = GLUsesModernAppearance();
    BOOL dark = GLUsesDarkAppearance();
    UINavigationBar *navigation = [UINavigationBar appearance];
    UIToolbar *toolbar = [UIToolbar appearance];
    UITabBar *tabBar = [UITabBar appearance];
    UISearchBar *search = [UISearchBar appearance];
    if (modern) {
        UIBarStyle style = dark ? UIBarStyleBlack : UIBarStyleDefault;
        navigation.barStyle = style;
        toolbar.barStyle = style;
        tabBar.barStyle = style;
        search.barStyle = style;
        if ([search respondsToSelector:@selector(setSearchBarStyle:)]) search.searchBarStyle = UISearchBarStyleMinimal;
        search.keyboardAppearance = dark ? UIKeyboardAppearanceDark : UIKeyboardAppearanceDefault;
        navigation.translucent = NO;
        toolbar.translucent = NO;
        tabBar.translucent = NO;
        if ([navigation respondsToSelector:@selector(setBarTintColor:)]) navigation.barTintColor = bar;
        if ([toolbar respondsToSelector:@selector(setBarTintColor:)]) toolbar.barTintColor = bar;
        if ([tabBar respondsToSelector:@selector(setBarTintColor:)]) tabBar.barTintColor = bar;
        if ([search respondsToSelector:@selector(setBarTintColor:)]) search.barTintColor = bar;
        navigation.tintColor = GLAccentColor();
        toolbar.tintColor = GLAccentColor();
        tabBar.tintColor = GLAccentColor();
        search.tintColor = GLAccentColor();
        [[UIApplication sharedApplication] setStatusBarStyle:dark ? UIStatusBarStyleLightContent : UIStatusBarStyleDefault
                                                    animated:NO];
    } else {
        UIBarStyle style = dark ? UIBarStyleBlack : UIBarStyleDefault;
        navigation.barStyle = style;
        toolbar.barStyle = style;
        tabBar.barStyle = style;
        search.barStyle = style;
        navigation.tintColor = bar;
        toolbar.tintColor = bar;
        tabBar.tintColor = bar;
        search.tintColor = bar;
        [[UIApplication sharedApplication] setStatusBarStyle:dark ? UIStatusBarStyleBlackOpaque : UIStatusBarStyleDefault
                                                    animated:NO];
    }
    NSDictionary *titleAttributes;
    NSDictionary *itemAttributes;
    NSDictionary *tabTitleAttributes;
    if (modern) {
        // String keys avoid loading iOS 6 attributed-string constants on iOS 5.
        titleAttributes = @{ @"NSFont": GLBoldFont(18), @"NSColor": GLTextColor() };
        itemAttributes = @{ @"NSFont": GLBoldFont(12), @"NSColor": GLAccentColor() };
        tabTitleAttributes = @{ @"NSFont": GLFont(10), @"NSColor": GLSecondaryTextColor() };
    } else {
        titleAttributes = @{ UITextAttributeFont: GLBoldFont(18), UITextAttributeTextColor: GLTextColor(),
                             UITextAttributeTextShadowColor: [UIColor clearColor] };
        itemAttributes = @{ UITextAttributeFont: GLBoldFont(12) };
        tabTitleAttributes = @{ UITextAttributeFont: GLFont(10) };
    }
    [navigation setTitleTextAttributes:titleAttributes];
    [[UIBarButtonItem appearance] setTitleTextAttributes:itemAttributes forState:UIControlStateNormal];
    [[UITabBar appearance] setSelectedImageTintColor:GLAccentColor()];
    [[UITabBarItem appearance] setTitleTextAttributes:tabTitleAttributes forState:UIControlStateNormal];
    if (modern) {
        [[UITabBarItem appearance] setTitleTextAttributes:@{ @"NSFont": GLFont(10), @"NSColor": GLAccentColor() }
                                                   forState:UIControlStateSelected];
    }
    [[UISegmentedControl appearance] setTintColor:modern ? GLAccentColor() : GLColor(0x333333)];
    [[UISwitch appearance] setOnTintColor:GLAccentColor()];
    [[UISlider appearance] setMinimumTrackTintColor:GLAccentColor()];
}

void GLStyleTable(UITableView *table) {
    table.backgroundColor = GLBackgroundColor();
    table.backgroundView = nil;
    table.separatorColor = GLSeparatorColor();
    table.indicatorStyle = GLUsesDarkAppearance() ? UIScrollViewIndicatorStyleWhite : UIScrollViewIndicatorStyleDefault;
    if (GLUsesModernAppearance()) {
        if ([table respondsToSelector:@selector(setSeparatorInset:)]) table.separatorInset = UIEdgeInsetsMake(0, 16, 0, 0);
        if ([table respondsToSelector:@selector(setSectionIndexColor:)]) {
            table.sectionIndexColor = [GLSecondaryTextColor() colorWithAlphaComponent:0.55];
        }
        if ([table respondsToSelector:@selector(setSectionIndexBackgroundColor:)]) {
            table.sectionIndexBackgroundColor = [UIColor clearColor];
        }
        if ([table respondsToSelector:@selector(setKeyboardDismissMode:)]) {
            table.keyboardDismissMode = UIScrollViewKeyboardDismissModeOnDrag;
        }
    }
}
