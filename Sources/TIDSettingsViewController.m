#import "TIDSettingsViewController.h"
#import "TIDLanguage.h"
#import "TIDSettings.h"
#import "TIDTheme.h"
#import "Lara/offsets.h"

typedef NS_ENUM(NSInteger, TIDSettingsSection) {
    TIDSettingsSectionAppearance = 0,
    TIDSettingsSectionKernel,
    TIDSettingsSectionEscalation,
    TIDSettingsSectionWindow,
    TIDSettingsSectionOffsets,
    TIDSettingsSectionReset
};

@interface TIDSettingsViewController () <UIDocumentPickerDelegate, UITextFieldDelegate, UIAlertViewDelegate>
@property (nonatomic, strong) NSArray<NSDictionary *> *offsetRows;
@property (nonatomic, strong) UISlider *hueSlider;
@property (nonatomic, assign) BOOL hueSliderTracking;
@end

@implementation TIDSettingsViewController

- (instancetype)init
{
    return [self initWithStyle:UITableViewStyleGrouped];
}

- (instancetype)initWithStyle:(UITableViewStyle)style
{
    self = [super initWithStyle:UITableViewStyleGrouped];
    if (self) {
        _offsetRows = @[
            @{ @"key": TIDSettingProcROOffsetKey, @"title": @"proc.proc_ro", @"default": @(0x18) },
            @{ @"key": TIDSettingProcPIDOffsetKey, @"title": @"proc.pid", @"default": @(0x60) },
            @{ @"key": TIDSettingProcFlagOffsetKey, @"title": @"proc.flag", @"default": @(0x454) },
            @{ @"key": TIDSettingProcROUcredOffsetKey, @"title": @"proc_ro.ucred", @"default": @(0x20) },
            @{ @"key": TIDSettingUcredLabelOffsetKey, @"title": @"ucred.label", @"default": @(0x78) },
            @{ @"key": TIDSettingUcredUIDOffsetKey, @"title": @"ucred.uid", @"default": @(0x18) },
            @{ @"key": TIDSettingUcredRUIDOffsetKey, @"title": @"ucred.ruid", @"default": @(0x1C) },
            @{ @"key": TIDSettingUcredSVUIDOffsetKey, @"title": @"ucred.svuid", @"default": @(0x20) },
            @{ @"key": TIDSettingUcredGroupsOffsetKey, @"title": @"ucred.groups", @"default": @(0x28) },
            @{ @"key": TIDSettingUcredRGIDOffsetKey, @"title": @"ucred.rgid", @"default": @(0x68) },
            @{ @"key": TIDSettingUcredSVGIDOffsetKey, @"title": @"ucred.svgid", @"default": @(0x6C) },
            @{ @"key": TIDSettingLabelSlotOffsetKey, @"title": @"label.sandbox_slot", @"default": @(0x10) },
            @{ @"key": TIDSettingProcSVUIDOffsetKey, @"title": @"proc.svuid", @"default": @(0x3C) },
            @{ @"key": TIDSettingProcSVGIDOffsetKey, @"title": @"proc.svgid", @"default": @(0x40) },
            @{ @"key": TIDSettingTaskTokensOffsetKey, @"title": @"proc_ro.task_tokens", @"default": @(0x40) },
            @{ @"key": TIDSettingAuditTokenOffsetKey, @"title": @"task_token_ro.audit_token", @"default": @(0x08) }
        ];
    }
    return self;
}

- (void)viewDidLoad
{
    [super viewDidLoad];
    self.title = TIDLocalized(@"settingsTitle");
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc]
        initWithBarButtonSystemItem:UIBarButtonSystemItemDone
        target:self
        action:@selector(doneTapped)];
    self.tableView.keyboardDismissMode = UIScrollViewKeyboardDismissModeOnDrag;
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(themeDidChange)
                                                 name:TIDThemeDidChangeNotification
                                               object:nil];
    [self applyTheme];
}

- (void)viewWillAppear:(BOOL)animated
{
    [super viewWillAppear:animated];
    [self applyTheme];
    [self.tableView reloadData];
}

- (void)dealloc
{
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

#pragma mark - Table data

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    return 6;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    switch (section) {
        case TIDSettingsSectionAppearance: return [TIDTheme presetIdentifiers].count + 2; // mode + presets + hue
        case TIDSettingsSectionKernel: return 4; // import, status, resolve, clear
        case TIDSettingsSectionEscalation: return 5; // exploit, bypass, sandbox, proc svuid/svgid, audit token
        case TIDSettingsSectionWindow: return 3; // start, bytes, primitive note
        case TIDSettingsSectionOffsets: return self.offsetRows.count;
        case TIDSettingsSectionReset: return 1;
        default: return 0;
    }
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    if (indexPath.section == TIDSettingsSectionAppearance &&
        indexPath.row == [TIDTheme presetIdentifiers].count + 1) return 76;
    if (indexPath.section == TIDSettingsSectionKernel && indexPath.row == 1) return 58;
    if (indexPath.section == TIDSettingsSectionWindow && indexPath.row == 2) return 76;
    return 44;
}

- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section
{
    switch (section) {
        case TIDSettingsSectionAppearance: return TIDLocalized(@"settingsAppearanceSection");
        case TIDSettingsSectionKernel: return TIDLocalized(@"settingsKernelSection");
        case TIDSettingsSectionEscalation: return TIDLocalized(@"settingsEscalationSection");
        case TIDSettingsSectionWindow: return TIDLocalized(@"settingsWindowSection");
        case TIDSettingsSectionOffsets: return TIDLocalized(@"settingsOffsetsSection");
        case TIDSettingsSectionReset: return TIDLocalized(@"settingsResetSection");
        default: return nil;
    }
}

- (NSString *)tableView:(UITableView *)tableView titleForFooterInSection:(NSInteger)section
{
    if (section == TIDSettingsSectionAppearance) return TIDLocalized(@"settingsAppearanceFooter");
    if (section == TIDSettingsSectionKernel) return TIDLocalized(@"settingsKernelFooter");
    if (section == TIDSettingsSectionEscalation) return TIDLocalized(@"settingsEscalationFooter");
    if (section == TIDSettingsSectionWindow) return TIDLocalized(@"settingsWindowFooter");
    if (section == TIDSettingsSectionOffsets) return TIDLocalized(@"settingsOffsetsFooter");
    return nil;
}

- (UITableViewCell *)cellForTableView:(UITableView *)tableView identifier:(NSString *)identifier
{
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:identifier];
    if (!cell) {
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:identifier];
    }
    cell.backgroundColor = [TIDTheme cardColor];
    cell.textLabel.textColor = [TIDTheme textColor];
    cell.tintColor = [TIDTheme accentColor];
    UIView *selected = [[UIView alloc] init];
    selected.backgroundColor = [[TIDTheme accentColor] colorWithAlphaComponent:0.14];
    cell.selectedBackgroundView = selected;
    return cell;
}

- (UITextField *)hexFieldWithTag:(NSInteger)tag value:(uint32_t)value
{
    UITextField *field = [[UITextField alloc] initWithFrame:CGRectMake(0, 0, 128, 30)];
    field.text = [NSString stringWithFormat:@"0x%X", value];
    field.textAlignment = NSTextAlignmentRight;
    field.font = [UIFont systemFontOfSize:14 weight:UIFontWeightMedium];
    field.autocapitalizationType = UITextAutocapitalizationTypeNone;
    field.autocorrectionType = UITextAutocorrectionTypeNo;
    field.spellCheckingType = UITextSpellCheckingTypeNo;
    field.clearButtonMode = UITextFieldViewModeWhileEditing;
    field.returnKeyType = UIReturnKeyDone;
    field.tintColor = [TIDTheme accentColor];
    field.delegate = self;
    field.tag = tag;
    return field;
}

- (UISwitch *)themedSwitchWithTag:(NSInteger)tag on:(BOOL)on
{
    UISwitch *switchView = [[UISwitch alloc] init];
    switchView.on = on;
    switchView.tag = tag;
    switchView.onTintColor = [TIDTheme accentColor];
    switchView.tintColor = [TIDTheme pillColor];
    switchView.thumbTintColor = [TIDTheme textColor];
    switchView.layer.cornerRadius = 16;
    switchView.layer.shadowColor = [TIDTheme accentColor].CGColor;
    switchView.layer.shadowOpacity = 0.18;
    switchView.layer.shadowRadius = 4;
    switchView.layer.shadowOffset = CGSizeMake(0, 1);
    switchView.transform = CGAffineTransformMakeScale(0.92, 0.92);
    [switchView addTarget:self action:@selector(settingSwitchChanged:) forControlEvents:UIControlEventValueChanged];
    return switchView;
}

- (UISegmentedControl *)writeModeControlWithSelectedIndex:(NSInteger)index
{
    UISegmentedControl *control = [[UISegmentedControl alloc] initWithItems:@[
        TIDLocalized(@"writeModeDopamine"),
        TIDLocalized(@"writeModeBlocks"),
        TIDLocalized(@"writeModeCustom")
    ]];
    control.frame = CGRectMake(0, 0, 268, 32);
    control.selectedSegmentIndex = index;
    control.tag = 800;
    control.tintColor = [TIDTheme accentColor];
    control.layer.cornerRadius = 9;
    control.layer.borderWidth = 1;
    control.layer.borderColor = [TIDTheme cardBorderColor].CGColor;
    [control addTarget:self action:@selector(writeModeChanged:) forControlEvents:UIControlEventValueChanged];
    return control;
}

