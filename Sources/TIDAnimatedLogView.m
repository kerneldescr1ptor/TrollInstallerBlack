#import "TIDAnimatedLogView.h"
#import "TIDTheme.h"

@interface TIDAnimatedLogItemView ()
@property (nonatomic, strong) UILabel *label;
@property (nonatomic, strong) UIActivityIndicatorView *spinner;
@property (nonatomic, strong) UIImageView *statusImageView;
@property (nonatomic, strong) UIView *dotView;
@property (nonatomic, strong) UIColor *statusTintColor;
@property (nonatomic, copy, readwrite) NSString *text;
@property (nonatomic, copy, readwrite) NSString *kind;
@property (nonatomic, assign, readwrite) BOOL completed;
@end

@implementation TIDAnimatedLogItemView

- (instancetype)initWithText:(NSString *)text kind:(NSString *)kind
{
	self = [super init];
	if (!self) return nil;

	_text = [text copy] ?: @"";
	_kind = [kind copy] ?: @"progress";
	self.translatesAutoresizingMaskIntoConstraints = NO;
	self.alpha = 0.0;
	self.transform = CGAffineTransformMakeTranslation(0, 10);

	[[NSNotificationCenter defaultCenter] addObserver:self
	                                         selector:@selector(applyTheme)
	                                             name:TIDThemeDidChangeNotification
	                                           object:nil];

	UIColor *accent = [TIDTheme accentColor];
	UIColor *success = [TIDTheme successColor];
	UIColor *failure = [TIDTheme failureColor];

	self.dotView = [[UIView alloc] init];
	self.dotView.translatesAutoresizingMaskIntoConstraints = NO;
	self.dotView.layer.cornerRadius = 3;
	self.dotView.backgroundColor = accent;
	[self addSubview:self.dotView];

	self.spinner = [[UIActivityIndicatorView alloc] initWithActivityIndicatorStyle:UIActivityIndicatorViewStyleMedium];
	self.spinner.translatesAutoresizingMaskIntoConstraints = NO;
	self.spinner.color = accent;
	self.spinner.hidesWhenStopped = YES;
	[self addSubview:self.spinner];

	UIImage *statusImage = nil;
	UIColor *statusTint = accent;
	if ([self.kind isEqualToString:@"success"] || [self.kind isEqualToString:@"ready"]) {
		statusImage = [UIImage systemImageNamed:@"checkmark.circle.fill"];
		statusTint = success;
	} else if ([self.kind isEqualToString:@"error"]) {
		statusImage = [UIImage systemImageNamed:@"exclamationmark.circle.fill"];
		statusTint = failure;
	} else if ([self.kind isEqualToString:@"info"]) {
		statusImage = [UIImage systemImageNamed:@"info.circle.fill"];
		statusTint = accent;
	}
	_statusTintColor = statusTint;

	self.statusImageView = [[UIImageView alloc] initWithImage:statusImage];
	self.statusImageView.translatesAutoresizingMaskIntoConstraints = NO;
	self.statusImageView.contentMode = UIViewContentModeScaleAspectFit;
	self.statusImageView.tintColor = statusTint;
	self.statusImageView.hidden = (statusImage == nil);

	self.label = [[UILabel alloc] init];
	self.label.translatesAutoresizingMaskIntoConstraints = NO;
	self.label.text = self.text;
	self.label.numberOfLines = 0;
	self.label.font = [UIFont monospacedSystemFontOfSize:13 weight:UIFontWeightSemibold];
	self.label.textColor = [TIDTheme textColor];
	[self addSubview:self.label];
	[self addSubview:self.statusImageView];

	[NSLayoutConstraint activateConstraints:@[
		[self.dotView.leadingAnchor constraintEqualToAnchor:self.leadingAnchor constant:2],
		[self.dotView.centerYAnchor constraintEqualToAnchor:self.centerYAnchor],
		[self.dotView.widthAnchor constraintEqualToConstant:6],
		[self.dotView.heightAnchor constraintEqualToConstant:6],

		[self.spinner.leadingAnchor constraintEqualToAnchor:self.dotView.trailingAnchor constant:10],
		[self.spinner.centerYAnchor constraintEqualToAnchor:self.centerYAnchor],
		[self.spinner.widthAnchor constraintEqualToConstant:22],
		[self.spinner.heightAnchor constraintEqualToConstant:22],

		[self.statusImageView.leadingAnchor constraintEqualToAnchor:self.spinner.leadingAnchor],
		[self.statusImageView.centerYAnchor constraintEqualToAnchor:self.spinner.centerYAnchor],
		[self.statusImageView.widthAnchor constraintEqualToConstant:22],
		[self.statusImageView.heightAnchor constraintEqualToConstant:22],

		[self.label.leadingAnchor constraintEqualToAnchor:self.spinner.trailingAnchor constant:10],
		[self.label.trailingAnchor constraintEqualToAnchor:self.trailingAnchor constant:-4],
		[self.label.topAnchor constraintEqualToAnchor:self.topAnchor constant:4],
		[self.label.bottomAnchor constraintEqualToAnchor:self.bottomAnchor constant:-4],
	]];

	BOOL finalState = ![self.kind isEqualToString:@"progress"];
	self.completed = finalState;
	if (finalState) {
		[self.spinner stopAnimating];
		self.spinner.hidden = YES;
		self.statusImageView.hidden = (statusImage == nil);
		self.label.font = [UIFont monospacedSystemFontOfSize:12 weight:UIFontWeightRegular];
		self.label.textColor = [TIDTheme secondaryTextColor];
		self.dotView.backgroundColor = statusTint;
	} else {
		[self.spinner startAnimating];
	}

	return self;
}

