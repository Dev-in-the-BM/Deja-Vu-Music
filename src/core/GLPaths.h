// Application storage. Library track paths are relative to Media; uploads and
// imported files continue to use Media/Groovelet.

#import <Foundation/Foundation.h>

// /var/mobile/Media/Groovelet is the import and upload directory. The shared
// Media tree remains stable when iOS 10 gives an /Applications app a private
// data container. A jailbreak entitlement grants access to this tree.
NSString *GLMusicDirectory(void);
// The root of selectable music folders. Track paths are relative to this.
NSString *GLMediaDirectory(void);
// Library/Application Support/Groovelet. The index and the state are here.
NSString *GLSupportDirectory(void);
// Library/Caches/Groovelet. The art thumbnails are here.
NSString *GLCacheDirectory(void);

// The full path of a path that is relative to Media.
NSString *GLAbsolutePath(NSString *relativePath);
// The path relative to Media, or nil for a path outside it.
NSString *GLRelativePath(NSString *absolutePath);

// Changes the root of all paths, for the tests.
void GLSetRootDirectory(NSString *directory);
