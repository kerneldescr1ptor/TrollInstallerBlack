#import "TIDRootViewController.h"
#import "TIDDevice.h"
#import "TIDInstaller.h"
#import "TIDLogger.h"
#import "TIDRecovery.h"
#import "TIDLanguage.h"
#import "TIDSettings.h"
#import "TIDSettingsViewController.h"
#import "TIDAnimatedLogView.h"
#import "TIDTheme.h"
#import <QuartzCore/QuartzCore.h>

static UIColor *TIDAccentColor(void)
{
	return [TIDTheme accentColor];
}

static UIColor *TIDSuccessColor(void)
{
	return [TIDTheme successColor];
}

static UIColor *TIDFailureColor(void)
{
	return [TIDTheme failureColor];
}

static NSArray *TIDCGColorsFromColors(NSArray<UIColor *> *colors)
{
	NSMutableArray *result = [NSMutableArray arrayWithCapacity:colors.count];
	for (UIColor *color in colors) {
		[result addObject:(id)color.CGColor];
	}
	return result;
}

@interface TIDRootViewController ()
@property (nonatomic, strong) CAGradientLayer *backgroundGradient;
@property (nonatomic, strong) CAGradientLayer *ambientGlowLayer;
@property (nonatomic, strong) CAGradientLayer *installGradient;
@property (nonatomic, strong) CAGradientLayer *installShineLayer;
@property (nonatomic, strong) UIView *heroCard;
@property (nonatomic, strong) UIView *terminalBar;
@property (nonatomic, strong) UILabel *terminalBarLabel;
@property (nonatomic, strong) UIView *statusPill;
@property (nonatomic, strong) UIView *statusDot;
@property (nonatomic, strong) UILabel *statusLabel;
@property (nonatomic, strong) UILabel *titleLabel;
@property (nonatomic, strong) UILabel *subtitleLabel;
@property (nonatomic, strong) UILabel *remadeByLabel;
@property (nonatomic, strong) UILabel *versionLabel;
@property (nonatomic, strong) UILabel *darkSwordLabel;
@property (nonatomic, strong) UIButton *installButton;
@property (nonatomic, strong) UIButton *creditsButton;
@property (nonatomic, strong) UIButton *settingsButton;
@property (nonatomic, strong) UIButton *diagnosticsButton;
@property (nonatomic, strong) UIButton *languageButton;
@property (nonatomic, strong) UIStackView *footerStack;
@property (nonatomic, strong) UIView *logCard;
@property (nonatomic, strong) UILabel *logTitleLabel;
@property (nonatomic, strong) UILabel *logHintLabel;
@property (nonatomic, strong) TIDAnimatedLogView *logView;
@property (nonatomic, strong) UILabel *recoveryBanner;
@property (nonatomic, strong) NSLayoutConstraint *recoveryBannerHeight;
@property (nonatomic, strong) TIDDevice *device;
@property (nonatomic, strong, nullable) NSDictionary *lastAttempt;
@property (nonatomic, assign) BOOL installing;
@property (nonatomic, assign) BOOL installFinished;
@property (nonatomic, assign) BOOL installSucceeded;
@end

@implementation TIDRootViewController

