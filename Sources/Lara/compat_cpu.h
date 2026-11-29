// CPU family constants added after the iOS 16.5 SDK.
// Values from Apple XNU / iOS 26 SDK (mach/machine.h).
#ifndef TID_COMPAT_CPU_H
#define TID_COMPAT_CPU_H

#if defined(__has_include)
# if __has_include(<mach/machine.h>)
#  include <mach/machine.h>
# endif
#endif

#ifndef CPUFAMILY_ARM_IBIZA
#define CPUFAMILY_ARM_IBIZA             0xfa33415e
#endif
#ifndef CPUFAMILY_ARM_PALMA
#define CPUFAMILY_ARM_PALMA             0x72015832
#endif
#ifndef CPUFAMILY_ARM_COLL
#define CPUFAMILY_ARM_COLL              0x2876f5b5
#endif
#ifndef CPUFAMILY_ARM_LOBOS
#define CPUFAMILY_ARM_LOBOS             0x5f4dea93
#endif
#ifndef CPUFAMILY_ARM_DONAN
#define CPUFAMILY_ARM_DONAN             0x6f5129ac
#endif
#ifndef CPUFAMILY_ARM_BRAVA
#define CPUFAMILY_ARM_BRAVA             0x17d5b93a
#endif
#ifndef CPUFAMILY_ARM_TAHITI
#define CPUFAMILY_ARM_TAHITI            0x75d4acb9
#endif
#ifndef CPUFAMILY_ARM_TUPAI
#define CPUFAMILY_ARM_TUPAI             0x204526d0
#endif
#ifndef CPUFAMILY_ARM_HIDRA
#define CPUFAMILY_ARM_HIDRA             0x1d5a87e8
#endif

#endif
