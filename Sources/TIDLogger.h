#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

// Seconds since the logger was initialised. Used to prefix every log line and
// to measure the gap between stages before a reboot.
double TIDLogElapsedSeconds(void);
NSString *TIDLogElapsedString(void);

@interface TIDLogger : NSObject
+ (instancetype)sharedLogger;
- (void)log:(NSString *)message;
- (void)clear;
- (NSString *)text;
// Writes the log to disk and POSTs it to the local autofix bridge asynchronously.
- (void)flush;
// Same, but waits briefly for each POST. Used before kernel writes so a reboot
// still leaves the diagnostic log on the bridge.
- (void)flushSync;
@end

NS_ASSUME_NONNULL_END