- (void)complete
{
	if (self.completed) return;
	self.completed = YES;

	UIColor *success = [TIDTheme successColor];
	self.statusTintColor = success;
	UIImage *image = [UIImage systemImageNamed:@"checkmark.circle.fill"];
	self.statusImageView.image = image;
	self.statusImageView.tintColor = success;
	self.statusImageView.hidden = (image == nil);

	[UIView animateWithDuration:0.25 animations:^{
		self.spinner.alpha = 0.0;
		self.label.font = [UIFont monospacedSystemFontOfSize:12 weight:UIFontWeightRegular];
		self.label.textColor = [TIDTheme secondaryTextColor];
		self.dotView.backgroundColor = success;
	} completion:^(BOOL finished) {
		[self.spinner stopAnimating];
		self.spinner.hidden = YES;
	}];

	UIImpactFeedbackGenerator *feedback = [[UIImpactFeedbackGenerator alloc] initWithStyle:UIImpactFeedbackStyleLight];
	[feedback impactOccurred];
}

- (void)applyTheme
{
	UIColor *accent = [TIDTheme accentColor];
	UIColor *success = [TIDTheme successColor];
	UIColor *failure = [TIDTheme failureColor];
	UIColor *tint = accent;
	if ([self.kind isEqualToString:@"success"] || [self.kind isEqualToString:@"ready"]) {
		tint = success;
	} else if ([self.kind isEqualToString:@"error"]) {
		tint = failure;
	} else if (self.statusTintColor && self.completed) {
		tint = self.statusTintColor;
	}
	self.statusTintColor = tint;

	self.spinner.color = accent;
	self.statusImageView.tintColor = tint;
	self.label.textColor = self.completed ? [TIDTheme secondaryTextColor] : [TIDTheme textColor];
	self.dotView.backgroundColor = tint;
}

- (void)dealloc
{
	[[NSNotificationCenter defaultCenter] removeObserver:self];
}

@end

@interface TIDAnimatedLogView ()
@property (nonatomic, strong) UIStackView *stackView;
@end

@implementation TIDAnimatedLogView

