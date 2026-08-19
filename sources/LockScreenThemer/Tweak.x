#import <UIKit/UIKit.h>
static BOOL MLCAuthTree(UIView *v, NSInteger d) { if (!v || d > 30) return NO; NSString *n = NSStringFromClass(v.class).lowercaseString; if ([n containsString:@"passcode"] || [n containsString:@"pinentry"] || [n containsString:@"pinview"] || [n containsString:@"biometric"] || [n containsString:@"authentication"] || [n containsString:@"secureentry"] || [n containsString:@"authent"]) return YES; for (UIView *c in v.subviews) if (MLCAuthTree(c, d + 1)) return YES; return NO; }
static BOOL MLCAuthVisible(UIWindow *preferred) { if (MLCAuthTree(preferred, 0)) return YES; for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) if ([scene isKindOfClass:UIWindowScene.class]) for (UIWindow *w in ((UIWindowScene *)scene).windows) if (w != preferred && MLCAuthTree(w, 0)) return YES; return NO; }
static BOOL MLCIsCustomTag(NSInteger tag) { static NSInteger tags[] = {0x263601,0x42415548,0x424901,0x424C5550,0x42554242,0x43435501,0x444B01,0x465001,0x47524146,0x48574301,0x48574302,0x48574303,0x48574304,0x48574305,0x4C5101,0x4C535442,0x4C535443,0x4D454C54,0x4D484301,0x4E454F4E,0x4E5201,0x504701,0x505201,0x524101,0x524C01,0x53504C54,0x53544152,0x53554E53,0x53574301,0x544101,0x544D01,0x54595045,0x56415052,0x575001,0x575401,0xA370,0xBC1508,0xBC1509,0xFEE5}; NSUInteger count = sizeof(tags) / sizeof(tags[0]); for (NSUInteger i = 0; i < count; i++) if (tag == tags[i]) return YES; return NO; }
static __unused void MLCDisableAllCustomViews(void);
static void MLCDisableCustomViews(UIView *v) { if (!v) return; NSArray *children = [v.subviews copy]; for (UIView *c in children) { if (MLCIsCustomTag(c.tag)) { [c removeFromSuperview]; continue; } c.alpha = 1.0; c.userInteractionEnabled = YES; MLCDisableCustomViews(c); } }
#import <Foundation/Foundation.h>
#import <CoreText/CoreText.h>

static NSInteger const LSTClockTag = 0x4C535443;
static NSInteger const LSTBackgroundTag = 0x4C535442;
static NSInteger const LSTThemeButtonTag = 0x4C535443 + 1;
static NSInteger const LSTPanelTag = 0x4C535443 + 2;
static NSInteger const LSTOverlayTag = 0x4C535443 + 3;
static NSTimer *LSTTimer;
static NSHashTable *LSTHosts;
static __weak UIView *LSTLockHost;
static __weak UIView *LSTOverlay;
static UIImage *LSTCachedWallpaper;
static NSInteger LSTCachedWallpaperIndex = -1;
static UIFont *LSTCachedFont;
static NSInteger LSTCachedFontIndex = -1;
static NSArray<NSString *> *LSTFontNames;
static NSArray<NSString *> *LSTFontFiles;
static NSInteger const LSTWallpaperCount = 13;

@interface LSTActionTarget : NSObject
@end
static LSTActionTarget *LSTTarget;

static NSUserDefaults *LSTDefaults(void) { return [NSUserDefaults standardUserDefaults]; }
static NSInteger LSTInt(NSString *key, NSInteger fallback) { NSNumber *n = [LSTDefaults() objectForKey:key]; return n ? n.integerValue : fallback; }
static CGFloat LSTFloat(NSString *key, CGFloat fallback) { NSNumber *n = [LSTDefaults() objectForKey:key]; return n ? n.doubleValue : fallback; }
static BOOL LSTBool(NSString *key, BOOL fallback) { NSNumber *n = [LSTDefaults() objectForKey:key]; return n ? n.boolValue : fallback; }
static void LSTSetInt(NSString *key, NSInteger value) { [LSTDefaults() setInteger:value forKey:key]; }
static void LSTSetFloat(NSString *key, CGFloat value) { [LSTDefaults() setFloat:value forKey:key]; }
static void LSTResetVisualDefaults(void) {
    if ([LSTDefaults() integerForKey:@"layoutVersion"] >= 3) return;
    LSTSetFloat(@"fontSize", 62.0);
    LSTSetFloat(@"posX", 0.0);
    LSTSetFloat(@"posY", 0.0);
    LSTSetFloat(@"angle", 0.0);
    LSTSetInt(@"colorIndex", 0);
    [LSTDefaults() setInteger:3 forKey:@"layoutVersion"];
}

