// __NAME__ by __AUTHOR__.

#import <UIKit/UIKit.h>

static NSString *const kDomain = @"__ID__";

// Settings live in CFPreferences (/var/jb/var/mobile/Library/Preferences when rootless).
static BOOL PrefEnabled(NSString *key, BOOL fallback) {
    CFPreferencesAppSynchronize((__bridge CFStringRef)kDomain);
    id value = CFBridgingRelease(CFPreferencesCopyAppValue((__bridge CFStringRef)key, (__bridge CFStringRef)kDomain));
    return value ? [value boolValue] : fallback;
}

static BOOL gEnabled = YES;

static void PrefsChanged(CFNotificationCenterRef center, void *observer, CFStringRef name, const void *object, CFDictionaryRef userInfo) {
    gEnabled = PrefEnabled(@"Enabled", YES);
}

// %hook SomeClass
// - (void)someMethod {
//     %orig;
//     if (!gEnabled) return;
// }
// %end

%ctor {
    PrefsChanged(NULL, NULL, NULL, NULL, NULL);
    CFNotificationCenterAddObserver(CFNotificationCenterGetDarwinNotifyCenter(), NULL, PrefsChanged,
        CFSTR("__ID__/prefs"), NULL, CFNotificationSuspensionBehaviorDeliverImmediately);
}
