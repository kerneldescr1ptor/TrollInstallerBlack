#import "TIDRootViewController.h"
#import "TIDDevice.h"
#import "TIDInstaller.h"
#import "TIDLogger.h"
#import "TIDRecovery.h"
#import "TIDLanguage.h"

@interface TIDRootViewController () <UITextViewDelegate>
@property (nonatomic, strong) UILabel *titleLabel;
@property (nonatomic, strong) UILabel *subtitleLabel;
@property (nonatomic, strong) UILabel *madeByLabel;
@property (nonatomic, strong) UILabel *empireLabel;
@property (nonatomic, strong) UILabel *empireHelpLabel;
@property (nonatomic, strong) UILabel *versionLabel;
@property (nonatomic, strong) UILabel *darkSwordLabel;
@property (nonatomic, strong) UIButton *installButton;
@property (nonatomic, strong) UIButton *creditsButton;
@property (nonatomic, strong) UIButton *diagnosticsButton;
@property (nonatomic, strong) UIButton *languageButton;
@property (nonatomic, strong) UITextView *logView;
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
	self.view.backgroundColor = [UIColor colorWithRed:0x12/255.0 green:0x12/255.0 blue:0x12/255.0 alpha:1.0];
	self.device = [TIDDevice currentDevice];

	self.titleLabel = [self labelWithText:TIDLocalized(@"title") size:30 bold:YES];
	self.subtitleLabel = [self labelWithText:TIDLocalized(@"subtitle") size:16 bold:NO];
	self.madeByLabel = [self labelWithText:TIDLocalized(@"madeBy") size:12 bold:NO];
	self.madeByLabel.numberOfLines = 0;
	self.madeByLabel.textAlignment = NSTextAlignmentCenter;
	self.empireLabel = [self labelWithText:TIDLocalized(@"empire") size:12 bold:NO];
	self.empireHelpLabel = [self labelWithText:TIDLocalized(@"empireCredit") size:11 bold:NO];
	self.empireHelpLabel.numberOfLines = 0;
	self.empireHelpLabel.textAlignment = NSTextAlignmentCenter;
	self.versionLabel = [self labelWithText:TIDLocalized(@"supported") size:14 bold:NO];
	self.darkSwordLabel = [self labelWithText:TIDLocalized(@"darkSword") size:12 bold:NO];

	self.languageButton = [UIButton buttonWithType:UIButtonTypeSystem];
	self.languageButton.translatesAutoresizingMaskIntoConstraints = NO;
	[self.languageButton setTitle:TIDLocalized(@"languageButton") forState:UIControlStateNormal];
	[self.languageButton.titleLabel setFont:[UIFont systemFontOfSize:12 weight:UIFontWeightSemibold]];
	[self.languageButton addTarget:self action:@selector(languageTapped) forControlEvents:UIControlEventTouchUpInside];

	// Shown after a reboot: the last persisted stage and the recorded error.
	self.lastAttempt = [[TIDRecovery shared] unfinishedAttempt];
	self.recoveryBanner = [[UILabel alloc] init];
	self.recoveryBanner.translatesAutoresizingMaskIntoConstraints = NO;
	self.recoveryBanner.numberOfLines = 0;
	self.recoveryBanner.font = [UIFont systemFontOfSize:12 weight:UIFontWeightSemibold];
	self.recoveryBanner.textColor = [UIColor whiteColor];
	self.recoveryBanner.backgroundColor = [UIColor colorWithRed:0.55 green:0.10 blue:0.10 alpha:0.92];
	self.recoveryBanner.layer.cornerRadius = 8;
	self.recoveryBanner.clipsToBounds = YES;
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

	UIStackView *header = [[UIStackView alloc] initWithArrangedSubviews:@[
		self.titleLabel, self.subtitleLabel, self.madeByLabel, self.empireLabel,
		self.empireHelpLabel, self.versionLabel, self.darkSwordLabel, self.languageButton
	]];
	header.axis = UILayoutConstraintAxisVertical;
	header.spacing = 4;
	header.alignment = UIStackViewAlignmentCenter;
	header.translatesAutoresizingMaskIntoConstraints = NO;
	[self.view addSubview:header];

	self.installButton = [UIButton buttonWithType:UIButtonTypeSystem];
	self.installButton.translatesAutoresizingMaskIntoConstraints = NO;
	[self.installButton.titleLabel setFont:[UIFont systemFontOfSize:20 weight:UIFontWeightSemibold]];
	[self.installButton setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
	self.installButton.backgroundColor = [UIColor colorWithWhite:1.0 alpha:0.15];
	self.installButton.layer.cornerRadius = 10;
	[self.installButton addTarget:self action:@selector(installTapped) forControlEvents:UIControlEventTouchUpInside];
	self.installButton.enabled = self.device.isSupported;
	[self.view addSubview:self.installButton];

	self.logView = [[UITextView alloc] init];
	self.logView.translatesAutoresizingMaskIntoConstraints = NO;
	self.logView.backgroundColor = [UIColor colorWithWhite:1.0 alpha:0.10];
	self.logView.textColor = [UIColor whiteColor];
	self.logView.font = [UIFont fontWithName:@"Menlo" size:11] ?: [UIFont systemFontOfSize:11];
	self.logView.editable = NO;
	self.logView.layer.cornerRadius = 10;
	self.logView.text = [TIDLogger sharedLogger].text;
	[self.view addSubview:self.logView];

	self.creditsButton = [UIButton buttonWithType:UIButtonTypeSystem];
	self.creditsButton.translatesAutoresizingMaskIntoConstraints = NO;
	[self.creditsButton setTitle:TIDLocalized(@"credits") forState:UIControlStateNormal];
	[self.creditsButton addTarget:self action:@selector(showCredits) forControlEvents:UIControlEventTouchUpInside];
	[self.view addSubview:self.creditsButton];

	self.diagnosticsButton = [UIButton buttonWithType:UIButtonTypeSystem];
	self.diagnosticsButton.translatesAutoresizingMaskIntoConstraints = NO;
	[self.diagnosticsButton setTitle:TIDLocalized(@"diagnostics") forState:UIControlStateNormal];
	[self.diagnosticsButton addTarget:self action:@selector(showDiagnostics) forControlEvents:UIControlEventTouchUpInside];
	[self.view addSubview:self.diagnosticsButton];

	UILayoutGuide *safe = self.view.safeAreaLayoutGuide;
	self.recoveryBannerHeight = [self.recoveryBanner.heightAnchor constraintEqualToConstant:self.lastAttempt ? 170 : 0];
	[NSLayoutConstraint activateConstraints:@[
		[header.topAnchor constraintEqualToAnchor:safe.topAnchor constant:24],
		[header.leadingAnchor constraintEqualToAnchor:safe.leadingAnchor constant:16],
		[header.trailingAnchor constraintEqualToAnchor:safe.trailingAnchor constant:-16],
		[self.recoveryBanner.topAnchor constraintEqualToAnchor:header.bottomAnchor constant:12],
		[self.recoveryBanner.leadingAnchor constraintEqualToAnchor:safe.leadingAnchor constant:16],
		[self.recoveryBanner.trailingAnchor constraintEqualToAnchor:safe.trailingAnchor constant:-16],
		self.recoveryBannerHeight,
		[self.logView.topAnchor constraintEqualToAnchor:self.recoveryBanner.bottomAnchor constant:12],
		[self.logView.leadingAnchor constraintEqualToAnchor:safe.leadingAnchor constant:16],
		[self.logView.trailingAnchor constraintEqualToAnchor:safe.trailingAnchor constant:-16],
		[self.logView.bottomAnchor constraintEqualToAnchor:self.installButton.topAnchor constant:-16],
		[self.installButton.leadingAnchor constraintEqualToAnchor:safe.leadingAnchor constant:16],
		[self.installButton.trailingAnchor constraintEqualToAnchor:safe.trailingAnchor constant:-16],
		[self.installButton.heightAnchor constraintEqualToConstant:56],
		[self.creditsButton.topAnchor constraintEqualToAnchor:self.installButton.bottomAnchor constant:8],
		[self.creditsButton.centerXAnchor constraintEqualToAnchor:safe.centerXAnchor],
		[self.diagnosticsButton.topAnchor constraintEqualToAnchor:self.creditsButton.bottomAnchor constant:4],
		[self.diagnosticsButton.centerXAnchor constraintEqualToAnchor:safe.centerXAnchor],
		[self.diagnosticsButton.bottomAnchor constraintEqualToAnchor:safe.bottomAnchor constant:-8],
	]];

	[self applyLocalization];

	[[NSNotificationCenter defaultCenter] addObserver:self
		selector:@selector(loggerDidUpdate)
		name:@"TIDLoggerDidUpdateNotification"
		object:nil];
}