- (void)viewDidLoad
{
	[super viewDidLoad];

	self.backgroundGradient = [CAGradientLayer layer];
	self.backgroundGradient.frame = self.view.bounds;
	self.backgroundGradient.locations = @[@0.0, @0.55, @1.0];
	self.backgroundGradient.startPoint = CGPointMake(0.0, 0.0);
	self.backgroundGradient.endPoint = CGPointMake(1.0, 1.0);
	[self.view.layer insertSublayer:self.backgroundGradient atIndex:0];

	self.ambientGlowLayer = [CAGradientLayer layer];
	self.ambientGlowLayer.cornerRadius = 90;
	self.ambientGlowLayer.startPoint = CGPointMake(0.5, 0.0);
	self.ambientGlowLayer.endPoint = CGPointMake(0.5, 1.0);
	[self.view.layer insertSublayer:self.ambientGlowLayer atIndex:1];

	self.device = [TIDDevice currentDevice];

	// Shown after a reboot: the last persisted stage and the recorded error.
	self.lastAttempt = [[TIDRecovery shared] unfinishedAttempt];

	self.heroCard = [[UIView alloc] init];
	self.heroCard.translatesAutoresizingMaskIntoConstraints = NO;
	self.heroCard.backgroundColor = [TIDTheme cardColor];
	self.heroCard.layer.cornerRadius = 14;
	self.heroCard.layer.borderWidth = 1;
	self.heroCard.layer.borderColor = [TIDTheme cardBorderColor].CGColor;
	self.heroCard.layer.masksToBounds = NO;
	[self.view addSubview:self.heroCard];

	self.terminalBar = [[UIView alloc] init];
	self.terminalBar.translatesAutoresizingMaskIntoConstraints = NO;
	self.terminalBar.backgroundColor = [UIColor colorWithWhite:0.08 alpha:0.95];
	self.terminalBar.layer.cornerRadius = 10;
	self.terminalBar.layer.borderWidth = 1;
	self.terminalBar.layer.borderColor = [TIDTheme cardBorderColor].CGColor;
	[self.heroCard addSubview:self.terminalBar];

	self.terminalBarLabel = [[UILabel alloc] init];
	self.terminalBarLabel.translatesAutoresizingMaskIntoConstraints = NO;
	self.terminalBarLabel.font = [UIFont monospacedSystemFontOfSize:11 weight:UIFontWeightSemibold];
	self.terminalBarLabel.textColor = [TIDTheme accentColor];
	self.terminalBarLabel.text = @"root@trollinstaller:~$ ./trollinstallerblack";
	self.terminalBarLabel.numberOfLines = 1;
	self.terminalBarLabel.adjustsFontSizeToFitWidth = YES;
	self.terminalBarLabel.minimumScaleFactor = 0.7;
	[self.terminalBar addSubview:self.terminalBarLabel];

	self.statusPill = [[UIView alloc] init];
	self.statusPill.translatesAutoresizingMaskIntoConstraints = NO;
	self.statusPill.layer.cornerRadius = 13;
	self.statusPill.layer.borderWidth = 1;
	self.statusPill.layer.masksToBounds = YES;
	[self.heroCard addSubview:self.statusPill];

	self.statusDot = [[UIView alloc] init];
	self.statusDot.translatesAutoresizingMaskIntoConstraints = NO;
	self.statusDot.layer.cornerRadius = 4;
	[self.statusPill addSubview:self.statusDot];

	self.statusLabel = [[UILabel alloc] init];
	self.statusLabel.translatesAutoresizingMaskIntoConstraints = NO;
	self.statusLabel.font = [UIFont monospacedSystemFontOfSize:11 weight:UIFontWeightBold];
	self.statusLabel.textColor = [TIDTheme textColor];
	self.statusLabel.numberOfLines = 1;
	self.statusLabel.lineBreakMode = NSLineBreakByTruncatingTail;
	self.statusLabel.adjustsFontSizeToFitWidth = YES;
	self.statusLabel.minimumScaleFactor = 0.75;
	[self.statusLabel setContentHuggingPriority:UILayoutPriorityDefaultLow forAxis:UILayoutConstraintAxisHorizontal];
	[self.statusLabel setContentCompressionResistancePriority:UILayoutPriorityDefaultLow forAxis:UILayoutConstraintAxisHorizontal];
	[self.statusPill addSubview:self.statusLabel];

	self.languageButton = [self pillButtonWithTitle:TIDLocalized(@"languageButtonShort") fontSize:12];
	[self.languageButton setContentHuggingPriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisHorizontal];
	[self.languageButton setContentCompressionResistancePriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisHorizontal];
	[self.languageButton addTarget:self action:@selector(languageTapped) forControlEvents:UIControlEventTouchUpInside];

	UIStackView *topRow = [[UIStackView alloc] initWithArrangedSubviews:@[self.statusPill, self.languageButton]];
	topRow.translatesAutoresizingMaskIntoConstraints = NO;
	topRow.axis = UILayoutConstraintAxisHorizontal;
	topRow.alignment = UIStackViewAlignmentCenter;
	topRow.distribution = UIStackViewDistributionFill;
	topRow.spacing = 8;
	[self.heroCard addSubview:topRow];

	self.titleLabel = [self labelWithText:TIDLocalized(@"title") size:28 bold:YES];
	self.subtitleLabel = [self labelWithText:TIDLocalized(@"subtitle") size:13 bold:NO];
	self.remadeByLabel = [self labelWithText:TIDLocalized(@"remadeBy") size:11 bold:NO];
	self.versionLabel = [self labelWithText:TIDLocalized(@"supported") size:11 bold:NO];
	self.darkSwordLabel = [self labelWithText:TIDLocalized(@"darkSword") size:10 bold:NO];
	self.titleLabel.font = [UIFont monospacedSystemFontOfSize:28 weight:UIFontWeightBold];
	self.subtitleLabel.font = [UIFont monospacedSystemFontOfSize:12 weight:UIFontWeightRegular];
	self.remadeByLabel.font = [UIFont monospacedSystemFontOfSize:11 weight:UIFontWeightSemibold];
	self.versionLabel.font = [UIFont monospacedSystemFontOfSize:11 weight:UIFontWeightRegular];
	self.darkSwordLabel.font = [UIFont monospacedSystemFontOfSize:10 weight:UIFontWeightRegular];
	self.remadeByLabel.textColor = [TIDAccentColor() colorWithAlphaComponent:0.92];

	UIStackView *headline = [[UIStackView alloc] initWithArrangedSubviews:@[
		self.titleLabel, self.subtitleLabel, self.remadeByLabel
	]];
	headline.translatesAutoresizingMaskIntoConstraints = NO;
	headline.axis = UILayoutConstraintAxisVertical;
	headline.alignment = UIStackViewAlignmentCenter;
	headline.spacing = 5;
	[self.heroCard addSubview:headline];

	UIStackView *meta = [[UIStackView alloc] initWithArrangedSubviews:@[
		self.versionLabel, self.darkSwordLabel
	]];
	meta.translatesAutoresizingMaskIntoConstraints = NO;
	meta.axis = UILayoutConstraintAxisVertical;
	meta.alignment = UIStackViewAlignmentCenter;
	meta.spacing = 2;
	[self.heroCard addSubview:meta];

	self.recoveryBanner = [[UILabel alloc] init];
	self.recoveryBanner.translatesAutoresizingMaskIntoConstraints = NO;
	self.recoveryBanner.numberOfLines = 4;
	self.recoveryBanner.font = [UIFont systemFontOfSize:11 weight:UIFontWeightSemibold];
	self.recoveryBanner.textColor = [UIColor whiteColor];
	self.recoveryBanner.textAlignment = NSTextAlignmentCenter;
	self.recoveryBanner.backgroundColor = [UIColor colorWithRed:0.48 green:0.10 blue:0.13 alpha:0.92];
	self.recoveryBanner.layer.cornerRadius = 12;
	self.recoveryBanner.layer.borderWidth = 1;
	self.recoveryBanner.layer.borderColor = [TIDFailureColor() colorWithAlphaComponent:0.55].CGColor;
	self.recoveryBanner.layer.masksToBounds = YES;
	self.recoveryBanner.userInteractionEnabled = YES;
	UITapGestureRecognizer *dismissTap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(dismissRecoveryBanner)];
	[self.recoveryBanner addGestureRecognizer:dismissTap];
	if (self.lastAttempt) {
		NSString *summary = [[TIDRecovery shared] summaryForAttempt:self.lastAttempt] ?: @"";
		self.recoveryBanner.text = [NSString stringWithFormat:@"%@\n%@", summary, TIDLocalized(@"tapToHide")];
		[[TIDLogger sharedLogger] log:[NSString stringWithFormat:@"[recovery] %@", summary]];
		[[TIDLogger sharedLogger] log:[NSString stringWithFormat:@"[recovery-raw] %@", [[TIDRecovery shared] rawRecordText]]];
		dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
			[[TIDLogger sharedLogger] flushSync];
		});
	} else {
		self.recoveryBanner.text = @"";
	}
	[self.view addSubview:self.recoveryBanner];

	self.logCard = [[UIView alloc] init];
	self.logCard.translatesAutoresizingMaskIntoConstraints = NO;
	self.logCard.backgroundColor = [TIDTheme cardColor];
	self.logCard.layer.cornerRadius = 18;
	self.logCard.layer.borderWidth = 1;
	self.logCard.layer.borderColor = [TIDTheme cardBorderColor].CGColor;
	self.logCard.layer.masksToBounds = NO;
	[self.view addSubview:self.logCard];

	self.logTitleLabel = [[UILabel alloc] init];
	self.logTitleLabel.translatesAutoresizingMaskIntoConstraints = NO;
	self.logTitleLabel.font = [UIFont monospacedSystemFontOfSize:13 weight:UIFontWeightBold];
	self.logTitleLabel.textColor = [TIDTheme textColor];

	self.logHintLabel = [[UILabel alloc] init];
	self.logHintLabel.translatesAutoresizingMaskIntoConstraints = NO;
	self.logHintLabel.font = [UIFont monospacedSystemFontOfSize:10 weight:UIFontWeightMedium];
	self.logHintLabel.textColor = [TIDTheme mutedTextColor];
	self.logHintLabel.textAlignment = NSTextAlignmentRight;

	UIStackView *logHeader = [[UIStackView alloc] initWithArrangedSubviews:@[
		self.logTitleLabel, self.logHintLabel
	]];
	logHeader.translatesAutoresizingMaskIntoConstraints = NO;
	logHeader.axis = UILayoutConstraintAxisHorizontal;
	logHeader.alignment = UIStackViewAlignmentCenter;
	logHeader.distribution = UIStackViewDistributionEqualSpacing;
	logHeader.spacing = 8;
	[self.logCard addSubview:logHeader];

	self.logView = [[TIDAnimatedLogView alloc] initWithFrame:CGRectZero];
	self.logView.translatesAutoresizingMaskIntoConstraints = NO;
	[self.logCard addSubview:self.logView];

	self.installButton = [UIButton buttonWithType:UIButtonTypeCustom];
	self.installButton.translatesAutoresizingMaskIntoConstraints = NO;
	self.installButton.titleLabel.font = [UIFont monospacedSystemFontOfSize:18 weight:UIFontWeightBold];
	self.installButton.titleLabel.adjustsFontSizeToFitWidth = YES;
	[self.installButton setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
	self.installButton.layer.cornerRadius = 12;
	self.installButton.layer.masksToBounds = NO;
	self.installGradient = [CAGradientLayer layer];
	self.installGradient.frame = self.installButton.bounds;
	self.installGradient.cornerRadius = 12;
	self.installGradient.startPoint = CGPointMake(0.0, 0.5);
	self.installGradient.endPoint = CGPointMake(1.0, 0.5);
	[self.installButton.layer insertSublayer:self.installGradient atIndex:0];

	self.installShineLayer = [CAGradientLayer layer];
	self.installShineLayer.frame = self.installButton.bounds;
	self.installShineLayer.cornerRadius = 12;
	self.installShineLayer.startPoint = CGPointMake(0.0, 0.0);
	self.installShineLayer.endPoint = CGPointMake(1.0, 1.0);
	[self.installButton.layer insertSublayer:self.installShineLayer atIndex:1];

	[self.installButton addTarget:self action:@selector(installTapped) forControlEvents:UIControlEventTouchUpInside];
	[self.view addSubview:self.installButton];

	self.creditsButton = [self pillButtonWithTitle:TIDLocalized(@"credits") fontSize:13];
	[self.creditsButton addTarget:self action:@selector(showCredits) forControlEvents:UIControlEventTouchUpInside];
	self.settingsButton = [self pillButtonWithTitle:TIDLocalized(@"settings") fontSize:13];
	[self.settingsButton addTarget:self action:@selector(showSettings) forControlEvents:UIControlEventTouchUpInside];
	self.diagnosticsButton = [self pillButtonWithTitle:TIDLocalized(@"diagnostics") fontSize:13];
	[self.diagnosticsButton addTarget:self action:@selector(showDiagnostics) forControlEvents:UIControlEventTouchUpInside];

	self.footerStack = [[UIStackView alloc] initWithArrangedSubviews:@[
		self.creditsButton, self.settingsButton, self.diagnosticsButton
	]];
	self.footerStack.translatesAutoresizingMaskIntoConstraints = NO;
	self.footerStack.axis = UILayoutConstraintAxisHorizontal;
	self.footerStack.alignment = UIStackViewAlignmentFill;
	self.footerStack.distribution = UIStackViewDistributionFillEqually;
	self.footerStack.spacing = 10;
	[self.view addSubview:self.footerStack];

	[self.statusPill setContentHuggingPriority:UILayoutPriorityDefaultLow forAxis:UILayoutConstraintAxisHorizontal];
	[self.statusPill setContentCompressionResistancePriority:UILayoutPriorityDefaultLow forAxis:UILayoutConstraintAxisHorizontal];

	UILayoutGuide *safe = self.view.safeAreaLayoutGuide;
	self.recoveryBannerHeight = [self.recoveryBanner.heightAnchor constraintEqualToConstant:self.lastAttempt ? 132 : 0];
	[NSLayoutConstraint activateConstraints:@[
		[self.heroCard.topAnchor constraintEqualToAnchor:safe.topAnchor constant:12],
		[self.heroCard.leadingAnchor constraintEqualToAnchor:safe.leadingAnchor constant:14],
		[self.heroCard.trailingAnchor constraintEqualToAnchor:safe.trailingAnchor constant:-14],

		[self.terminalBar.topAnchor constraintEqualToAnchor:self.heroCard.topAnchor constant:10],
		[self.terminalBar.leadingAnchor constraintEqualToAnchor:self.heroCard.leadingAnchor constant:10],
		[self.terminalBar.trailingAnchor constraintEqualToAnchor:self.heroCard.trailingAnchor constant:-10],
		[self.terminalBar.heightAnchor constraintEqualToConstant:30],
		[self.terminalBarLabel.leadingAnchor constraintEqualToAnchor:self.terminalBar.leadingAnchor constant:10],
		[self.terminalBarLabel.trailingAnchor constraintEqualToAnchor:self.terminalBar.trailingAnchor constant:-10],
		[self.terminalBarLabel.centerYAnchor constraintEqualToAnchor:self.terminalBar.centerYAnchor],

		[topRow.topAnchor constraintEqualToAnchor:self.terminalBar.bottomAnchor constant:10],
		[topRow.leadingAnchor constraintEqualToAnchor:self.heroCard.leadingAnchor constant:12],
		[topRow.trailingAnchor constraintEqualToAnchor:self.heroCard.trailingAnchor constant:-12],
		[self.statusPill.heightAnchor constraintEqualToConstant:26],
		[self.statusPill.widthAnchor constraintGreaterThanOrEqualToConstant:64],
		[self.statusDot.leadingAnchor constraintEqualToAnchor:self.statusPill.leadingAnchor constant:10],
		[self.statusDot.centerYAnchor constraintEqualToAnchor:self.statusPill.centerYAnchor],
		[self.statusDot.widthAnchor constraintEqualToConstant:8],
		[self.statusDot.heightAnchor constraintEqualToConstant:8],
		[self.statusLabel.leadingAnchor constraintEqualToAnchor:self.statusDot.trailingAnchor constant:6],
		[self.statusLabel.trailingAnchor constraintEqualToAnchor:self.statusPill.trailingAnchor constant:10],
		[self.statusLabel.centerYAnchor constraintEqualToAnchor:self.statusPill.centerYAnchor],

		[headline.topAnchor constraintEqualToAnchor:topRow.bottomAnchor constant:10],
		[headline.leadingAnchor constraintEqualToAnchor:self.heroCard.leadingAnchor constant:12],
		[headline.trailingAnchor constraintEqualToAnchor:self.heroCard.trailingAnchor constant:-12],
		[meta.topAnchor constraintEqualToAnchor:headline.bottomAnchor constant:8],
		[meta.leadingAnchor constraintEqualToAnchor:self.heroCard.leadingAnchor constant:12],
		[meta.trailingAnchor constraintEqualToAnchor:self.heroCard.trailingAnchor constant:-12],
		[meta.bottomAnchor constraintEqualToAnchor:self.heroCard.bottomAnchor constant:-12],

		[self.recoveryBanner.topAnchor constraintEqualToAnchor:self.heroCard.bottomAnchor constant:10],
		[self.recoveryBanner.leadingAnchor constraintEqualToAnchor:safe.leadingAnchor constant:16],
		[self.recoveryBanner.trailingAnchor constraintEqualToAnchor:safe.trailingAnchor constant:-16],
		self.recoveryBannerHeight,

		[self.logCard.topAnchor constraintEqualToAnchor:self.recoveryBanner.bottomAnchor constant:10],
		[self.logCard.leadingAnchor constraintEqualToAnchor:safe.leadingAnchor constant:16],
		[self.logCard.trailingAnchor constraintEqualToAnchor:safe.trailingAnchor constant:-16],
		[self.logCard.bottomAnchor constraintEqualToAnchor:self.installButton.topAnchor constant:-12],

		[logHeader.topAnchor constraintEqualToAnchor:self.logCard.topAnchor constant:12],
		[logHeader.leadingAnchor constraintEqualToAnchor:self.logCard.leadingAnchor constant:14],
		[logHeader.trailingAnchor constraintEqualToAnchor:self.logCard.trailingAnchor constant:-14],
		[self.logView.topAnchor constraintEqualToAnchor:logHeader.bottomAnchor constant:8],
		[self.logView.leadingAnchor constraintEqualToAnchor:self.logCard.leadingAnchor constant:2],
		[self.logView.trailingAnchor constraintEqualToAnchor:self.logCard.trailingAnchor constant:-2],
		[self.logView.bottomAnchor constraintEqualToAnchor:self.logCard.bottomAnchor constant:-8],

		[self.installButton.leadingAnchor constraintEqualToAnchor:safe.leadingAnchor constant:16],
		[self.installButton.trailingAnchor constraintEqualToAnchor:safe.trailingAnchor constant:-16],
		[self.installButton.heightAnchor constraintEqualToConstant:56],

		[self.footerStack.topAnchor constraintEqualToAnchor:self.installButton.bottomAnchor constant:10],
		[self.footerStack.leadingAnchor constraintEqualToAnchor:safe.leadingAnchor constant:16],
		[self.footerStack.trailingAnchor constraintEqualToAnchor:safe.trailingAnchor constant:-16],
		[self.footerStack.bottomAnchor constraintEqualToAnchor:safe.bottomAnchor constant:-10],
		[self.footerStack.heightAnchor constraintEqualToConstant:42]
	]];

	[self applyTheme];
	[self applyLocalization];

	NSNotificationCenter *center = [NSNotificationCenter defaultCenter];
	[center addObserver:self
		   selector:@selector(loggerDidAppendUserLine:)
			   name:TIDLoggerDidAppendUserLineNotification
			 object:nil];
	[center addObserver:self
		   selector:@selector(loggerDidClear)
			   name:TIDLoggerDidClearNotification
			 object:nil];
	[center addObserver:self
		   selector:@selector(themeDidChange)
			   name:TIDThemeDidChangeNotification
			 object:nil];
}