- (NSString *)bypassModeName:(TIDUcredWriteMode)mode
{
    switch (mode) {
        case TIDUcredWriteModeBlock32: return TIDLocalized(@"writeModeBlocks");
        case TIDUcredWriteModeCustom: return TIDLocalized(@"writeModeCustom");
        case TIDUcredWriteModeDopamine:
        default: return TIDLocalized(@"writeModeDopamine");
    }
}

- (NSString *)sandboxModeName:(TIDSandboxBypassMode)mode
{
    switch (mode) {
        case TIDSandboxBypassModeLabelSlot: return TIDLocalized(@"sandboxLabelSlot");
        case TIDSandboxBypassModeLabelSlotBoth: return TIDLocalized(@"sandboxLabelBoth");
        case TIDSandboxBypassModeExtensionChain: return TIDLocalized(@"sandboxExtChain");
        case TIDSandboxBypassModeAuto:
        default: return TIDLocalized(@"sandboxAuto");
    }
}

- (UILabel *)valueLabelWithText:(NSString *)text
{
    UILabel *label = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, 150, 30)];
    label.text = text;
    label.font = [UIFont systemFontOfSize:14 weight:UIFontWeightMedium];
    label.textColor = [TIDTheme secondaryTextColor];
    label.textAlignment = NSTextAlignmentRight;
    label.adjustsFontSizeToFitWidth = YES;
    return label;
}

- (UISegmentedControl *)appearanceControlWithSelectedIndex:(NSInteger)index
{
    UISegmentedControl *control = [[UISegmentedControl alloc] initWithItems:@[
        TIDLocalized(@"appearanceDark"),
        TIDLocalized(@"appearanceLight")
    ]];
    control.frame = CGRectMake(0, 0, 168, 32);
    control.selectedSegmentIndex = index;
    control.tag = 820;
    control.tintColor = [TIDTheme accentColor];
    control.layer.cornerRadius = 9;
    control.layer.borderWidth = 1;
    control.layer.borderColor = [TIDTheme cardBorderColor].CGColor;
    [control addTarget:self action:@selector(appearanceModeChanged:) forControlEvents:UIControlEventValueChanged];
    return control;
}

- (UIImage *)swatchImageWithColor:(UIColor *)color
{
    CGSize size = CGSizeMake(18, 18);
    UIGraphicsBeginImageContextWithOptions(size, NO, 0);
    UIBezierPath *path = [UIBezierPath bezierPathWithRoundedRect:CGRectMake(0, 0, size.width, size.height)
                                                    cornerRadius:6];
    [color setFill];
    [path fill];
    [[TIDTheme cardBorderColor] setStroke];
    [path stroke];
    UIImage *image = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    return image;
}

