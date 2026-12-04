#import "GLPaths.h"

static NSString *gRoot;

void GLSetRootDirectory(NSString *directory) {
    gRoot = [directory copy];
}

static NSString *GLRoot(void) {
    // On these jailbroken /Applications installs the app's writable storage
    // belongs under /var/mobile. NSHomeDirectory() may instead be an iOS 10
    // container path, which changes when the no-container entitlement is used.
    return gRoot ?: @"/var/mobile";
}

// On iOS 10, even an app installed in /Applications can receive a per-app
// container as its home directory. Music belongs in AFC's shared Media tree,
// not in that private container. Tests override both roots with GLSetRootDirectory.
static NSString *GLMediaRoot(void) {
    return GLRoot();
}

static NSString *GLMakeDirectory(NSString *path) {
    [[NSFileManager defaultManager] createDirectoryAtPath:path withIntermediateDirectories:YES attributes:nil error:NULL];
    return path;
}

NSString *GLMusicDirectory(void) {
    return GLMakeDirectory([GLMediaRoot() stringByAppendingPathComponent:@"Media/Groovelet"]);
}

NSString *GLMediaDirectory(void) {
    return GLMakeDirectory([GLMediaRoot() stringByAppendingPathComponent:@"Media"]);
}

NSString *GLSupportDirectory(void) {
    return GLMakeDirectory([GLRoot() stringByAppendingPathComponent:@"Library/Application Support/Groovelet"]);
}

NSString *GLCacheDirectory(void) {
    return GLMakeDirectory([GLRoot() stringByAppendingPathComponent:@"Library/Caches/Groovelet"]);
}

NSString *GLAbsolutePath(NSString *relativePath) {
    return [GLMediaDirectory() stringByAppendingPathComponent:relativePath];
}

NSString *GLRelativePath(NSString *absolutePath) {
    NSString *root = [GLMediaDirectory().stringByStandardizingPath stringByAppendingString:@"/"];
    NSString *path = absolutePath.stringByStandardizingPath;
    if (![path hasPrefix:root]) return nil;
    return [path substringFromIndex:root.length];
}
