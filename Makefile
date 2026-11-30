# TheosWin build for the Objective-C port of TrollInstallerBlack
# TheosWin: https://github.com/CacheW/TheosWin

ARCHS = arm64
TARGET = iphone:clang:16.5:17.0

include $(THEOS)/makefiles/common.mk

APPLICATION_NAME = TrollInstallerBlack

TrollInstallerBlack_FILES = \
	Sources/main.m \
	Sources/TIDAppDelegate.m \
	Sources/TIDLogger.m \
	Sources/TIDAnimatedLogView.m \
	Sources/TIDRecovery.m \
	Sources/TIDLanguage.m \
	Sources/TIDTheme.m \
	Sources/TIDSettings.m \
	Sources/TIDSettingsViewController.m \
	Sources/TIDDevice.m \
	Sources/TIDUnarchive.m \
	Sources/LaraBridge.m \
	Sources/PEBypass.m \
	Sources/TIDInstaller.m \
	Sources/TIDRootViewController.m \
	Vendor/run.m \
	Sources/Lara/darksword.m \
	Sources/Lara/offsets.m \
	Sources/Lara/persistence.m \
	Sources/Lara/utils.m \
	Sources/Lara/pe/sbx.m \
	Sources/Lara/pe/vfs.m \
	Sources/Lara/pe/vnode.m \
	Sources/Lara/pe/apfs.m \
	Sources/Lara/TaskRop/exc.m \
	Sources/Lara/TaskRop/pac.m \
	Sources/Lara/TaskRop/RemoteCall.m \
	Sources/Lara/TaskRop/thread.m \
	Sources/Lara/TaskRop/vm.m \
	Sources/Lara/TaskRop/findcachedataoff.m

TrollInstallerBlack_FRAMEWORKS = UIKit Foundation CoreFoundation Security QuartzCore
TrollInstallerBlack_LIBRARIES = archive xpf grabkernel2
TrollInstallerBlack_CFLAGS = -fobjc-arc -Wno-everything \
	-include $(CURDIR)/Sources/Lara/compat_cpu.h \
	-I$(CURDIR)/Sources \
	-I$(CURDIR)/Sources/Lara \
	-I$(CURDIR)/Sources/Lara/choma \
	-I$(CURDIR)/Sources/Lara/pe \
	-I$(CURDIR)/Sources/Lara/TaskRop \
	-I$(CURDIR)/Vendor \
	-I$(CURDIR)/../TrollInstallerX/External/include \
	-I$(CURDIR)/../TrollInstallerX/External/include/libarchive \
	-I$(CURDIR)/../TrollInstallerX/External/include/choma
TrollInstallerBlack_LDFLAGS = -rpath @executable_path/Frameworks

# Signing is done in build.sh with ldid and the bundled entitlements
TARGET_CODESIGN = true

include $(THEOS_MAKE_PATH)/application.mk