- (NSString *)kernelCacheStatusText
{
    NSString *path = [TIDSettings kernelCachePath];
    TIDSettings *settings = [TIDSettings shared];
    if (![[NSFileManager defaultManager] fileExistsAtPath:path]) {
        return TIDLocalized(@"kernelCacheMissing");
    }
    NSDictionary *attributes = [[NSFileManager defaultManager] attributesOfItemAtPath:path error:nil];
    unsigned long long size = [attributes fileSize];
    NSString *version = settings.kernelVersion.length ? settings.kernelVersion : TIDLocalized(@"kernelCacheUnknownVersion");
    return [NSString stringWithFormat:TIDLocalized(@"kernelCacheLoaded"),
            (unsigned long long)size, version];
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    TIDSettings *settings = [TIDSettings shared];
    NSString *identifier = [NSString stringWithFormat:@"tid-settings-%ld-%ld",
                            (long)indexPath.section, (long)indexPath.row];
    NSArray<NSString *> *presets = [TIDTheme presetIdentifiers];

    if (indexPath.section == TIDSettingsSectionAppearance) {
        UITableViewCell *cell = [self cellForTableView:tableView identifier:identifier];
        if (indexPath.row == 0) {
            cell.textLabel.text = TIDLocalized(@"appearanceMode");
            cell.textLabel.textColor = [TIDTheme textColor];
            cell.accessoryView = [self appearanceControlWithSelectedIndex:[TIDTheme appearanceMode]];
            cell.selectionStyle = UITableViewCellSelectionStyleNone;
            return cell;
        }

        NSUInteger presetRow = indexPath.row - 1;
        if (presetRow < presets.count) {
            NSString *preset = presets[presetRow];
            NSArray<NSString *> *keys = [TIDTheme presetLocalizationKeys];
            BOOL selected = [[TIDTheme currentPresetIdentifier] isEqualToString:preset];
            cell.textLabel.text = TIDLocalized(keys[presetRow]);
            cell.textLabel.textColor = selected ? [TIDTheme accentColor] : [TIDTheme textColor];
            cell.imageView.image = [self swatchImageWithColor:[TIDTheme accentColorForPresetIdentifier:preset]];
            cell.tintColor = [TIDTheme accentColor];
            cell.accessoryType = selected ? UITableViewCellAccessoryCheckmark : UITableViewCellAccessoryNone;
            cell.selectionStyle = UITableViewCellSelectionStyleDefault;
            return cell;
        }

        cell.textLabel.text = TIDLocalized(@"themeAccentHue");
        cell.textLabel.textColor = [TIDTheme textColor];
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        UISlider *slider = [[UISlider alloc] initWithFrame:CGRectMake(0, 0, 220, 30)];
        slider.minimumValue = 0.0f;
        slider.maximumValue = 1.0f;
        slider.value = [TIDTheme accentHue];
        slider.continuous = YES;
        slider.minimumTrackTintColor = [TIDTheme accentColor];
        slider.maximumTrackTintColor = [TIDTheme pillColor];
        slider.thumbTintColor = [TIDTheme accentColor];
        [slider addTarget:self action:@selector(hueChanged:) forControlEvents:UIControlEventValueChanged];
        [slider addTarget:self action:@selector(hueDidBegin:) forControlEvents:UIControlEventTouchDown];
        [slider addTarget:self action:@selector(hueDidEnd:) forControlEvents:UIControlEventTouchUpInside | UIControlEventTouchUpOutside];
        self.hueSlider = slider;
        cell.accessoryView = slider;
        return cell;
    }

    if (indexPath.section == TIDSettingsSectionKernel) {
        if (indexPath.row == 1) {
            UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:identifier];
            if (!cell) {
                cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:identifier];
            }
            cell.backgroundColor = [TIDTheme cardColor];
            cell.textLabel.textColor = [TIDTheme textColor];
            cell.textLabel.text = TIDLocalized(@"kernelCacheStatus");
            cell.detailTextLabel.text = [self kernelCacheStatusText];
            cell.detailTextLabel.numberOfLines = 2;
            cell.detailTextLabel.textColor = [TIDTheme secondaryTextColor];
            cell.selectionStyle = UITableViewCellSelectionStyleNone;
            return cell;
        }
        UITableViewCell *cell = [self cellForTableView:tableView identifier:identifier];
        if (indexPath.row == 0) cell.textLabel.text = TIDLocalized(@"importKernelCache");
        if (indexPath.row == 2) cell.textLabel.text = TIDLocalized(@"resolveKernelOffsets");
        if (indexPath.row == 3) {
            cell.textLabel.text = TIDLocalized(@"clearKernelCache");
            cell.textLabel.textColor = [TIDTheme failureColor];
        }
        return cell;
    }

    if (indexPath.section == TIDSettingsSectionEscalation) {
        UITableViewCell *cell = [self cellForTableView:tableView identifier:identifier];
        if (indexPath.row == 0) {
            cell.textLabel.text = TIDLocalized(@"exploitRow");
            cell.accessoryView = [self valueLabelWithText:@"DarkSword"];
            cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
            cell.selectionStyle = UITableViewCellSelectionStyleDefault;
            return cell;
        }
        if (indexPath.row == 1) {
            cell.textLabel.text = TIDLocalized(@"bypassRow");
            cell.accessoryView = [self valueLabelWithText:[self bypassModeName:settings.writeMode]];
            cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
            cell.selectionStyle = UITableViewCellSelectionStyleDefault;
            return cell;
        }
        if (indexPath.row == 2) {
            cell.textLabel.text = TIDLocalized(@"sandboxRow");
            cell.accessoryView = [self valueLabelWithText:[self sandboxModeName:settings.sandboxBypassMode]];
            cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
            cell.selectionStyle = UITableViewCellSelectionStyleDefault;
            return cell;
        }
        BOOL isProcSwitch = (indexPath.row == 3);
        cell.textLabel.text = isProcSwitch ? TIDLocalized(@"dopamineCompat") : TIDLocalized(@"patchAuditToken");
        cell.accessoryView = [self themedSwitchWithTag:isProcSwitch ? 811 : 812
                                                   on:isProcSwitch ? settings.dopamineCompat : settings.patchAuditToken];
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        return cell;
    }

    if (indexPath.section == TIDSettingsSectionWindow) {
        if (indexPath.row == 2) {
            UITableViewCell *cell = [self cellForTableView:tableView identifier:identifier];
            cell.textLabel.text = TIDLocalized(@"writeWindowNote");
            cell.textLabel.font = [UIFont systemFontOfSize:12];
            cell.textLabel.numberOfLines = 3;
            cell.textLabel.textColor = [TIDTheme secondaryTextColor];
            cell.selectionStyle = UITableViewCellSelectionStyleNone;
            return cell;
        }
        UITableViewCell *cell = [self cellForTableView:tableView identifier:identifier];
        if (indexPath.row == 0) {
            cell.textLabel.text = TIDLocalized(@"customStart");
            cell.accessoryView = [self hexFieldWithTag:900 value:settings.customStart];
        } else {
            cell.textLabel.text = TIDLocalized(@"writeBytes");
            UITextField *field = [self hexFieldWithTag:901 value:settings.customBytes];
            field.text = [NSString stringWithFormat:@"%u", settings.customBytes];
            cell.accessoryView = field;
        }
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        return cell;
    }

    if (indexPath.section == TIDSettingsSectionOffsets) {
        NSDictionary *row = self.offsetRows[indexPath.row];
        NSString *key = row[@"key"];
        uint32_t defaultValue = [row[@"default"] unsignedIntValue];
        uint32_t value = [settings offsetForKey:key default:defaultValue];
        UITableViewCell *cell = [self cellForTableView:tableView identifier:identifier];
        cell.textLabel.text = row[@"title"];
        cell.textLabel.font = [UIFont systemFontOfSize:13 weight:UIFontWeightMedium];
        cell.accessoryView = [self hexFieldWithTag:1000 + indexPath.row value:value];
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        return cell;
    }

    UITableViewCell *cell = [self cellForTableView:tableView identifier:identifier];
    cell.textLabel.text = TIDLocalized(@"resetSettings");
    cell.textLabel.textColor = [TIDTheme failureColor];
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    if (indexPath.section == TIDSettingsSectionAppearance) {
        NSArray<NSString *> *presets = [TIDTheme presetIdentifiers];
        NSUInteger presetRow = indexPath.row - 1;
        if (presetRow < presets.count) {
            [TIDTheme setPresetIdentifier:presets[presetRow]];
        }
        return;
    }
    if (indexPath.section == TIDSettingsSectionEscalation) {
        UITableViewCell *cell = [tableView cellForRowAtIndexPath:indexPath];
        if (indexPath.row == 0) [self showExploitChooserFromView:cell ?: self.view];
        if (indexPath.row == 1) [self showBypassChooserFromView:cell ?: self.view];
        if (indexPath.row == 2) [self showSandboxChooserFromView:cell ?: self.view];
        return;
    }
    if (indexPath.section == TIDSettingsSectionKernel) {
        if (indexPath.row == 0) [self importKernelCache];
        if (indexPath.row == 2) [self resolveKernelCacheOffsets];
        if (indexPath.row == 3) [self clearKernelCache];
    }
    if (indexPath.section == TIDSettingsSectionReset) [self resetSettings];
}

