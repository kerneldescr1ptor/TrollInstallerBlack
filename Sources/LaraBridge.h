#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

// DarkSword exploit from rooootdev/lara (kexploit/darksword.m).
BOOL TIDRunLaraDarkSword(void);
// PAC helper routines from lara (TaskRop/pac.m).
BOOL TIDRunPacSetup(void);
// Sandbox escape from lara (pe/sbx.m) and Dopamine-derived privilege escalation.
BOOL TIDRunSandboxBypass(void);

NS_ASSUME_NONNULL_END