- (void)viewDidLayoutSubviews
{
	[super viewDidLayoutSubviews];
	self.backgroundGradient.frame = self.view.bounds;
	self.ambientGlowLayer.frame = CGRectMake(16, -40, CGRectGetWidth(self.view.bounds) - 32, 260);
	self.installGradient.frame = self.installButton.bounds;
	self.installShineLayer.frame = self.installButton.bounds;
}

- (UILabel *)labelWithText:(NSString *)text size:(CGFloat)size bold:(BOOL)bold
{
	UILabel *label = [[UILabel alloc] init];
	label.translatesAutoresizingMaskIntoConstraints = NO;
	label.text = text;
	label.textColor = bold ? [TIDTheme textColor] : [TIDTheme secondaryTextColor];
	label.font = bold ? [UIFont systemFontOfSize:size weight:UIFontWeightSemibold] : [UIFont systemFontOfSize:size];
	label.textAlignment = NSTextAlignmentCenter;
	return label;
}

- (UIButton *)pillButtonWithTitle:(NSString *)title fontSize:(CGFloat)fontSize
{
	UIButton *button = [UIButton buttonWithType:UIButtonTypeSystem];
	button.translatesAutoresizingMaskIntoConstraints = NO;
	button.backgroundColor = [TIDTheme pillColor];
	button.layer.cornerRadius = 10;
	button.layer.borderWidth = 1;
	button.layer.borderColor = [TIDTheme accentColor].CGColor;
	button.titleLabel.font = [UIFont monospacedSystemFontOfSize:fontSize weight:UIFontWeightBold];
	button.titleLabel.lineBreakMode = NSLineBreakByTruncatingTail;
	button.titleLabel.adjustsFontSizeToFitWidth = YES;
	button.titleLabel.minimumScaleFactor = 0.75;
	button.contentEdgeInsets = UIEdgeInsetsMake(8, 10, 8, 10);
	[button setTitleColor:[TIDTheme textColor] forState:UIControlStateNormal];
	[button setTitleColor:[TIDTheme accentColor] forState:UIControlStateHighlighted];
	[button setTitle:title forState:UIControlStateNormal];
	return button;
}