#pragma mark - Controls

- (void)doneTapped
{
    [[TIDSettings shared] save];
    [self dismissViewControllerAnimated:YES completion:nil];
}

- (void)presentChooser:(UIAlertController *)alert fromView:(UIView *)view
{
    alert.view.tintColor = [TIDTheme accentColor];
    if (alert.popoverPresentationController) {
        alert.popoverPresentationController.sourceView = view;
        alert.popoverPresentationController.sourceRect = view.bounds;
    }
    [self presentViewController:alert animated:YES completion:nil];
}

- (void)showExploitChooserFromView:(UIView *)view
{
    NSString *message = [NSString stringWithFormat:@"%@\n%@",
        TIDLocalized(@"exploitOnly"), TIDLocalized(@"exploitUnavailable")];
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:TIDLocalized(@"exploitTitle")
        message:message preferredStyle:UIAlertControllerStyleActionSheet];

    [alert addAction:[UIAlertAction actionWithTitle:@"Lara DarkSword (active, 17.0-17.3.1)"
        style:UIAlertActionStyleDefault handler:nil]];

    NSArray<NSString *> *disabled = @[
        @"kfd (not included)",
        @"badRecovery (iOS 15.0-15.4.1 only)",
        @"multicast_bytecopy (not included)",
        @"weightBufs (not included)",
        @"Relaxin SPTM/PPL (not included)"
    ];
    for (NSString *title in disabled) {
        UIAlertAction *action = [UIAlertAction actionWithTitle:title style:UIAlertActionStyleDefault handler:nil];
        action.enabled = NO;
        [alert addAction:action];
    }
    [alert addAction:[UIAlertAction actionWithTitle:TIDLocalized(@"cancel")
        style:UIAlertActionStyleCancel handler:nil]];
    [self presentChooser:alert fromView:view];
}

