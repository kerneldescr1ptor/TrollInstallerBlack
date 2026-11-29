#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(NSInteger, TIDLanguageIdentifier) {
    TIDLanguageIdentifierEnglish = 0,
    TIDLanguageIdentifierRussian = 1
};

@interface TIDLanguageManager : NSObject
+ (instancetype)shared;
@property (nonatomic, assign, readonly) TIDLanguageIdentifier language;
- (NSString *)stringForKey:(NSString *)key;
- (void)setLanguage:(TIDLanguageIdentifier)language;
- (void)toggle;
@end

NSString * _Nonnull TIDLocalized(NSString *key);

NS_ASSUME_NONNULL_END