- (void)applyLocalization
{
	self.titleLabel.text = TIDLocalized(@"title");
	self.subtitleLabel.text = TIDLocalized(@"subtitle");
	self.remadeByLabel.text = TIDLocalized(@"remadeBy");
	self.versionLabel.text = TIDLocalized(@"supported");
	self.darkSwordLabel.text = TIDLocalized(@"darkSword");
	self.logTitleLabel.text = TIDLocalized(@"progressTitle");
	self.logHintLabel.text = TIDLocalized(@"progressHint");
	[self.languageButton setTitle:[NSString stringWithFormat:@"[%@]", [TIDLocalized(@"languageButtonShort") uppercaseString]] forState:UIControlStateNormal];
	[self.creditsButton setTitle:[NSString stringWithFormat:@"[%@]", [TIDLocalized(@"credits") uppercaseString]] forState:UIControlStateNormal];
	[self.settingsButton setTitle:[NSString stringWithFormat:@"[%@]", [TIDLocalized(@"settings") uppercaseString]] forState:UIControlStateNormal];
	[self.diagnosticsButton setTitle:[NSString stringWithFormat:@"[%@]", [TIDLocalized(@"diagnostics") uppercaseString]] forState:UIControlStateNormal];
	NSString *dev = self.device.modelIdentifier ?: @"ios";
	NSString *ver = self.device.systemVersion ?: @"17";
	self.terminalBarLabel.text = [NSString stringWithFormat:@"root@%@ ios%@ $ trollinstallerblack --safe", dev, ver];

	NSString *installTitle = TIDLocalized(@"install");
	if (self.installing) {
		installTitle = TIDLocalized(@"installing");
	} else if (self.installFinished) {
		installTitle = self.installSucceeded ? TIDLocalized(@"installed") : TIDLocalized(@"tryAgain");
	} else if (!self.device.isSupported) {
		installTitle = TIDLocalized(@"unsupported");
	}
	[self.installButton setTitle:[NSString stringWithFormat:@">_ %@", [installTitle uppercaseString]] forState:UIControlStateNormal];
	self.installButton.enabled = self.device.isSupported && !self.installing;
	self.installButton.alpha = self.installing ? 0.75 : (self.device.isSupported ? 1.0 : 0.45);

	if (self.lastAttempt) {
		NSString *summary = [[TIDRecovery shared] summaryForAttempt:self.lastAttempt] ?: @"";
		self.recoveryBanner.text = [NSString stringWithFormat:@"%@\n%@", summary, TIDLocalized(@"tapToHide")];
	}

	[self updateStatus];
}