- (void)showBypassChooserFromView:(UIView *)view
{
    TIDSettings *settings = [TIDSettings shared];
    TIDUcredWriteMode current = settings.writeMode;
    NSString *message = [NSString stringWithFormat:TIDLocalized(@"bypassCurrent"),
                         [self bypassModeName:current]];
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:TIDLocalized(@"bypassTitle")
        message:message preferredStyle:UIAlertControllerStyleActionSheet];
    NSArray<NSString *> *titles = @[
        TIDLocalized(@"writeModeDopamine"),
        TIDLocalized(@"writeModeBlocks"),
        TIDLocalized(@"writeModeCustom")
    ];
    for (NSInteger i = 0; i < titles.count; i++) {
        TIDUcredWriteMode mode = (TIDUcredWriteMode)i;
        NSString *prefix = (mode == current) ? @"[x] " : @"[ ] ";
        NSString *title = [prefix stringByAppendingString:titles[i]];
        [alert addAction:[UIAlertAction actionWithTitle:title style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
            settings.writeMode = mode;
            [settings save];
            [self.tableView reloadData];
        }]];
    }
    [alert addAction:[UIAlertAction actionWithTitle:TIDLocalized(@"cancel")
        style:UIAlertActionStyleCancel handler:nil]];
    [self presentChooser:alert fromView:view];
}

- (void)showSandboxChooserFromView:(UIView *)view
{
    TIDSettings *settings = [TIDSettings shared];
    TIDSandboxBypassMode current = settings.sandboxBypassMode;
    NSString *message = [NSString stringWithFormat:TIDLocalized(@"sandboxCurrent"),
                         [self sandboxModeName:current]];
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:TIDLocalized(@"sandboxTitle")
        message:message preferredStyle:UIAlertControllerStyleActionSheet];

    NSArray<NSNumber *> *modes = @[
        @(TIDSandboxBypassModeAuto),
        @(TIDSandboxBypassModeLabelSlot),
        @(TIDSandboxBypassModeLabelSlotBoth),
        @(TIDSandboxBypassModeExtensionChain)
    ];
    for (NSNumber *modeNum in modes) {
        TIDSandboxBypassMode mode = (TIDSandboxBypassMode)modeNum.integerValue;
        NSString *prefix = (mode == current) ? @"[x] " : @"[ ] ";
        NSString *title = [prefix stringByAppendingString:[self sandboxModeName:mode]];
        [alert addAction:[UIAlertAction actionWithTitle:title style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
            settings.sandboxBypassMode = mode;
            [settings save];
            [self.tableView reloadData];
        }]];
    }
    [alert addAction:[UIAlertAction actionWithTitle:TIDLocalized(@"cancel")
        style:UIAlertActionStyleCancel handler:nil]];
    [self presentChooser:alert fromView:view];
}

- (void)appearanceModeChanged:(UISegmentedControl *)control
{
    [TIDTheme setAppearanceMode:(TIDAppearanceMode)control.selectedSegmentIndex];
}

- (void)writeModeChanged:(UISegmentedControl *)control
{
    [TIDSettings shared].writeMode = (TIDUcredWriteMode)control.selectedSegmentIndex;
}

- (void)settingSwitchChanged:(UISwitch *)switchView
{
    if (switchView.tag == 811) {
        [TIDSettings shared].dopamineCompat = switchView.on;
    } else if (switchView.tag == 812) {
        [TIDSettings shared].patchAuditToken = switchView.on;
    }
}

- (void)hueChanged:(UISlider *)slider
{
    [TIDTheme setAccentHue:slider.value];
}

- (void)hueDidBegin:(UISlider *)slider
{
    self.hueSliderTracking = YES;
}

- (void)hueDidEnd:(UISlider *)slider
{
    self.hueSliderTracking = NO;
    [[TIDSettings shared] save];
    [self.tableView reloadData];
}

- (void)themeDidChange
{
    [self applyTheme];
    if (!self.hueSliderTracking) {
        [self.tableView reloadData];
    }
}

