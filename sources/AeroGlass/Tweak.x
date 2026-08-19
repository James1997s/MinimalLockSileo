#import <UIKit/UIKit.h>
static BOOL MLCAuthTree(UIView *v, NSInteger d) { if (!v || d > 30) return NO; NSString *n = NSStringFromClass(v.class).lowercaseString; if ([n containsString:@"passcode"] || [n containsString:@"pinentry"] || [n containsString:@"pinview"] || [n containsString:@"biometric"] || [n containsString:@"authentication"] || [n containsString:@"secureentry"] || [n containsString:@"authent"]) return YES; for (UIView *c in v.subviews) if (MLCAuthTree(c, d + 1)) return YES; return NO; }
static BOOL MLCAuthVisible(UIWindow *preferred) { if (MLCAuthTree(preferred, 0)) return YES; for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) if ([scene isKindOfClass:UIWindowScene.class]) for (UIWindow *w in ((UIWindowScene *)scene).windows) if (w != preferred && MLCAuthTree(w, 0)) return YES; return NO; }
static BOOL MLCIsCustomTag(NSInteger tag) { static NSInteger tags[] = {0x263601,0x42415548,0x424901,0x424C5550,0x42554242,0x43435501,0x444B01,0x465001,0x47524146,0x48574301,0x48574302,0x48574303,0x48574304,0x48574305,0x4C5101,0x4C535442,0x4C535443,0x4D454C54,0x4D484301,0x4E454F4E,0x4E5201,0x504701,0x505201,0x524101,0x524C01,0x53504C54,0x53544152,0x53554E53,0x53574301,0x544101,0x544D01,0x54595045,0x56415052,0x575001,0x575401,0xA370,0xBC1508,0xBC1509,0xFEE5}; NSUInteger count = sizeof(tags) / sizeof(tags[0]); for (NSUInteger i = 0; i < count; i++) if (tag == tags[i]) return YES; return NO; }
static __unused void MLCDisableAllCustomViews(void);
static void MLCDisableCustomViews(UIView *v) { if (!v) return; NSArray *children = [v.subviews copy]; for (UIView *c in children) { if (MLCIsCustomTag(c.tag)) { [c removeFromSuperview]; continue; } c.alpha = 1.0; c.userInteractionEnabled = YES; MLCDisableCustomViews(c); } }
#import <Foundation/Foundation.h>

static NSString *const AGDomain = @"com.manus.aeroglass";
static NSString *const AGChanged = @"com.manus.aeroglass/preferences.changed";
static NSInteger const AGPanelTag = 0xA370;
static NSHashTable *AGHosts;

static id AGValue(NSString *key, id fallback) {
    CFPropertyListRef value = CFPreferencesCopyAppValue((__bridge CFStringRef)key, (__bridge CFStringRef)AGDomain);
    if (!value) return fallback;
    id result = CFBridgingRelease(value);
    return result ?: fallback;
}

static BOOL AGEnabled(void) {
    id value = AGValue(@"Enabled", @YES);
    return [value respondsToSelector:@selector(boolValue)] ? [value boolValue] : YES;
}

static CGFloat AGNumber(NSString *key, CGFloat fallback) {
    id value = AGValue(key, @(fallback));
    return [value respondsToSelector:@selector(doubleValue)] ? [value doubleValue] : fallback;
}

static UIBlurEffectStyle AGBlurStyle(void) {
    NSString *style = AGValue(@"BlurStyle", @"Dark");
    if ([style isEqualToString:@"Light"]) return UIBlurEffectStyleSystemMaterialLight;
    if ([style isEqualToString:@"System"]) return UIBlurEffectStyleSystemMaterial;
    return UIBlurEffectStyleSystemMaterialDark;
}

