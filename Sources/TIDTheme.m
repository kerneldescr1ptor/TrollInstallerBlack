#import "TIDTheme.h"
#import "TIDSettings.h"
#import <UIKit/UIKit.h>
#import <math.h>

NSString * const TIDThemeDidChangeNotification = @"TIDThemeDidChangeNotification";

static NSString * const TIDThemeDefaultPresetIdentifier = @"default";

static NSDictionary *TIDThemePresets(void)
{
	static dispatch_once_t onceToken;
	static NSDictionary *presets = nil;
	dispatch_once(&onceToken, ^{
		presets = @{
			TIDThemeDefaultPresetIdentifier: @{
				@"hue": @(0.38f), @"saturation": @(0.74f), @"brightness": @(0.96f),
				@"backgroundHue": @(0.36f), @"backgroundSaturation": @(0.30f)
			},
			@"ellekit": @{
				@"hue": @(0.52f), @"saturation": @(0.78f), @"brightness": @(0.94f),
				@"backgroundHue": @(0.54f), @"backgroundSaturation": @(0.34f)
			},
			@"blue": @{
				@"hue": @(0.61f), @"saturation": @(0.82f), @"brightness": @(0.96f),
				@"backgroundHue": @(0.62f), @"backgroundSaturation": @(0.38f)
			},
			@"red": @{
				@"hue": @(0.02f), @"saturation": @(0.86f), @"brightness": @(0.96f),
				@"backgroundHue": @(0.99f), @"backgroundSaturation": @(0.34f)
			},
			@"purple": @{
				@"hue": @(0.76f), @"saturation": @(0.78f), @"brightness": @(0.96f),
				@"backgroundHue": @(0.74f), @"backgroundSaturation": @(0.36f)
			}
		};
	});
	return presets;
}

static NSDictionary *TIDThemePresetForIdentifier(NSString *identifier)
{
	NSDictionary *presets = TIDThemePresets();
	return presets[identifier ?: @""] ?: presets[TIDThemeDefaultPresetIdentifier];
}

static CGFloat TIDThemeClampedHue(CGFloat hue)
{
	if (!isfinite((double)hue)) return 0.38f;
	hue = fmodf((float)hue, 1.0f);
	if (hue < 0.0f) hue += 1.0f;
	return hue;
}

static UIColor *TIDThemeColor(CGFloat hue, CGFloat saturation, CGFloat brightness, CGFloat alpha)
{
	return [UIColor colorWithHue:TIDThemeClampedHue(hue)
	                  saturation:MAX(0.0f, MIN(1.0f, saturation))
	                  brightness:MAX(0.0f, MIN(1.0f, brightness))
	                       alpha:alpha];
}

static BOOL TIDThemeIsLightMode(void)
{
	return [TIDSettings shared].appearanceMode == TIDAppearanceModeLight;
}

static UIColor *TIDThemeBaseTextColor(void)
{
	if (TIDThemeIsLightMode()) {
		NSDictionary *preset = TIDThemePresetForIdentifier([TIDSettings shared].themeIdentifier);
		return TIDThemeColor([preset[@"backgroundHue"] floatValue], 0.24f, 0.13f, 1.0f);
	}
	return [UIColor colorWithWhite:1.0f alpha:1.0f];
}

static void TIDThemeApplyInterfaceStyle(void)
{
	UIUserInterfaceStyle style = TIDThemeIsLightMode() ? UIUserInterfaceStyleLight : UIUserInterfaceStyleDark;
	NSMutableSet<UIWindow *> *windows = [NSMutableSet set];
	for (UIScene *scene in [UIApplication sharedApplication].connectedScenes) {
		if ([scene isKindOfClass:[UIWindowScene class]]) {
			for (UIWindow *window in ((UIWindowScene *)scene).windows) {
				[windows addObject:window];
			}
		}
	}
	for (UIWindow *window in [UIApplication sharedApplication].windows) {
		[windows addObject:window];
	}
	for (UIWindow *window in windows) {
		window.overrideUserInterfaceStyle = style;
	}
}

static void TIDThemePostChange(void)
{
	TIDThemeApplyInterfaceStyle();
	[[NSNotificationCenter defaultCenter] postNotificationName:TIDThemeDidChangeNotification object:nil];
}