- (void)applyTheme
{
    UIColor *accent = [TIDTheme accentColor];
    self.view.backgroundColor = [TIDTheme backgroundColor];
    self.tableView.backgroundColor = [TIDTheme backgroundColor];
    self.tableView.separatorColor = [TIDTheme cardBorderColor];
    self.tableView.tintColor = accent;

    UINavigationBar *bar = self.navigationController.navigationBar;
    bar.barTintColor = [TIDTheme backgroundColor];
    bar.tintColor = accent;
    bar.translucent = NO;
    bar.titleTextAttributes = @{NSForegroundColorAttributeName: [TIDTheme textColor]};

    if (self.hueSlider) {
        self.hueSlider.minimumTrackTintColor = accent;
        self.hueSlider.maximumTrackTintColor = [TIDTheme pillColor];
        self.hueSlider.thumbTintColor = accent;
    }
    for (UITableViewCell *cell in self.tableView.visibleCells) {
        cell.backgroundColor = [TIDTheme cardColor];
        cell.tintColor = accent;
        UIView *selected = [[UIView alloc] init];
        selected.backgroundColor = [accent colorWithAlphaComponent:0.14];
        cell.selectedBackgroundView = selected;
        if ([cell.accessoryView isKindOfClass:[UISwitch class]]) {
            UISwitch *switchView = (UISwitch *)cell.accessoryView;
            switchView.onTintColor = accent;
            switchView.tintColor = [TIDTheme pillColor];
            switchView.thumbTintColor = [TIDTheme textColor];
        } else if ([cell.accessoryView isKindOfClass:[UISegmentedControl class]]) {
            ((UISegmentedControl *)cell.accessoryView).tintColor = accent;
        } else if ([cell.accessoryView isKindOfClass:[UISlider class]]) {
            UISlider *slider = (UISlider *)cell.accessoryView;
            slider.minimumTrackTintColor = accent;
            slider.maximumTrackTintColor = [TIDTheme pillColor];
            slider.thumbTintColor = accent;
        }
    }
}

- (uint32_t)hexValueFromText:(NSString *)text valid:(BOOL *)valid
{
    NSString *clean = [text stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    if ([clean hasPrefix:@"0x"] || [clean hasPrefix:@"0X"]) clean = [clean substringFromIndex:2];
    if (!clean.length) {
        if (valid) *valid = NO;
        return 0;
    }
    NSScanner *scanner = [NSScanner scannerWithString:clean];
    unsigned value = 0;
    BOOL ok = [scanner scanHexInt:&value] && scanner.isAtEnd && value <= 0xFFF;
    if (valid) *valid = ok;
    return (uint32_t)value;
}

- (uint32_t)decimalValueFromText:(NSString *)text valid:(BOOL *)valid
{
    NSString *clean = [text stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    NSScanner *scanner = [NSScanner scannerWithString:clean];
    unsigned long long scanned = 0;
    BOOL ok = [scanner scanUnsignedLongLong:&scanned] && scanner.isAtEnd && scanned <= 1024;
    if (valid) *valid = ok;
    return (uint32_t)scanned;
}

- (void)showInvalidValueAlert
{
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:TIDLocalized(@"invalidValue")
        message:TIDLocalized(@"invalidValueMessage")
        preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:TIDLocalized(@"ok")
        style:UIAlertActionStyleDefault handler:nil]];
    [self presentViewController:alert animated:YES completion:nil];
}

- (void)textFieldDidEndEditing:(UITextField *)textField
{
    TIDSettings *settings = [TIDSettings shared];
    BOOL valid = NO;
    if (textField.tag == 900) {
        uint32_t value = [self hexValueFromText:textField.text valid:&valid];
        if (!valid || value < 0x18 || value > 0x58) {
            [self showInvalidValueAlert];
            textField.text = [NSString stringWithFormat:@"0x%X", settings.customStart];
            return;
        }
        settings.customStart = value;
    } else if (textField.tag == 901) {
        uint32_t value = [self decimalValueFromText:textField.text valid:&valid];
        if (!valid || value < 4 || value > 32 || settings.customStart + value > 0x78) {
            [self showInvalidValueAlert];
            textField.text = [NSString stringWithFormat:@"%u", settings.customBytes];
            return;
        }
        settings.customBytes = value;
    } else if (textField.tag >= 1000) {
        NSUInteger index = textField.tag - 1000;
        if (index >= self.offsetRows.count) return;
        NSDictionary *row = self.offsetRows[index];
        uint32_t value = [self hexValueFromText:textField.text valid:&valid];
        if (!valid) {
            [self showInvalidValueAlert];
            uint32_t defaultValue = [row[@"default"] unsignedIntValue];
            uint32_t current = [settings offsetForKey:row[@"key"] default:defaultValue];
            textField.text = [NSString stringWithFormat:@"0x%X", current];
            return;
        }
        [settings setOffset:value forKey:row[@"key"]];
    }
    [settings save];
}

- (BOOL)textFieldShouldReturn:(UITextField *)textField
{
    [textField resignFirstResponder];
    return YES;
}

#pragma mark - Kernel cache

- (void)importKernelCache
{
    UIDocumentPickerViewController *picker = [[UIDocumentPickerViewController alloc]
        initWithDocumentTypes:@[@"public.data", @"public.item"]
        inMode:UIDocumentPickerModeImport];
    picker.delegate = self;
    picker.allowsMultipleSelection = NO;
    picker.modalPresentationStyle = UIModalPresentationFullScreen;
    [self presentViewController:picker animated:YES completion:nil];
}