- (void)updateStatus
{
	NSString *text = TIDLocalized(@"statusReady");
	UIColor *color = [TIDTheme secondaryTextColor];
	if (self.installing) {
		text = TIDLocalized(@"statusWorking");
		color = TIDAccentColor();
	} else if (self.installFinished) {
		text = self.installSucceeded ? TIDLocalized(@"statusInstalled") : TIDLocalized(@"statusFailed");
		color = self.installSucceeded ? TIDSuccessColor() : TIDFailureColor();
	}
	self.statusLabel.text = [NSString stringWithFormat:@"[%@]", [text uppercaseString]];
	self.statusDot.backgroundColor = color;
	self.statusLabel.textColor = color;
	self.statusPill.backgroundColor = [color colorWithAlphaComponent:0.10];
	self.statusPill.layer.borderColor = [color colorWithAlphaComponent:0.55].CGColor;
}

- (void)themeDidChange
{
	[self applyTheme];
}

- (void)applyTheme
{
	UIColor *accent = [TIDTheme accentColor];
	UIColor *text = [TIDTheme textColor];
	UIColor *secondary = [TIDTheme secondaryTextColor];

	self.view.backgroundColor = [TIDTheme backgroundColor];
	self.backgroundGradient.colors = TIDCGColorsFromColors([TIDTheme backgroundGradientColors]);
	self.ambientGlowLayer.colors = TIDCGColorsFromColors([TIDTheme ambientGlowColors]);

	for (UIView *card in @[self.heroCard, self.logCard]) {
		card.backgroundColor = [TIDTheme cardColor];
		card.layer.borderColor = [TIDTheme cardBorderColor].CGColor;
		card.layer.shadowColor = [TIDTheme cardShadowColor].CGColor;
		card.layer.shadowOpacity = [TIDTheme cardShadowOpacity];
		card.layer.shadowRadius = 16;
		card.layer.shadowOffset = CGSizeMake(0, 8);
	}

	self.terminalBar.backgroundColor = [UIColor colorWithWhite:0.03 alpha:0.98];
	self.terminalBar.layer.borderColor = [accent colorWithAlphaComponent:0.55].CGColor;
	self.terminalBarLabel.textColor = accent;

	for (UIButton *button in @[self.languageButton, self.creditsButton, self.settingsButton, self.diagnosticsButton]) {
		button.backgroundColor = [TIDTheme pillColor];
		button.layer.borderColor = [accent colorWithAlphaComponent:0.70].CGColor;
		button.layer.shadowColor = accent.CGColor;
		button.layer.shadowOpacity = [TIDTheme glowShadowOpacity] * 0.25;
		button.layer.shadowRadius = 4;
		button.layer.shadowOffset = CGSizeMake(0, 2);
		[button setTitleColor:text forState:UIControlStateNormal];
		[button setTitleColor:accent forState:UIControlStateHighlighted];
	}

	self.titleLabel.textColor = text;
	self.subtitleLabel.textColor = secondary;
	self.remadeByLabel.textColor = [accent colorWithAlphaComponent:0.90];
	self.versionLabel.textColor = secondary;
	self.darkSwordLabel.textColor = secondary;
	self.logTitleLabel.textColor = text;
	self.logHintLabel.textColor = [TIDTheme mutedTextColor];
	self.recoveryBanner.layer.borderColor = [[TIDTheme failureColor] colorWithAlphaComponent:0.55].CGColor;

	self.statusDot.layer.shadowColor = accent.CGColor;
	self.statusDot.layer.shadowOpacity = [TIDTheme glowShadowOpacity] * 1.7;
	self.statusDot.layer.shadowRadius = 4;
	self.statusDot.layer.shadowOffset = CGSizeZero;

	self.installGradient.colors = TIDCGColorsFromColors([TIDTheme installGradientColors]);
	self.installShineLayer.colors = TIDCGColorsFromColors([TIDTheme installShineColors]);
	self.installButton.layer.borderWidth = 1.5;
	self.installButton.layer.borderColor = [accent colorWithAlphaComponent:0.85].CGColor;
	self.installButton.layer.shadowColor = accent.CGColor;
	self.installButton.layer.shadowOpacity = [TIDTheme glowShadowOpacity];
	self.installButton.layer.shadowRadius = 10;
	self.installButton.layer.shadowOffset = CGSizeMake(0, 6);

	[self updateStatus];
}