- (UILabel *)labelWithText:(NSString *)text size:(CGFloat)size bold:(BOOL)bold
{
	UILabel *label = [[UILabel alloc] init];
	label.translatesAutoresizingMaskIntoConstraints = NO;
	label.text = text;
	label.textColor = [UIColor colorWithWhite:1.0 alpha:bold ? 1.0 : 0.55];
	label.font = bold ? [UIFont systemFontOfSize:size weight:UIFontWeightSemibold] : [UIFont systemFontOfSize:size];
	label.textAlignment = NSTextAlignmentCenter;
	return label;
}

- (void)applyLocalization
{
	self.titleLabel.text = TIDLocalized(@"title");
	self.subtitleLabel.text = TIDLocalized(@"subtitle");
	self.madeByLabel.text = TIDLocalized(@"madeBy");
	self.empireLabel.text = TIDLocalized(@"empire");
	self.empireHelpLabel.text = TIDLocalized(@"empireCredit");
	self.versionLabel.text = TIDLocalized(@"supported");
	self.darkSwordLabel.text = TIDLocalized(@"darkSword");
	[self.languageButton setTitle:TIDLocalized(@"languageButton") forState:UIControlStateNormal];
	[self.creditsButton setTitle:TIDLocalized(@"credits") forState:UIControlStateNormal];
	[self.diagnosticsButton setTitle:TIDLocalized(@"diagnostics") forState:UIControlStateNormal];

	if (self.installing) {
		[self.installButton setTitle:TIDLocalized(@"installing") forState:UIControlStateNormal];
	} else if (self.installFinished) {
		[self.installButton setTitle:self.installSucceeded ? TIDLocalized(@"installed") : TIDLocalized(@"tryAgain") forState:UIControlStateNormal];
	} else {
		[self.installButton setTitle:self.device.isSupported ? TIDLocalized(@"install") : TIDLocalized(@"unsupported") forState:UIControlStateNormal];
	}

	if (self.lastAttempt) {
		NSString *summary = [[TIDRecovery shared] summaryForAttempt:self.lastAttempt] ?: @"";
		self.recoveryBanner.text = [NSString stringWithFormat:@"%@\n%@", summary, TIDLocalized(@"tapToHide")];
	}
}

