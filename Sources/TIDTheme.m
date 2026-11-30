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

static void TIDThemePostChange(void)
{
	[[NSNotificationCenter defaultCenter] postNotificationName:TIDThemeDidChangeNotification object:nil];
}

@implementation TIDTheme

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
	TIDThemePostChange();
}

+ (UIColor *)accentColor
{
	NSDictionary *preset = TIDThemePresetForIdentifier([self currentPresetIdentifier]);
	return TIDThemeColor([self accentHue],
	                     [preset[@"saturation"] floatValue],
	                     [preset[@"brightness"] floatValue],
	                     1.0f);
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
	return TIDThemeColor(0.36f, 0.80f, 0.92f, 1.0f);
}

+ (UIColor *)failureColor
{
	return TIDThemeColor(0.01f, 0.86f, 0.96f, 1.0f);
}

+ (UIColor *)backgroundColor
{
	NSDictionary *preset = TIDThemePresetForIdentifier([self currentPresetIdentifier]);
	return TIDThemeColor([preset[@"backgroundHue"] floatValue],
	                     [preset[@"backgroundSaturation"] floatValue],
	                     0.055f,
	                     1.0f);
}

+ (NSArray<UIColor *> *)backgroundGradientColors
{
	NSDictionary *preset = TIDThemePresetForIdentifier([self currentPresetIdentifier]);
	CGFloat hue = [preset[@"backgroundHue"] floatValue];
	CGFloat saturation = [preset[@"backgroundSaturation"] floatValue];
	return @[
		TIDThemeColor(hue, saturation, 0.055f, 1.0f),
		TIDThemeColor(hue + 0.02f, saturation * 0.92f, 0.095f, 1.0f),
		TIDThemeColor(hue - 0.02f, saturation * 0.86f, 0.038f, 1.0f)
	];
}

+ (NSArray<UIColor *> *)ambientGlowColors
{
	UIColor *accent = [self accentColor];
	return @[
		[accent colorWithAlphaComponent:0.20f],
		[accent colorWithAlphaComponent:0.07f],
		[accent colorWithAlphaComponent:0.0f]
	];
}

+ (UIColor *)cardColor
{
	return [UIColor colorWithWhite:1.0f alpha:0.055f];
}

+ (UIColor *)cardBorderColor
{
	return [[self accentColor] colorWithAlphaComponent:0.20f];
}

+ (UIColor *)pillColor
{
	return [UIColor colorWithWhite:1.0f alpha:0.075f];
}

+ (UIColor *)textColor
{
	return [UIColor colorWithWhite:1.0f alpha:1.0f];
}

+ (UIColor *)secondaryTextColor
{
	return [UIColor colorWithWhite:1.0f alpha:0.58f];
}

+ (UIColor *)mutedTextColor
{
	return [UIColor colorWithWhite:1.0f alpha:0.38f];
}

+ (NSArray<UIColor *> *)installGradientColors
{
	CGFloat hue = [self accentHue];
	NSDictionary *preset = TIDThemePresetForIdentifier([self currentPresetIdentifier]);
	CGFloat saturation = [preset[@"saturation"] floatValue];
	return @[
		TIDThemeColor(hue - 0.01f, saturation * 0.82f, 0.70f, 1.0f),
		TIDThemeColor(hue + 0.03f, saturation, 0.98f, 1.0f)
	];
}

+ (NSArray<UIColor *> *)installShineColors
{
	return @[
		[UIColor colorWithWhite:1.0f alpha:0.0f],
		[UIColor colorWithWhite:1.0f alpha:0.18f],
		[UIColor colorWithWhite:1.0f alpha:0.0f]
	];
}

@end