- (NSString *)displayTextForUserLine:(NSString *)line
{
	if ([line hasPrefix:@"[*] "]) return [line substringFromIndex:4];
	if ([line hasPrefix:@"[+] "]) return [line substringFromIndex:4];
	if ([line hasPrefix:@"[!] "]) return [line substringFromIndex:4];
	return line ?: @"";
}

- (void)languageTapped
{
	[[TIDLanguageManager shared] toggle];
	[self applyLocalization];
	NSString *name = ([TIDLanguageManager shared].language == TIDLanguageIdentifierRussian) ? @"ru" : @"en";
	[[TIDLogger sharedLogger] log:[NSString stringWithFormat:@"[language] %@", name]];
	[[TIDLogger sharedLogger] flush];
}

- (void)loggerDidAppendUserLine:(NSNotification *)notification
{
	NSDictionary *info = notification.userInfo ?: @{};
	NSString *line = info[TIDLoggerUserLineKey] ?: @"";
	NSString *kind = info[TIDLoggerUserLineKindKey] ?: @"progress";
	[self.logView showText:[self displayTextForUserLine:line] kind:kind];
}

- (void)loggerDidClear
{
	[self.logView clearLogs];
}

- (void)dismissRecoveryBanner
{
	[[TIDRecovery shared] markFinished];
	self.lastAttempt = nil;
	self.recoveryBanner.text = @"";
	[UIView animateWithDuration:0.25 animations:^{
		self.recoveryBannerHeight.constant = 0;
		[self.view layoutIfNeeded];
	}];
}