- (instancetype)initWithFrame:(CGRect)frame
{
	self = [super initWithFrame:frame];
	if (!self) return nil;

	self.backgroundColor = [UIColor clearColor];
	self.showsVerticalScrollIndicator = NO;
	self.showsHorizontalScrollIndicator = NO;
	self.alwaysBounceVertical = YES;
	self.clipsToBounds = YES;

	self.stackView = [[UIStackView alloc] init];
	self.stackView.axis = UILayoutConstraintAxisVertical;
	self.stackView.alignment = UIStackViewAlignmentFill;
	self.stackView.distribution = UIStackViewDistributionEqualSpacing;
	self.stackView.spacing = 10;
	self.stackView.translatesAutoresizingMaskIntoConstraints = NO;
	[self addSubview:self.stackView];

	UILayoutGuide *content = self.contentLayoutGuide;
	UILayoutGuide *frameGuide = self.frameLayoutGuide;
	[NSLayoutConstraint activateConstraints:@[
		[self.stackView.topAnchor constraintEqualToAnchor:content.topAnchor constant:10],
		[self.stackView.leadingAnchor constraintEqualToAnchor:frameGuide.leadingAnchor constant:14],
		[self.stackView.trailingAnchor constraintEqualToAnchor:frameGuide.trailingAnchor constant:-14],
		[self.stackView.bottomAnchor constraintEqualToAnchor:content.bottomAnchor constant:-10],
		[self.stackView.widthAnchor constraintEqualToAnchor:frameGuide.widthAnchor constant:-28],
	]];

	return self;
}

- (void)showText:(NSString *)text kind:(NSString *)kind
{
	if (![NSThread isMainThread]) {
		dispatch_async(dispatch_get_main_queue(), ^{
			[self showText:text kind:kind];
		});
		return;
	}

	for (TIDAnimatedLogItemView *item in self.stackView.arrangedSubviews) {
		if ([item isKindOfClass:[TIDAnimatedLogItemView class]] && !item.completed) {
			[item complete];
		}
	}

	TIDAnimatedLogItemView *item = [[TIDAnimatedLogItemView alloc] initWithText:text kind:kind];
	[self.stackView addArrangedSubview:item];
	[NSLayoutConstraint activateConstraints:@[
		[item.heightAnchor constraintGreaterThanOrEqualToConstant:30]
	]];

	[self enforceVisibleLimit];

	[UIView animateWithDuration:0.35
						  delay:0.0
		 usingSpringWithDamping:0.9
		  initialSpringVelocity:1.4
						options:UIViewAnimationOptionCurveEaseOut
					 animations:^{
		item.alpha = 1.0;
		item.transform = CGAffineTransformIdentity;
		[self layoutIfNeeded];
	} completion:^(BOOL finished) {
		[self scrollToBottomAnimated:YES];
	}];
}

- (void)enforceVisibleLimit
{
	while (self.stackView.arrangedSubviews.count > 8) {
		UIView *oldest = self.stackView.arrangedSubviews.firstObject;
		[self.stackView removeArrangedSubview:oldest];
		[oldest removeFromSuperview];
	}
}

- (void)scrollToBottomAnimated:(BOOL)animated
{
	CGFloat bottom = self.contentSize.height - self.bounds.size.height;
	if (bottom < 0) bottom = 0;
	[self setContentOffset:CGPointMake(0, bottom) animated:animated];
}

- (void)clearLogs
{
	dispatch_async(dispatch_get_main_queue(), ^{
		for (UIView *view in self.stackView.arrangedSubviews.copy) {
			[self.stackView removeArrangedSubview:view];
			[view removeFromSuperview];
		}
		[self setContentOffset:CGPointZero animated:NO];
	});
}

- (void)setFinished:(BOOL)success
{
	dispatch_async(dispatch_get_main_queue(), ^{
		for (TIDAnimatedLogItemView *item in self.stackView.arrangedSubviews) {
			if (![item isKindOfClass:[TIDAnimatedLogItemView class]]) continue;
			if (success) {
				[item complete];
			} else if (!item.completed && [item.kind isEqualToString:@"progress"]) {
				UIColor *failure = [TIDTheme failureColor];
				UIImage *image = [UIImage systemImageNamed:@"exclamationmark.circle.fill"];
				item.statusImageView.image = image;
				item.statusImageView.tintColor = failure;
				item.statusTintColor = failure;
				item.statusImageView.hidden = (image == nil);
				[item.spinner stopAnimating];
				item.spinner.hidden = YES;
				item.completed = YES;
			}
		}
	});
}

@end
