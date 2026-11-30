#import "TIDSettingsViewController.h"
#import "TIDLanguage.h"
#import "TIDSettings.h"
#import "Lara/offsets.h"

@interface TIDSettingsViewController () <UIDocumentPickerDelegate, UITextFieldDelegate, UIAlertViewDelegate>
@property (nonatomic, strong) NSArray<NSDictionary *> *offsetRows;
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
}

- (void)viewWillAppear:(BOOL)animated
{
    [super viewWillAppear:animated];
    [self.tableView reloadData];
}

#pragma mark - Table data

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    return 5;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    switch (section) {
        case 0: return 4; // import, status, resolve, clear
        case 1: return 3; // mode, proc svuid/svgid, audit token
        case 2: return 3; // start, bytes, primitive note
        case 3: return self.offsetRows.count;
        case 4: return 1; // reset
        default: return 0;
    }
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    if (indexPath.section == 2 && indexPath.row == 2) return 76;
    if (indexPath.section == 0 && indexPath.row == 1) return 58;
    return 44;
}

- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section
{
    switch (section) {
        case 0: return TIDLocalized(@"settingsKernelSection");
        case 1: return TIDLocalized(@"settingsEscalationSection");
        case 2: return TIDLocalized(@"settingsWindowSection");
        case 3: return TIDLocalized(@"settingsOffsetsSection");
        case 4: return TIDLocalized(@"settingsResetSection");
        default: return nil;
    }
}

- (NSString *)tableView:(UITableView *)tableView titleForFooterInSection:(NSInteger)section
{
    if (section == 0) return TIDLocalized(@"settingsKernelFooter");
    if (section == 1) return TIDLocalized(@"settingsEscalationFooter");
    if (section == 2) return TIDLocalized(@"settingsWindowFooter");
    if (section == 3) return TIDLocalized(@"settingsOffsetsFooter");
    return nil;
}

- (UITableViewCell *)cellForTableView:(UITableView *)tableView identifier:(NSString *)identifier
{
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:identifier];
    if (!cell) {
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:identifier];
    }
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
    field.delegate = self;
    field.tag = tag;
    return field;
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

    if (indexPath.section == 0) {
        if (indexPath.row == 1) {
            UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:identifier];
            if (!cell) {
                cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:identifier];
            }
            cell.textLabel.text = TIDLocalized(@"kernelCacheStatus");
            cell.detailTextLabel.text = [self kernelCacheStatusText];
            cell.detailTextLabel.numberOfLines = 2;
            cell.detailTextLabel.textColor = [UIColor secondaryLabelColor];
            cell.selectionStyle = UITableViewCellSelectionStyleNone;
            return cell;
        }
        UITableViewCell *cell = [self cellForTableView:tableView identifier:identifier];
        if (indexPath.row == 0) cell.textLabel.text = TIDLocalized(@"importKernelCache");
        if (indexPath.row == 2) cell.textLabel.text = TIDLocalized(@"resolveKernelOffsets");
        if (indexPath.row == 3) {
            cell.textLabel.text = TIDLocalized(@"clearKernelCache");
            cell.textLabel.textColor = [UIColor systemRedColor];
        }
        return cell;
    }

    if (indexPath.section == 1) {
        UITableViewCell *cell = [self cellForTableView:tableView identifier:identifier];
        if (indexPath.row == 0) {
            cell.textLabel.text = TIDLocalized(@"writeMode");
            UISegmentedControl *control = [[UISegmentedControl alloc] initWithItems:@[
                TIDLocalized(@"writeModeDopamine"),
                TIDLocalized(@"writeModeBlocks"),
                TIDLocalized(@"writeModeCustom")
            ]];
            control.frame = CGRectMake(0, 0, 268, 32);
            control.selectedSegmentIndex = settings.writeMode;
            control.tag = 800;
            [control addTarget:self action:@selector(writeModeChanged:) forControlEvents:UIControlEventValueChanged];
            cell.accessoryView = control;
            cell.selectionStyle = UITableViewCellSelectionStyleNone;
            return cell;
        }
        UISwitch *switchView = [[UISwitch alloc] init];
        switchView.on = indexPath.row == 1 ? settings.dopamineCompat : settings.patchAuditToken;
        switchView.tag = 810 + indexPath.row;
        [switchView addTarget:self action:@selector(settingSwitchChanged:) forControlEvents:UIControlEventValueChanged];
        cell.accessoryView = switchView;
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        cell.textLabel.text = indexPath.row == 1 ? TIDLocalized(@"dopamineCompat") : TIDLocalized(@"patchAuditToken");
        return cell;
    }

    if (indexPath.section == 2) {
        if (indexPath.row == 2) {
            UITableViewCell *cell = [self cellForTableView:tableView identifier:identifier];
            cell.textLabel.text = TIDLocalized(@"writeWindowNote");
            cell.textLabel.font = [UIFont systemFontOfSize:12];
            cell.textLabel.numberOfLines = 3;
            cell.textLabel.textColor = [UIColor secondaryLabelColor];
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

    if (indexPath.section == 3) {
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
    cell.textLabel.textColor = [UIColor systemRedColor];
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    if (indexPath.section == 0) {
        if (indexPath.row == 0) [self importKernelCache];
        if (indexPath.row == 2) [self resolveKernelCacheOffsets];
        if (indexPath.row == 3) [self clearKernelCache];
    }
    if (indexPath.section == 4) [self resetSettings];
}

#pragma mark - Controls

- (void)doneTapped
{
    [[TIDSettings shared] save];
    [self dismissViewControllerAnimated:YES completion:nil];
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