- (void)installTapped
{
	if (self.installing) return;
	self.installing = YES;
	self.installFinished = NO;
	self.installSucceeded = NO;
	[self.logView clearLogs];

	[self applyLocalization];
	[[TIDLogger sharedLogger] clear];
	[[TIDRecovery shared] beginAttempt];
	[[TIDLogger sharedLogger] log:[NSString stringWithFormat:@"[settings] %@", [TIDSettings shared].logDescription]];
	[[TIDRecovery shared] setStage:@"install-tapped" detail:[NSString stringWithFormat:@"iOS %@ | %@",
	                              self.device.systemVersion ?: @"unknown", [TIDSettings shared].logDescription]];

	__weak typeof(self) weakSelf = self;
	TIDInstaller *installer = [[TIDInstaller alloc] init];
	[installer startInstallWithCompletion:^(BOOL success) {
		__strong typeof(weakSelf) self = weakSelf;
		if (!self) return;
		self.installing = NO;
		self.installFinished = YES;
		self.installSucceeded = success;
		[self.logView setFinished:success];
		[self applyLocalization];
	}];
}

- (void)showSettings
{
	TIDSettingsViewController *settings = [[TIDSettingsViewController alloc] init];
	UINavigationController *navigation = [[UINavigationController alloc] initWithRootViewController:settings];
	navigation.modalPresentationStyle = UIModalPresentationFullScreen;
	[self presentViewController:navigation animated:YES completion:nil];
	[[TIDLogger sharedLogger] log:[NSString stringWithFormat:@"[settings] opened: %@", [TIDSettings shared].logDescription]];
	[[TIDLogger sharedLogger] flush];
}

