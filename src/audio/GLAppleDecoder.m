#import "GLAppleDecoder.h"
#import "GLMP3.h"
#import "GLFFmpegDecoder.h"
#import "GLLog.h"
#include <AudioToolbox/AudioToolbox.h>

@interface GLAppleDecoder ()
@property (nonatomic) ExtAudioFileRef file;
@property (nonatomic) double fileRate;
@property (nonatomic) double duration;
@property (nonatomic, copy) NSString *path;
@property (nonatomic, strong) id<GLDecoder> ffmpegFallback;
@property (nonatomic) int64_t outputFramesRead;
@property (nonatomic) BOOL fallbackAttempted;
- (BOOL)startFFmpegFallback;
@end

@implementation GLAppleDecoder

+ (instancetype)decoderWithPath:(NSString *)path error:(NSError **)error {
    ExtAudioFileRef file = NULL;
    OSStatus status = ExtAudioFileOpenURL((__bridge CFURLRef)[NSURL fileURLWithPath:path], &file);
    AudioStreamBasicDescription fileFormat = {0};
    UInt32 size = sizeof(fileFormat);
    if (status == noErr) {
        status = ExtAudioFileGetProperty(file, kExtAudioFileProperty_FileDataFormat, &size, &fileFormat);
    }
    SInt64 frames = 0;
    size = sizeof(frames);
    if (status == noErr) {
        status = ExtAudioFileGetProperty(file, kExtAudioFileProperty_FileLengthFrames, &size, &frames);
    }
    if (status == noErr) {
        AudioStreamBasicDescription client = {0};
        client.mSampleRate = GLOutputRate;
        client.mFormatID = kAudioFormatLinearPCM;
        client.mFormatFlags = kAudioFormatFlagIsSignedInteger | kAudioFormatFlagIsPacked;
        client.mChannelsPerFrame = GLOutputChannels;
        client.mBitsPerChannel = 16;
        client.mBytesPerFrame = 2 * GLOutputChannels;
        client.mFramesPerPacket = 1;
        client.mBytesPerPacket = client.mBytesPerFrame;
        status = ExtAudioFileSetProperty(file, kExtAudioFileProperty_ClientDataFormat, sizeof(client), &client);
    }
    if (status != noErr || fileFormat.mSampleRate <= 0) {
        if (file) ExtAudioFileDispose(file);
        if (error) *error = [NSError errorWithDomain:NSOSStatusErrorDomain code:status userInfo:nil];
        return nil;
    }
    GLAppleDecoder *decoder = [GLAppleDecoder new];
    decoder.file = file;
    decoder.fileRate = fileFormat.mSampleRate;
    decoder.duration = frames / fileFormat.mSampleRate;
    decoder.path = path;
    // iOS can get the length of an MP3 file wrong. Its own header is exact.
    if ([path.pathExtension.lowercaseString isEqualToString:@"mp3"]) {
        double exact = GLMP3Duration(path);
        if (exact > 0) decoder.duration = exact;
    }
    return decoder;
}

- (void)dealloc {
    if (_file) ExtAudioFileDispose(_file);
}

- (NSInteger)readFrames:(int16_t *)buffer count:(NSUInteger)frames {
    if (self.ffmpegFallback) {
        NSInteger n = [self.ffmpegFallback readFrames:buffer count:frames];
        if (n > 0) self.outputFramesRead += n;
        return n;
    }

    AudioBufferList list;
    list.mNumberBuffers = 1;
    list.mBuffers[0].mNumberChannels = GLOutputChannels;
    list.mBuffers[0].mDataByteSize = (UInt32)(frames * GLOutputChannels * sizeof(int16_t));
    list.mBuffers[0].mData = buffer;
    UInt32 count = (UInt32)frames;
    OSStatus status = ExtAudioFileRead(self.file, &count, &list);
    if (status != noErr || count == 0) {
        GLLog(@"Apple decoder read %@: status=%d frames=%u", self.path, (int)status, (unsigned)count);
    }
    if (status == kExtAudioFileError_MaxPacketSizeUnknown) {
        if (count > 0) {
            self.outputFramesRead += count;
            [self startFFmpegFallback];
            return count;
        }
        if ([self startFFmpegFallback]) return [self readFrames:buffer count:frames];
        return -1;
    }
    if (status != noErr) return -1;
    self.outputFramesRead += count;
    return count;
}

- (BOOL)startFFmpegFallback {
    if (self.ffmpegFallback) return YES;
    if (self.fallbackAttempted) return NO;
    self.fallbackAttempted = YES;

    NSError *error = nil;
    id<GLDecoder> decoder = [GLFFmpegDecoder decoderWithPath:self.path error:&error];
    if (!decoder) {
        GLLog(@"FFmpeg fallback could not open %@: %@", self.path, error.localizedDescription);
        return NO;
    }
    double time = (double)self.outputFramesRead / GLOutputRate;
    if (time > 0 && ![decoder seekToTime:time]) {
        GLLog(@"FFmpeg fallback could not seek %@ to %.3f s", self.path, time);
        return NO;
    }
    self.ffmpegFallback = decoder;
    GLLog(@"FFmpeg fallback for %@ at %.3f s", self.path, time);
    return YES;
}

- (BOOL)seekToTime:(double)seconds {
    if (self.ffmpegFallback) {
        BOOL success = [self.ffmpegFallback seekToTime:seconds];
        if (success) self.outputFramesRead = (int64_t)llround(MAX(0, seconds) * GLOutputRate);
        return success;
    }
    // The offset is in the frames of the file, not in the frames of the output.
    SInt64 frame = (SInt64)llround(MAX(0, seconds) * self.fileRate);
    BOOL success = ExtAudioFileSeek(self.file, frame) == noErr;
    if (success) self.outputFramesRead = (int64_t)llround(MAX(0, seconds) * GLOutputRate);
    return success;
}

@end
