// A decoder that uses FFmpeg. It reads FLAC, Opus, Ogg Vorbis, APE, WavPack,
// and common audio codecs in MP4/M4A fallback files. The resampler changes the
// sample rate, sample format, and channel layout to the player output format.

#import "GLDecoder.h"

@interface GLFFmpegDecoder : NSObject <GLDecoder>

// Opens the file. Returns nil when FFmpeg cannot read it.
+ (instancetype)decoderWithPath:(NSString *)path error:(NSError **)error;

@end