- (void)languageTapped
{
	[[TIDLanguageManager shared] toggle];
	[self applyLocalization];
	NSString *name = ([TIDLanguageManager shared].language == TIDLanguageIdentifierRussian) ? @"ru" : @"en";
	[[TIDLogger sharedLogger] log:[NSString stringWithFormat:@"[language] %@", name]];
	[[TIDLogger sharedLogger] flushSync];
}

- (void)loggerDidUpdate
{
	self.logView.text = [TIDLogger sharedLogger].text;
	[self.logView scrollRectToVisible:CGRectMake(0, self.logView.contentSize.height - 1, 1, 1) animated:NO];
}

- (void)dismissRecoveryBanner
{
	[[TIDRecovery shared] markFinished];
	self.lastAttempt = nil;
	self.recoveryBanner.text = @"";
	self.recoveryBannerHeight.constant = 0;
}

- (void)installTapped
{
	if (self.installing) return;
	self.installing = YES;
	self.installFinished = NO;
	self.installSucceeded = NO;
	self.installButton.enabled = NO;
	[self applyLocalization];
	[[TIDLogger sharedLogger] clear];
	[[TIDRecovery shared] beginAttempt];
	[[TIDRecovery shared] setStage:@"install-tapped" detail:[NSString stringWithFormat:@"iOS %@", self.device.systemVersion ?: @"unknown"]];

	__weak typeof(self) weakSelf = self;
	TIDInstaller *installer = [[TIDInstaller alloc] init];
	[installer startInstallWithCompletion:^(BOOL success) {
		__strong typeof(weakSelf) self = weakSelf;
		if (!self) return;
		self.installing = NO;
		self.installFinished = YES;
		self.installSucceeded = success;
		self.installButton.enabled = YES;
		[self applyLocalization];
	}];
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
	[[TIDLogger sharedLogger] flushSync];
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
