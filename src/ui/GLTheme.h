// Shared legacy and modern light/dark palettes, typography, and UIKit styling.

#import <UIKit/UIKit.h>

UIColor *GLBackgroundColor(void);     // #111111, behind the content
UIColor *GLSurfaceColor(void);        // A dark grey, for headers and cards
UIColor *GLBarColor(void);            // Opaque bar and mini-player surface
UIColor *GLSeparatorColor(void);
UIColor *GLTextColor(void);           // Off-white
UIColor *GLSecondaryTextColor(void);
UIColor *GLAccentColor(void);         // Neutral blue on modern systems; coral on iOS 5–6.

typedef NS_ENUM(NSInteger, GLThemeStyle) {
    GLThemeStyleLight = 0,
    GLThemeStyleDark = 1,
};

extern NSString *const GLThemeDidChangeNotification;
GLThemeStyle GLCurrentThemeStyle(void);
BOOL GLUsesDarkAppearance(void);
void GLSetThemeStyle(GLThemeStyle style);

// Inter, bundled with the app. The system font when Inter is missing.
UIFont *GLFont(CGFloat size);
UIFont *GLBoldFont(CGFloat size);

// Sets the tint of the bars of the app. Call it before the first window shows.
void GLApplyTheme(void);

// The modern profile is selected for iOS 7 and later. Keep capability checks
// here so individual screens can share layout and presentation decisions.
BOOL GLUsesModernAppearance(void);
BOOL GLSupportsUIAlertController(void);
void GLStyleSearchBar(UISearchBar *searchBar);

// Makes a table dark, with the separators and the index of the theme.
void GLStyleTable(UITableView *table);
