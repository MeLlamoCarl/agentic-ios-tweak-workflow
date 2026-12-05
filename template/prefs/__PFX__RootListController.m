// __NAME__ panel in Settings.

#import <UIKit/UIKit.h>
#import <Preferences/PSListController.h>
#import <Preferences/PSSpecifier.h>

static NSString *const kDomain = @"__ID__";
static NSString *const kPrefsChanged = @"__ID__/prefs";

// Respring the way Settings-friendly tweaks do it: FrontBoard relaunches SpringBoard
// without locking the device and then opens targetURL (this page).
@interface SBSRelaunchAction : NSObject
+ (instancetype)actionWithReason:(NSString *)reason options:(NSUInteger)options targetURL:(NSURL *)url;
@end
@interface FBSSystemService : NSObject
+ (instancetype)sharedService;
- (void)sendActions:(NSSet *)actions withResult:(id)result;
@end

@interface __PFX__RootListController : PSListController
@end

@implementation __PFX__RootListController

// Header: only the tweak's icon (prefs/Resources/header.png 72/144/216 px). The name is
// already in the navigation bar and the credit in the Contact footer.
- (void)viewDidLoad {
    [super viewDidLoad];
    UIImage *icon = [UIImage imageNamed:@"header" inBundle:[NSBundle bundleForClass:self.class] compatibleWithTraitCollection:nil];
    if (!icon) return;
    UIImageView *iconView = [[UIImageView alloc] initWithImage:icon];
    iconView.translatesAutoresizingMaskIntoConstraints = NO;
    iconView.layer.cornerRadius = 16;
    iconView.layer.cornerCurve = kCACornerCurveContinuous;
    iconView.clipsToBounds = YES;
    UIView *header = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 0, 120)];
    [header addSubview:iconView];
    [NSLayoutConstraint activateConstraints:@[
        [iconView.widthAnchor constraintEqualToConstant:72],
        [iconView.heightAnchor constraintEqualToConstant:72],
        [iconView.centerXAnchor constraintEqualToAnchor:header.centerXAnchor],
        [iconView.centerYAnchor constraintEqualToAnchor:header.centerYAnchor],
    ]];
    self.table.tableHeaderView = header;
}

- (void)respring {
    NSString *label = [@"__NAME__" stringByAddingPercentEncodingWithAllowedCharacters:NSCharacterSet.alphanumericCharacterSet];
    NSURL *returnURL = [NSURL URLWithString:[@"prefs:root=" stringByAppendingString:label]];
    id action = [NSClassFromString(@"SBSRelaunchAction") actionWithReason:@"RestartRenderServer" options:4 targetURL:returnURL];
    [[NSClassFromString(@"FBSSystemService") sharedService] sendActions:[NSSet setWithObject:action] withResult:nil];
}

- (PSSpecifier *)respringButton {
    PSSpecifier *r = [PSSpecifier preferenceSpecifierNamed:@"Respring" target:self set:nil get:nil detail:nil cell:PSButtonCell edit:nil];
    r.buttonAction = @selector(respring);
    return r;
}

- (PSSpecifier *)switchNamed:(NSString *)name key:(NSString *)key default:(BOOL)defaultValue {
    PSSpecifier *s = [PSSpecifier preferenceSpecifierNamed:name target:self
        set:@selector(setPreferenceValue:specifier:) get:@selector(readPreferenceValue:)
        detail:nil cell:PSSwitchCell edit:nil];
    [s setProperty:key forKey:@"key"];
    [s setProperty:kDomain forKey:@"defaults"];
    [s setProperty:@(defaultValue) forKey:@"default"];
    [s setProperty:kPrefsChanged forKey:@"PostNotification"];
    return s;
}

- (PSSpecifier *)groupNamed:(NSString *)name footer:(NSString *)footer {
    PSSpecifier *g = [PSSpecifier groupSpecifierWithName:name];
    if (footer) [g setProperty:footer forKey:@"footerText"];
    return g;
}

- (PSSpecifier *)linkNamed:(NSString *)name url:(NSString *)url {
    PSSpecifier *b = [PSSpecifier preferenceSpecifierNamed:name target:self set:nil get:nil detail:nil cell:PSButtonCell edit:nil];
    b.buttonAction = @selector(openLink:);
    [b setProperty:url forKey:@"url"];
    return b;
}

- (void)openLink:(PSSpecifier *)specifier {
    [[UIApplication sharedApplication] openURL:[NSURL URLWithString:[specifier propertyForKey:@"url"]] options:@{} completionHandler:nil];
}

- (NSArray *)specifiers {
    if (!_specifiers) {
        NSMutableArray *specs = [NSMutableArray array];
        [specs addObject:[self groupNamed:nil footer:nil]];
        [specs addObject:[self switchNamed:@"Enabled" key:@"Enabled" default:YES]];

        [specs addObject:[self groupNamed:@"Contact" footer:@"__NAME__ by __AUTHOR__. Licensed under __LICENSE__."]];
__CONTACT_SPECS__
        _specifiers = specs;
    }
    return _specifiers;
}

@end
