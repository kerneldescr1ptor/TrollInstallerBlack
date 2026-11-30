#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

// Seconds since the logger was initialised. Used to prefix every log line and
// to measure the gap between stages before a reboot.
double TIDLogElapsedSeconds(void);
NSString *TIDLogElapsedString(void);

extern NSString * const TIDLoggerDidAppendUserLineNotification;
extern NSString * const TIDLoggerUserLineKey;
extern NSString * const TIDLoggerUserLineKindKey; // progress | success | error
extern NSString * const TIDLoggerDidClearNotification;

@interface TIDLogger : NSObject
+ (instancetype)sharedLogger;
// Full technical log: T+ timestamps, addresses, byte values. Written to disk
// and uploaded to the autofix bridge. Shown only in Diagnostics.
- (void)log:(NSString *)message;
- (NSString *)text;
// Short Dopamine-style progress shown on the main screen:
//   [*] step, [+] success, [!] precise failure reason.
- (void)user:(NSString *)message;
- (void)userSuccess:(NSString *)message;
- (void)userError:(NSString *)message;
- (NSString *)userText;
- (void)clear;
// Writes the log to disk and POSTs it to the local autofix bridge asynchronously.
- (void)flush;
// Same, but waits briefly for each POST. Used before kernel writes so a reboot
// still leaves the diagnostic log on the bridge.
- (void)flushSync;
@end

NS_ASSUME_NONNULL_END
