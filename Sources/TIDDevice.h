#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface TIDDevice : NSObject
@property (nonatomic, readonly) NSString *systemVersion;
@property (nonatomic, readonly) NSInteger major;
@property (nonatomic, readonly) NSInteger minor;
@property (nonatomic, readonly) NSInteger patch;
@property (nonatomic, readonly) BOOL arm64e;
@property (nonatomic, readonly) BOOL isSupported;
@property (nonatomic, readonly) BOOL supportsLaraDarkSword;
@property (nonatomic, readonly) NSString *modelIdentifier;

+ (instancetype)currentDevice;
- (BOOL)atLeastMajor:(NSInteger)major minor:(NSInteger)minor patch:(NSInteger)patch;
@end

NS_ASSUME_NONNULL_END