- (void)showDiagnostics
{
	NSString *raw = [[TIDRecovery shared] rawRecordText] ?: @"";
	NSArray *lines = [raw componentsSeparatedByString:@"\n"];
	NSUInteger visibleCount = lines.count < 18 ? lines.count : 18;
	NSArray *visible = [lines subarrayWithRange:NSMakeRange(0, visibleCount)];
	NSString *message = [visible componentsJoinedByString:@"\n"];
	if (lines.count > visibleCount) {
		message = [message stringByAppendingFormat:TIDLocalized(@"diagMore"), (unsigned long)(lines.count - visibleCount)];
	}
	UIAlertController *alert = [UIAlertController alertControllerWithTitle:TIDLocalized(@"diagTitle") message:message preferredStyle:UIAlertControllerStyleAlert];
	[alert addAction:[UIAlertAction actionWithTitle:TIDLocalized(@"ok") style:UIAlertActionStyleDefault handler:nil]];
	[self presentViewController:alert animated:YES completion:nil];
	[[TIDLogger sharedLogger] log:[NSString stringWithFormat:@"[diagnostics] %@", raw]];
	[[TIDLogger sharedLogger] flush];
}

- (void)showCredits
{
	NSString *credits = [NSString stringWithFormat:@"Based on TrollInstallerX by Alfie CG\n\nforcequit, alfiecg24, opa334, Kaspersky, wh1te4ever, xina520, staturnz, DTCalabro, felix-pb, kok3shidoll, Zhuowei, dhinakg, aaronp613, JJTech, rooootdev (lara)\n\n%@\n%@\n%@\n\n%@",
	                     TIDLocalized(@"madeBy"), TIDLocalized(@"empire"), TIDLocalized(@"empireCredit"), TIDLocalized(@"testedOn")];
	UIAlertController *alert = [UIAlertController alertControllerWithTitle:TIDLocalized(@"creditsTitle") message:credits preferredStyle:UIAlertControllerStyleAlert];
	[alert addAction:[UIAlertAction actionWithTitle:TIDLocalized(@"ok") style:UIAlertActionStyleDefault handler:nil]];
	[self presentViewController:alert animated:YES completion:nil];
}

- (void)dealloc
{
	[[NSNotificationCenter defaultCenter] removeObserver:self];
}

@end
