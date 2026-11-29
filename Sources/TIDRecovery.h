#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

// Persists the last install stage and error so that after a reboot the app can
// show exactly where it stopped. The file survives a kernel panic/reboot.
@interface TIDRecovery : NSObject
+ (instancetype)shared;
- (void)beginAttempt;
- (void)setStage:(NSString *)stage detail:(nullable NSString *)detail;
- (void)setDetail:(nullable NSString *)detail;
- (void)setError:(NSString *)error;
- (void)markSuccess;
- (void)markFinished;
- (nullable NSDictionary *)unfinishedAttempt;
- (nullable NSDictionary *)lastAttempt;
- (nullable NSString *)summaryForAttempt:(NSDictionary *)attempt;
- (nullable NSString *)rawRecordText;

// Enables a hook that records the exact address of every kernel write made by
// DarkSword while PE is active. Disabled again after the PE phase.
void TIDInstallKernelWriteObserver(void);
void TIDRemoveKernelWriteObserver(void);
@end

NS_ASSUME_NONNULL_END