@implementation TIDTheme

+ (TIDAppearanceMode)appearanceMode
{
	return [TIDSettings shared].appearanceMode;
}

+ (void)setAppearanceMode:(TIDAppearanceMode)mode
{
	[TIDSettings shared].appearanceMode = mode;
	TIDThemePostChange();
}

+ (void)applyInterfaceStyle
{
	TIDThemeApplyInterfaceStyle();
}

+ (NSArray<NSString *> *)presetIdentifiers
{
	return @[TIDThemeDefaultPresetIdentifier, @"ellekit", @"blue", @"red", @"purple"];
}

+ (NSArray<NSString *> *)presetLocalizationKeys
{
	return @[@"themeDopamine", @"themeElleKit", @"themeDeepBlue", @"themeBloodSky", @"themeDesertDusk"];
}

+ (NSString *)currentPresetIdentifier
{
	return [TIDSettings shared].themeIdentifier;
}

+ (void)setPresetIdentifier:(NSString *)identifier
{
	NSDictionary *presets = TIDThemePresets();
	NSString *resolved = presets[identifier ?: @""] ? identifier : TIDThemeDefaultPresetIdentifier;
	NSDictionary *preset = presets[resolved];
	[TIDSettings shared].themeIdentifier = resolved;
	[TIDSettings shared].accentHue = [preset[@"hue"] floatValue];
	TIDThemePostChange();
}

+ (CGFloat)accentHue
{
	return TIDThemeClampedHue([TIDSettings shared].accentHue);
}

+ (void)setAccentHue:(CGFloat)hue
{
	[TIDSettings shared].accentHue = TIDThemeClampedHue(hue);
	TIDThemePostChange();
}

+ (void)resetTheme
{
	NSDictionary *preset = TIDThemePresets()[TIDThemeDefaultPresetIdentifier];
	[TIDSettings shared].themeIdentifier = TIDThemeDefaultPresetIdentifier;
	[TIDSettings shared].accentHue = [preset[@"hue"] floatValue];
	[TIDSettings shared].appearanceMode = TIDAppearanceModeDark;
	TIDThemePostChange();
}

+ (UIColor *)accentColor
{
	if (TIDThemeIsLightMode()) {
		NSDictionary *preset = TIDThemePresetForIdentifier([self currentPresetIdentifier]);
		return TIDThemeColor([self accentHue],
		                     [preset[@"saturation"] floatValue],
		                     [preset[@"brightness"] floatValue],
		                     1.0f);
	}
	return [UIColor colorWithWhite:0.92f alpha:1.0f];
}

+ (UIColor *)accentColorWithAlpha:(CGFloat)alpha
{
	return [[self accentColor] colorWithAlphaComponent:alpha];
}

+ (UIColor *)accentColorForPresetIdentifier:(NSString *)identifier
{
	NSDictionary *preset = TIDThemePresetForIdentifier(identifier);
	return TIDThemeColor([preset[@"hue"] floatValue],
	                     [preset[@"saturation"] floatValue],
	                     [preset[@"brightness"] floatValue],
	                     1.0f);
}

+ (UIColor *)successColor
{
	if (TIDThemeIsLightMode()) return TIDThemeColor(0.36f, 0.90f, 0.52f, 1.0f);
	return TIDThemeColor(0.36f, 0.80f, 0.92f, 1.0f);
}

+ (UIColor *)failureColor
{
	if (TIDThemeIsLightMode()) return TIDThemeColor(0.01f, 0.88f, 0.56f, 1.0f);
	return TIDThemeColor(0.01f, 0.86f, 0.96f, 1.0f);
}

+ (UIColor *)backgroundColor
{
	if (TIDThemeIsLightMode()) {
		NSDictionary *preset = TIDThemePresetForIdentifier([self currentPresetIdentifier]);
		CGFloat hue = [preset[@"backgroundHue"] floatValue];
		CGFloat saturation = [preset[@"backgroundSaturation"] floatValue];
		return TIDThemeColor(hue, saturation * 0.28f, 0.985f, 1.0f);
	}
	return [UIColor colorWithWhite:0.0f alpha:1.0f];
}

