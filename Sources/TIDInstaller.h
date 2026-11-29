#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface TIDInstaller : NSObject
- (void)startInstallWithCompletion:(void (^)(BOOL success))completion;
@end

NS_ASSUME_NONNULL_END