static NSString *LSTNow(void) {
    NSDateFormatter *f = [[NSDateFormatter alloc] init];
    f.locale = [NSLocale currentLocale];
    f.timeStyle = NSDateFormatterShortStyle;
    f.dateStyle = NSDateFormatterNoStyle;
    return [[f stringFromDate:[NSDate date]] uppercaseString];
}

static void LSTPrepareFontLists(void) {
    if (LSTFontNames) return;
    LSTFontNames = @[@"Permanent Marker", @"Bungee", @"Bungee Shade", @"Chakra Petch", @"Changa One", @"Cinzel", @"Comfortaa", @"Courier Prime", @"Creepster", @"DM Mono", @"Fira Code", @"Fjalla One", @"IBM Plex Mono", @"Josefin Sans", @"Kanit", @"Lobster", @"Orbitron", @"Oswald", @"Pacifico", @"Patrick Hand", @"Press Start 2P", @"Righteous", @"Roboto Slab", @"Russo One", @"Silkscreen", @"Space Mono", @"Special Elite", @"Staatliches", @"Unica One", @"VT323"];
    LSTFontFiles = @[@"PermanentMarker.ttf", @"Bungee.ttf", @"BungeeShade.ttf", @"ChakraPetch.ttf", @"ChangaOne.ttf", @"Cinzel.ttf", @"Comfortaa.ttf", @"CourierPrime.ttf", @"Creepster.ttf", @"DMMono.ttf", @"FiraCode.ttf", @"FjallaOne.ttf", @"IBMPlexMono.ttf", @"JosefinSans.ttf", @"Kanit.ttf", @"Lobster.ttf", @"Orbitron.ttf", @"Oswald.ttf", @"Pacifico.ttf", @"PatrickHand.ttf", @"PressStart2P.ttf", @"Righteous.ttf", @"RobotoSlab.ttf", @"RussoOne.ttf", @"Silkscreen.ttf", @"SpaceMono.ttf", @"SpecialElite.ttf", @"Staatliches.ttf", @"UnicaOne.ttf", @"VT323.ttf"];
}

static UIFont *LSTFont(void) {
    LSTPrepareFontLists();
    NSInteger index = MAX(0, MIN(LSTInt(@"fontIndex", 0), (NSInteger)LSTFontNames.count - 1));
    CGFloat size = LSTFloat(@"fontSize", 78.0);
    if (index != LSTCachedFontIndex || !LSTCachedFont || fabs(LSTCachedFont.pointSize - size) > 0.1) {
        NSString *path = [@"/var/jb/usr/lib/TweakInject/LockScreenThemerAssets/fonts" stringByAppendingPathComponent:LSTFontFiles[index]];
        CFErrorRef error = NULL;
        CTFontManagerRegisterFontsForURL((__bridge CFURLRef)[NSURL fileURLWithPath:path], kCTFontManagerScopeProcess, &error);
        if (error) CFRelease(error);
        LSTCachedFont = [UIFont fontWithName:LSTFontNames[index] size:size];
        if (!LSTCachedFont) LSTCachedFont = [UIFont systemFontOfSize:size weight:UIFontWeightBold];
        LSTCachedFontIndex = index;
    }
    return LSTCachedFont;
}

static UIImage *LSTWallpaper(void) {
    NSInteger index = MAX(1, MIN(LSTInt(@"wallpaperIndex", 1), LSTWallpaperCount));
    if (index != LSTCachedWallpaperIndex || !LSTCachedWallpaper) {
        NSString *path = [NSString stringWithFormat:@"/var/jb/usr/lib/TweakInject/LockScreenThemerAssets/wallpapers/wallpaper%02ld.jpg", (long)index];
        LSTCachedWallpaper = [UIImage imageWithContentsOfFile:path];
        LSTCachedWallpaperIndex = index;
    }
    return LSTCachedWallpaper;
}

static UIColor *LSTColor(void) {
    NSArray *colors = @[[UIColor whiteColor], [UIColor blackColor], [UIColor colorWithRed:.1 green:.9 blue:1 alpha:1], [UIColor colorWithRed:1 green:.25 blue:.55 alpha:1], [UIColor colorWithRed:1 green:.75 blue:.15 alpha:1], [UIColor colorWithRed:.65 green:.4 blue:1 alpha:1]];
    return colors[MAX(0, MIN(LSTInt(@"colorIndex", 0), 5))];
}