- (void)documentPicker:(UIDocumentPickerViewController *)controller didPickDocumentsAtURLs:(NSArray<NSURL *> *)urls
{
    NSURL *url = urls.firstObject;
    if (!url) return;
    BOOL scoped = [url startAccessingSecurityScopedResource];
    NSError *error = nil;
    NSData *data = [NSData dataWithContentsOfURL:url options:NSDataReadingMappedIfSafe error:&error];
    if (!data) {
        [url stopAccessingSecurityScopedResource];
        [self showMessage:error.localizedDescription ?: TIDLocalized(@"kernelCacheImportFailed")
                   title:TIDLocalized(@"kernelCacheImportFailed")];
        return;
    }
    const uint8_t *bytes = data.bytes;
    if (data.length < 2 || bytes[0] != 0x30 || bytes[1] != 0x84) {
        [url stopAccessingSecurityScopedResource];
        [self showMessage:TIDLocalized(@"kernelCacheInvalid") title:TIDLocalized(@"kernelCacheImportFailed")];
        return;
    }

    NSString *destination = [TIDSettings kernelCachePath];
    [[NSFileManager defaultManager] removeItemAtPath:destination error:nil];
    BOOL written = [data writeToFile:destination atomically:YES];
    if (scoped) [url stopAccessingSecurityScopedResource];
    if (!written) {
        [self showMessage:TIDLocalized(@"kernelCacheImportFailed") title:TIDLocalized(@"kernelCacheImportFailed")];
        return;
    }

    TIDSettings *settings = [TIDSettings shared];
    NSString *version = nil;
    BOOL applied = tidApplyKernelCacheOffsets(destination, &version);
    settings.kernelVersion = version;
    settings.kernelCacheOffsets = applied;
    [settings save];
    [self.tableView reloadData];

    if (applied) {
        [self showMessage:[NSString stringWithFormat:TIDLocalized(@"kernelCacheResolved"), version ?: @""]
                   title:TIDLocalized(@"settingsTitle")];
    } else if (version.length) {
        [self showMessage:[NSString stringWithFormat:TIDLocalized(@"kernelCacheUnsupported"), version]
                   title:TIDLocalized(@"settingsTitle")];
    } else {
        [self showMessage:TIDLocalized(@"kernelCacheResolveFailed") title:TIDLocalized(@"settingsTitle")];
    }
}

- (void)resolveKernelCacheOffsets
{
    NSString *path = [TIDSettings kernelCachePath];
    if (![[NSFileManager defaultManager] fileExistsAtPath:path]) {
        [self showMessage:TIDLocalized(@"kernelCacheMissing") title:TIDLocalized(@"settingsTitle")];
        return;
    }
    TIDSettings *settings = [TIDSettings shared];
    NSString *version = nil;
    BOOL applied = tidApplyKernelCacheOffsets(path, &version);
    settings.kernelVersion = version;
    settings.kernelCacheOffsets = applied;
    [settings save];
    [self.tableView reloadData];
    if (applied) {
        [self showMessage:[NSString stringWithFormat:TIDLocalized(@"kernelCacheResolved"), version ?: @""]
                   title:TIDLocalized(@"settingsTitle")];
    } else {
        [self showMessage:TIDLocalized(@"kernelCacheResolveFailed") title:TIDLocalized(@"settingsTitle")];
    }
}

- (void)clearKernelCache
{
    [[NSFileManager defaultManager] removeItemAtPath:[TIDSettings kernelCachePath] error:nil];
    TIDSettings *settings = [TIDSettings shared];
    settings.kernelVersion = nil;
    settings.kernelCacheOffsets = NO;
    [settings save];
    [self.tableView reloadData];
}

- (void)resetSettings
{
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:TIDLocalized(@"resetSettings")
        message:TIDLocalized(@"resetSettingsConfirm")
        preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:TIDLocalized(@"cancel")
        style:UIAlertActionStyleCancel handler:nil]];
    [alert addAction:[UIAlertAction actionWithTitle:TIDLocalized(@"resetSettings")
        style:UIAlertActionStyleDestructive handler:^(UIAlertAction *action) {
            [[TIDSettings shared] reset];
            [TIDTheme resetTheme];
            [self.tableView reloadData];
        }]];
    [self presentViewController:alert animated:YES completion:nil];
}

- (void)showMessage:(NSString *)message title:(NSString *)title
{
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:title
        message:message preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:TIDLocalized(@"ok")
        style:UIAlertActionStyleDefault handler:nil]];
    [self presentViewController:alert animated:YES completion:nil];
}

@end
