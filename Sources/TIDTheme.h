#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@class UIColor;

extern NSString * const TIDThemeDidChangeNotification;

@interface TIDTheme : NSObject

+ (NSArray<NSString *> *)presetIdentifiers;
+ (NSArray<NSString *> *)presetLocalizationKeys;
+ (NSString *)currentPresetIdentifier;
+ (void)setPresetIdentifier:(NSString *)identifier;
+ (CGFloat)accentHue;
+ (void)setAccentHue:(CGFloat)hue;
+ (void)resetTheme;

+ (UIColor *)accentColor;
+ (UIColor *)accentColorWithAlpha:(CGFloat)alpha;
+ (UIColor *)accentColorForPresetIdentifier:(NSString *)identifier;
+ (UIColor *)successColor;
+ (UIColor *)failureColor;

+ (UIColor *)backgroundColor;
+ (NSArray<UIColor *> *)backgroundGradientColors;
+ (NSArray<UIColor *> *)ambientGlowColors;
+ (UIColor *)cardColor;
+ (UIColor *)cardBorderColor;
+ (UIColor *)pillColor;
+ (UIColor *)textColor;
+ (UIColor *)secondaryTextColor;
+ (UIColor *)mutedTextColor;
+ (NSArray<UIColor *> *)installGradientColors;
+ (NSArray<UIColor *> *)installShineColors;

@end

NS_ASSUME_NONNULL_END