static void LSTRefresh(UIView *host);
static void LSTShowPanel(UIButton *sender);
static void LSTAction(UIButton *sender);

static void LSTHideOriginalChildren(UIView *host) {
    for (UIView *child in host.subviews) {
        if (child.tag == LSTOverlayTag) continue;
        child.alpha = 0.0;
        child.userInteractionEnabled = NO;
    }
}
static void LSTRestoreOriginalChildren(UIView *host) {
    for (UIView *child in host.subviews) {
        if (child.tag == LSTOverlayTag) continue;
        child.alpha = 1.0;
        child.userInteractionEnabled = YES;
    }
}

static BOOL LSTPasscodeViewAtDepth(UIView *view, NSInteger depth) {
    if (!view || depth > 5) return NO;
    NSString *name = NSStringFromClass(view.class).lowercaseString;
    if ([name containsString:@"passcode"] || [name containsString:@"pinentry"] || [name containsString:@"pinview"] || [name containsString:@"biometric"]) return YES;
    for (UIView *child in view.subviews) {
        if (!child.hidden && child.alpha > 0.01 && LSTPasscodeViewAtDepth(child, depth + 1)) return YES;
    }
    return NO;
}
static BOOL LSTPasscodeView(UIView *view) { return LSTPasscodeViewAtDepth(view, 0); }
static void LSTRemoveOverlay(void) {
    [LSTOverlay removeFromSuperview];
    LSTOverlay = nil;
}

static void LSTAction(UIButton *sender) {
    NSString *a = sender.accessibilityIdentifier;
    if ([a isEqualToString:@"fontNext"]) LSTSetInt(@"fontIndex", (LSTInt(@"fontIndex", 0) + 1) % LSTFontNames.count);
    else if ([a isEqualToString:@"fontPrev"]) LSTSetInt(@"fontIndex", (LSTInt(@"fontIndex", 0) - 1 + LSTFontNames.count) % LSTFontNames.count);
    else if ([a isEqualToString:@"wallNext"]) LSTSetInt(@"wallpaperIndex", (LSTInt(@"wallpaperIndex", 1) % LSTWallpaperCount) + 1);
    else if ([a isEqualToString:@"wallPrev"]) LSTSetInt(@"wallpaperIndex", (LSTInt(@"wallpaperIndex", 1) - 2 + LSTWallpaperCount) % LSTWallpaperCount + 1);
    else if ([a isEqualToString:@"sizeUp"]) LSTSetFloat(@"fontSize", MIN(112, LSTFloat(@"fontSize", 78) + 6));
    else if ([a isEqualToString:@"sizeDown"]) LSTSetFloat(@"fontSize", MAX(38, LSTFloat(@"fontSize", 78) - 6));
    else if ([a isEqualToString:@"angleLeft"]) LSTSetFloat(@"angle", LSTFloat(@"angle", 0) - .08);
    else if ([a isEqualToString:@"angleRight"]) LSTSetFloat(@"angle", LSTFloat(@"angle", 0) + .08);
    else if ([a isEqualToString:@"left"]) LSTSetFloat(@"posX", LSTFloat(@"posX", 0) - 12);
    else if ([a isEqualToString:@"right"]) LSTSetFloat(@"posX", LSTFloat(@"posX", 0) + 12);
    else if ([a isEqualToString:@"up"]) LSTSetFloat(@"posY", LSTFloat(@"posY", 0) - 12);
    else if ([a isEqualToString:@"down"]) LSTSetFloat(@"posY", LSTFloat(@"posY", 0) + 12);
    else if ([a isEqualToString:@"color"]) LSTSetInt(@"colorIndex", (LSTInt(@"colorIndex", 0) + 1) % 6);
    LSTRefresh(LSTLockHost);
}