static void AGApplyPanel(UIView *host) { if (MLCAuthVisible(host.window)) { MLCDisableCustomViews(host.window); return; }
    if (!host || !host.window) return;
    if (!AGHosts) AGHosts = [NSHashTable weakObjectsHashTable];
    [AGHosts addObject:host];

    UIView *panel = [host viewWithTag:AGPanelTag];
    if (!AGEnabled()) {
        [panel removeFromSuperview];
        return;
    }

    if (![panel isKindOfClass:[UIVisualEffectView class]]) {
        UIVisualEffectView *blur = [[UIVisualEffectView alloc] initWithEffect:[UIBlurEffect effectWithStyle:AGBlurStyle()]];
        blur.tag = AGPanelTag;
        blur.userInteractionEnabled = NO;
        blur.layer.borderColor = [UIColor colorWithWhite:1.0 alpha:0.22].CGColor;
        blur.layer.borderWidth = 1.0;
        blur.layer.shadowColor = [UIColor blackColor].CGColor;
        blur.layer.shadowOpacity = 0.28;
        blur.layer.shadowRadius = 12.0;
        blur.layer.shadowOffset = CGSizeMake(0, 4);
        panel = blur;
        [host insertSubview:panel atIndex:0];
    } else {
        ((UIVisualEffectView *)panel).effect = [UIBlurEffect effectWithStyle:AGBlurStyle()];
    }

    CGFloat inset = AGNumber(@"PanelInset", 18.0);
    CGFloat radius = AGNumber(@"CornerRadius", 22.0);
    panel.frame = CGRectInset(host.bounds, -inset, -inset * 0.55);
    panel.layer.cornerRadius = radius;
    panel.layer.masksToBounds = YES;
    panel.alpha = AGNumber(@"Opacity", 0.22);
    [host sendSubviewToBack:panel];
}

static void AGScanView(UIView *view) {
    if (!view) return;
    NSString *name = NSStringFromClass(view.class);
    if ([name isEqualToString:@"SBFLockScreenDateView"] ||
        [name isEqualToString:@"SBFLockScreenTimeView"] ||
        [name isEqualToString:@"CSProminentDisplayView"]) {
        AGApplyPanel(view);
    }
    for (UIView *child in view.subviews) AGScanView(child);
}

static void AGScanWindows(void) { if (MLCAuthVisible(nil)) { MLCDisableAllCustomViews(); return; }
    dispatch_async(dispatch_get_main_queue(), ^{
        for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) {
            if (![scene isKindOfClass:[UIWindowScene class]]) continue;
            for (UIWindow *window in ((UIWindowScene *)scene).windows) {
                if (window.hidden || window.alpha < 0.01) continue;
                AGScanView(window);
            }
        }
    });
}

static void AGPreferencesChanged(CFNotificationCenterRef center, void *observer, CFStringRef name, const void *object, CFDictionaryRef userInfo) {
    dispatch_async(dispatch_get_main_queue(), ^{
        for (UIView *host in AGHosts.allObjects) {
            UIView *panel = [host viewWithTag:AGPanelTag];
            [panel removeFromSuperview];
            AGApplyPanel(host);
        }
        AGScanWindows();
    });
}

%hook SBFLockScreenDateView
- (void)didMoveToWindow {
    %orig;
    AGApplyPanel((UIView *)self);
}
- (void)layoutSubviews {
    %orig;
    AGApplyPanel((UIView *)self);
}
%end

%hook SBFLockScreenTimeView
- (void)didMoveToWindow {
    %orig;
    AGApplyPanel((UIView *)self);
}
- (void)layoutSubviews {
    %orig;
    AGApplyPanel((UIView *)self);
}
%end

%hook CSProminentDisplayView
- (void)didMoveToWindow {
    %orig;
    AGApplyPanel((UIView *)self);
}
- (void)layoutSubviews {
    %orig;
    AGApplyPanel((UIView *)self);
}
%end

%ctor {
    AGHosts = [NSHashTable weakObjectsHashTable];
    CFNotificationCenterAddObserver(CFNotificationCenterGetDarwinNotifyCenter(), NULL, AGPreferencesChanged, (__bridge CFStringRef)AGChanged, NULL, CFNotificationSuspensionBehaviorDeliverImmediately);
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{ AGScanWindows(); });
    NSLog(@"[AeroGlass] loaded: iOS 15 lock-screen activation enabled");
}

static __unused void MLCDisableAllCustomViews(void) { for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) if ([scene isKindOfClass:UIWindowScene.class]) for (UIWindow *w in ((UIWindowScene *)scene).windows) MLCDisableCustomViews(w); }