+ (NSArray<UIColor *> *)backgroundGradientColors
{
	NSDictionary *preset = TIDThemePresetForIdentifier([self currentPresetIdentifier]);
	CGFloat hue = [preset[@"backgroundHue"] floatValue];
	CGFloat saturation = [preset[@"backgroundSaturation"] floatValue];
	if (TIDThemeIsLightMode()) {
		return @[
			TIDThemeColor(hue, saturation * 0.24f, 0.995f, 1.0f),
			TIDThemeColor(hue + 0.02f, saturation * 0.30f, 0.955f, 1.0f),
			TIDThemeColor(hue - 0.02f, saturation * 0.22f, 0.980f, 1.0f)
		];
	}
	return @[
		[UIColor colorWithWhite:0.0f alpha:1.0f],
		[UIColor colorWithWhite:0.0f alpha:1.0f],
		[UIColor colorWithWhite:0.0f alpha:1.0f]
	];
}

+ (NSArray<UIColor *> *)ambientGlowColors
{
	UIColor *accent = [self accentColor];
	if (TIDThemeIsLightMode()) {
		return @[
			[accent colorWithAlphaComponent:0.12f],
			[accent colorWithAlphaComponent:0.045f],
			[accent colorWithAlphaComponent:0.0f]
		];
	}
	return @[
		[accent colorWithAlphaComponent:0.0f],
		[accent colorWithAlphaComponent:0.0f],
		[accent colorWithAlphaComponent:0.0f]
	];
}

+ (UIColor *)cardColor
{
	if (TIDThemeIsLightMode()) return [UIColor colorWithWhite:1.0f alpha:0.82f];
	return [UIColor colorWithWhite:0.07f alpha:1.0f];
}

+ (UIColor *)cardBorderColor
{
	if (TIDThemeIsLightMode()) return [[self accentColor] colorWithAlphaComponent:0.28f];
	return [UIColor colorWithWhite:0.22f alpha:1.0f];
}

+ (UIColor *)pillColor
{
	if (TIDThemeIsLightMode()) return [UIColor colorWithWhite:0.0f alpha:0.045f];
	return [UIColor colorWithWhite:0.12f alpha:1.0f];
}

+ (UIColor *)textColor
{
	return TIDThemeBaseTextColor();
}

+ (UIColor *)secondaryTextColor
{
	UIColor *base = TIDThemeBaseTextColor();
	return [base colorWithAlphaComponent:TIDThemeIsLightMode() ? 0.68f : 0.58f];
}

+ (UIColor *)mutedTextColor
{
	UIColor *base = TIDThemeBaseTextColor();
	return [base colorWithAlphaComponent:TIDThemeIsLightMode() ? 0.50f : 0.38f];
}

+ (UIColor *)cardShadowColor
{
	return [UIColor blackColor];
}

+ (CGFloat)cardShadowOpacity
{
	return TIDThemeIsLightMode() ? 0.12f : 0.28f;
}

+ (CGFloat)glowShadowOpacity
{
	return TIDThemeIsLightMode() ? 0.12f : 0.26f;
}

+ (NSArray<UIColor *> *)installGradientColors
{
	CGFloat hue = [self accentHue];
	NSDictionary *preset = TIDThemePresetForIdentifier([self currentPresetIdentifier]);
	CGFloat saturation = [preset[@"saturation"] floatValue];
	if (TIDThemeIsLightMode()) {
		return @[
			TIDThemeColor(hue - 0.01f, saturation * 0.90f, 0.62f, 1.0f),
			TIDThemeColor(hue + 0.03f, saturation, 0.80f, 1.0f)
		];
	}
	return @[
		TIDThemeColor(hue - 0.01f, saturation * 0.82f, 0.70f, 1.0f),
		TIDThemeColor(hue + 0.03f, saturation, 0.98f, 1.0f)
	];
}

+ (NSArray<UIColor *> *)installShineColors
{
	CGFloat alpha = TIDThemeIsLightMode() ? 0.24f : 0.18f;
	return @[
		[UIColor colorWithWhite:1.0f alpha:0.0f],
		[UIColor colorWithWhite:1.0f alpha:alpha],
		[UIColor colorWithWhite:1.0f alpha:0.0f]
	];
}

@end