static void LSTBuildPanel(UIView *container) {
    UIView *panel = [[UIView alloc] initWithFrame:CGRectMake(12, 78, container.bounds.size.width - 24, 210)];
    panel.tag = LSTPanelTag;
    panel.backgroundColor = [[UIColor blackColor] colorWithAlphaComponent:.82];
    panel.layer.cornerRadius = 14;
    panel.layer.borderWidth = 1;
    panel.layer.borderColor = [[UIColor whiteColor] colorWithAlphaComponent:.32].CGColor;
    [container addSubview:panel];
    UILabel *title = [[UILabel alloc] initWithFrame:CGRectMake(12, 8, panel.bounds.size.width - 86, 24)];
    title.text = @"LOCKSCREEN THEMER";
    title.textColor = UIColor.whiteColor;
    title.font = [UIFont systemFontOfSize:13 weight:UIFontWeightBold];
    [panel addSubview:title];
    UIButton *done = [UIButton buttonWithType:UIButtonTypeSystem];
    done.frame = CGRectMake(panel.bounds.size.width - 68, 7, 58, 26);
    [done setTitle:@"DONE" forState:UIControlStateNormal];
    [done setTitleColor:[UIColor colorWithRed:.4 green:.85 blue:1 alpha:1] forState:UIControlStateNormal];
    done.titleLabel.font = [UIFont systemFontOfSize:12 weight:UIFontWeightBold];
    [done addTarget:LSTTarget action:@selector(closePanel:) forControlEvents:UIControlEventTouchUpInside];
    [panel addSubview:done];
    NSArray *items = @[@[@"‹ FONT", @"fontPrev"], @[@"FONT ›", @"fontNext"], @[@"‹ WALL", @"wallPrev"], @[@"WALL ›", @"wallNext"], @[@"SIZE −", @"sizeDown"], @[@"SIZE +", @"sizeUp"], @[@"ANGLE −", @"angleLeft"], @[@"ANGLE +", @"angleRight"], @[@"←", @"left"], @[@"→", @"right"], @[@"↑", @"up"], @[@"↓", @"down"], @[@"COLOR", @"color"]];
    CGFloat cell = (panel.bounds.size.width - 38) / 4.0;
    for (NSInteger i = 0; i < items.count; i++) {
        UIButton *b = [UIButton buttonWithType:UIButtonTypeSystem];
        b.frame = CGRectMake(10 + (i % 4) * (cell + 4), 40 + (i / 4) * 36, cell, 29);
        b.accessibilityIdentifier = items[i][1];
        [b setTitle:items[i][0] forState:UIControlStateNormal];
        [b setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
        b.titleLabel.font = [UIFont systemFontOfSize:11 weight:UIFontWeightSemibold];
        b.backgroundColor = [[UIColor whiteColor] colorWithAlphaComponent:.16];
        b.layer.cornerRadius = 6;
        [b addTarget:LSTTarget action:@selector(themeAction:) forControlEvents:UIControlEventTouchUpInside];
        [panel addSubview:b];
    }
}

static void LSTShowPanel(UIButton *sender) {
    UIView *container = LSTOverlay ?: sender.superview;
    container.userInteractionEnabled = YES;
    UIView *panel = [container viewWithTag:LSTPanelTag];
    if (!panel) { LSTBuildPanel(container); panel = [container viewWithTag:LSTPanelTag]; }
    panel.userInteractionEnabled = YES;
    panel.hidden = NO;
}

static void LSTRefresh(UIView *host) { if (MLCAuthVisible(host.window)) { MLCDisableCustomViews(host.window); return; }
    if (!host || !host.window) return;
    if (![NSStringFromClass(host.class) isEqualToString:@"SBFLockScreenDateView"]) return;
    LSTLockHost = host;
    if (!LSTHosts) LSTHosts = [NSHashTable weakObjectsHashTable];
    [LSTHosts addObject:host];
    if (LSTPasscodeView(host.window)) {
        LSTRestoreOriginalChildren(host);
        LSTRemoveOverlay();
        return;
    }
    UIView *container = [host.window viewWithTag:LSTOverlayTag];
    if (!container) {
        container = [[UIView alloc] initWithFrame:host.window.bounds];
        container.tag = LSTOverlayTag;
        container.userInteractionEnabled = YES;
        container.clipsToBounds = YES;
        [host.window addSubview:container];
    }
    LSTOverlay = container;
    container.frame = host.window.bounds;
    UIImageView *background = (UIImageView *)[container viewWithTag:LSTBackgroundTag];
    if (![background isKindOfClass:[UIImageView class]]) {
        background = [[UIImageView alloc] initWithFrame:container.bounds];
        background.tag = LSTBackgroundTag;
        background.contentMode = UIViewContentModeScaleAspectFill;
        background.userInteractionEnabled = NO;
        background.layer.cornerRadius = 16;
        background.clipsToBounds = YES;
        [container addSubview:background];
    }
    background.hidden = NO;
    if (background.image != LSTWallpaper()) background.image = LSTWallpaper();
    background.frame = container.bounds;
    [container sendSubviewToBack:background];
    UILabel *clock = (UILabel *)[container viewWithTag:LSTClockTag];
    if (![clock isKindOfClass:[UILabel class]]) {
        clock = [[UILabel alloc] initWithFrame:CGRectZero];
        clock.tag = LSTClockTag;
        clock.textAlignment = NSTextAlignmentCenter;
        clock.adjustsFontSizeToFitWidth = YES;
        clock.minimumScaleFactor = .3;
        clock.userInteractionEnabled = NO;
        [container addSubview:clock];
    }
    clock.hidden = NO;
    clock.text = LSTNow();
    clock.font = LSTFont();
    clock.textColor = LSTColor();
    clock.layer.shadowColor = UIColor.blackColor.CGColor;
    clock.layer.shadowOpacity = .82;
    clock.layer.shadowRadius = 4;
    clock.layer.shadowOffset = CGSizeMake(2, 3);
    CGFloat size = MIN(82.0, MAX(48.0, LSTFloat(@"fontSize", 62)));
    CGFloat width = MIN(container.bounds.size.width - 30, 345);
    clock.frame = CGRectMake((container.bounds.size.width - width) / 2 + LSTFloat(@"posX", 0), 42.0 + LSTFloat(@"posY", 0), width, size + 26);
    clock.transform = CGAffineTransformMakeRotation(LSTFloat(@"angle", 0));
    [container bringSubviewToFront:clock];
    UIButton *theme = (UIButton *)[container viewWithTag:LSTThemeButtonTag];
    if (![theme isKindOfClass:[UIButton class]]) {
        theme = [UIButton buttonWithType:UIButtonTypeSystem];
        theme.tag = LSTThemeButtonTag;
        theme.frame = CGRectMake(12, container.bounds.size.height - 84, 58, 30);
        theme.backgroundColor = [[UIColor blackColor] colorWithAlphaComponent:.58];
        theme.layer.cornerRadius = 9;
        [theme setTitle:@"THEME" forState:UIControlStateNormal];
        [theme setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
        theme.titleLabel.font = [UIFont systemFontOfSize:10 weight:UIFontWeightBold];
        theme.enabled = YES;
        theme.userInteractionEnabled = YES;
        theme.exclusiveTouch = YES;
        [theme addTarget:LSTTarget action:@selector(showPanel:) forControlEvents:UIControlEventTouchUpInside];
        [container addSubview:theme];
    }
    theme.hidden = !LSTBool(@"showThemeButton", YES);
    [container bringSubviewToFront:theme];
    LSTHideOriginalChildren(host);
}

@implementation LSTActionTarget
- (void)showPanel:(UIButton *)sender { LSTShowPanel(sender); }
- (void)themeAction:(UIButton *)sender { LSTAction(sender); }
- (void)closePanel:(UIButton *)sender { sender.superview.hidden = YES; }
@end

%hook SBFLockScreenDateView
- (void)willMoveToWindow:(UIWindow *)window {
    if (!window) LSTRemoveOverlay();
    %orig;
}
- (void)didMoveToWindow {
    %orig;
    LSTRefresh((UIView *)self);
}
- (void)layoutSubviews {
    %orig;
    LSTRefresh((UIView *)self);
}
%end
%hook SBFLockScreenTimeView
- (void)willMoveToWindow:(UIWindow *)window {
    if (!window) LSTRemoveOverlay();
    %orig;
}
- (void)didMoveToWindow {
    %orig;
    LSTRefresh((UIView *)self);
}
- (void)layoutSubviews {
    %orig;
    LSTRefresh((UIView *)self);
}
%end
%hook CSProminentDisplayView
- (void)willMoveToWindow:(UIWindow *)window {
    if (!window) LSTRemoveOverlay();
    %orig;
}
- (void)didMoveToWindow {
    %orig;
    LSTRefresh((UIView *)self);
}
- (void)layoutSubviews {
    %orig;
    LSTRefresh((UIView *)self);
}
%end

%ctor {
    LSTHosts = [NSHashTable weakObjectsHashTable];
    LSTTarget = [LSTActionTarget new];
    LSTResetVisualDefaults();
    LSTPrepareFontLists();
    LSTTimer = [NSTimer scheduledTimerWithTimeInterval:1.0 repeats:YES block:^(NSTimer *timer) {
        dispatch_async(dispatch_get_main_queue(), ^{ LSTRefresh(LSTLockHost); });
    }];
    NSLog(@"[LockScreenThemer] optimized interactive themer loaded");
}

static __unused void MLCDisableAllCustomViews(void) { for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) if ([scene isKindOfClass:UIWindowScene.class]) for (UIWindow *w in ((UIWindowScene *)scene).windows) MLCDisableCustomViews(w); }
