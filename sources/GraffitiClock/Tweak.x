#import <UIKit/UIKit.h>
static BOOL MLCAuthTree(UIView *v, NSInteger d) { if (!v || d > 30) return NO; NSString *n = NSStringFromClass(v.class).lowercaseString; if ([n containsString:@"passcode"] || [n containsString:@"pinentry"] || [n containsString:@"pinview"] || [n containsString:@"biometric"] || [n containsString:@"authentication"] || [n containsString:@"secureentry"] || [n containsString:@"authent"]) return YES; for (UIView *c in v.subviews) if (MLCAuthTree(c, d + 1)) return YES; return NO; }
static BOOL MLCAuthVisible(UIWindow *preferred) { if (MLCAuthTree(preferred, 0)) return YES; for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) if ([scene isKindOfClass:UIWindowScene.class]) for (UIWindow *w in ((UIWindowScene *)scene).windows) if (w != preferred && MLCAuthTree(w, 0)) return YES; return NO; }
static BOOL MLCIsCustomTag(NSInteger tag) { static NSInteger tags[] = {0x263601,0x42415548,0x424901,0x424C5550,0x42554242,0x43435501,0x444B01,0x465001,0x47524146,0x48574301,0x48574302,0x48574303,0x48574304,0x48574305,0x4C5101,0x4C535442,0x4C535443,0x4D454C54,0x4D484301,0x4E454F4E,0x4E5201,0x504701,0x505201,0x524101,0x524C01,0x53504C54,0x53544152,0x53554E53,0x53574301,0x544101,0x544D01,0x54595045,0x56415052,0x575001,0x575401,0xA370,0xBC1508,0xBC1509,0xFEE5}; NSUInteger count = sizeof(tags) / sizeof(tags[0]); for (NSUInteger i = 0; i < count; i++) if (tag == tags[i]) return YES; return NO; }
static __unused void MLCDisableAllCustomViews(void);
static void MLCDisableCustomViews(UIView *v) { if (!v) return; NSArray *children = [v.subviews copy]; for (UIView *c in children) { if (MLCIsCustomTag(c.tag)) { [c removeFromSuperview]; continue; } c.alpha = 1.0; c.userInteractionEnabled = YES; MLCDisableCustomViews(c); } }
#import <Foundation/Foundation.h>
#import <CoreText/CoreText.h>

static NSInteger const GCClockTag = 0x47524146;
static NSTimer *GCTimer;
static NSHashTable *GCHosts;
static UIFont *GCFont;

static void GCRegisterFont(void) {
    NSString *path = @"/var/jb/usr/lib/TweakInject/GraffitiClockAssets/PermanentMarker-Regular.ttf";
    NSURL *url = [NSURL fileURLWithPath:path];
    CFErrorRef error = NULL;
    CTFontManagerRegisterFontsForURL((__bridge CFURLRef)url, kCTFontManagerScopeProcess, &error);
    if (error) CFRelease(error);
    GCFont = [UIFont fontWithName:@"Permanent Marker" size:86.0];
    if (!GCFont) GCFont = [UIFont systemFontOfSize:86.0 weight:UIFontWeightHeavy];
}

static NSString *GCNow(void) {
    NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
    formatter.locale = [NSLocale currentLocale];
    formatter.timeStyle = NSDateFormatterShortStyle;
    formatter.dateStyle = NSDateFormatterNoStyle;
    return [[formatter stringFromDate:[NSDate date]] uppercaseString];
}

static UIView *GCContainerFor(UIView *host) {
    if (host.window) return host.window;
    return host.superview ?: host;
}

static void GCUpdate(UIView *host) { if (MLCAuthVisible(host.window)) { MLCDisableCustomViews(host.window); return; }
    if (!host || !host.window) return;
    if (!GCHosts) GCHosts = [NSHashTable weakObjectsHashTable];
    [GCHosts addObject:host];

    UIView *container = GCContainerFor(host);
    UILabel *clock = (UILabel *)[container viewWithTag:GCClockTag];
    if (![clock isKindOfClass:[UILabel class]]) {
        clock = [[UILabel alloc] initWithFrame:CGRectZero];
        clock.tag = GCClockTag;
        clock.textAlignment = NSTextAlignmentCenter;
        clock.adjustsFontSizeToFitWidth = YES;
        clock.minimumScaleFactor = 0.45;
        clock.numberOfLines = 1;
        clock.userInteractionEnabled = NO;
        clock.layer.shadowColor = [UIColor blackColor].CGColor;
        clock.layer.shadowOpacity = 0.9;
        clock.layer.shadowRadius = 5.0;
        clock.layer.shadowOffset = CGSizeMake(3, 4);
        [container addSubview:clock];
    }

    if (!GCFont) GCRegisterFont();
    NSDictionary *attributes = @{
        NSFontAttributeName: GCFont ?: [UIFont systemFontOfSize:86.0 weight:UIFontWeightHeavy],
        NSForegroundColorAttributeName: [UIColor colorWithWhite:0.98 alpha:1.0],
        NSStrokeColorAttributeName: [UIColor colorWithWhite:0.02 alpha:1.0],
        NSStrokeWidthAttributeName: @(-3.0)
    };
    clock.attributedText = [[NSAttributedString alloc] initWithString:GCNow() attributes:attributes];

    CGFloat width = MIN(container.bounds.size.width - 24.0, 360.0);
    CGFloat height = 132.0;
    CGFloat y = MAX(100.0, (container.bounds.size.height - height) * 0.46);
    clock.frame = CGRectMake((container.bounds.size.width - width) / 2.0, y, width, height);
    [container bringSubviewToFront:clock];

    if (host != container && ![host viewWithTag:GCClockTag]) {
        host.alpha = 0.0;
        host.userInteractionEnabled = NO;
    }
}

static void GCRefresh(void) { if (MLCAuthVisible(nil)) { MLCDisableAllCustomViews(); return; }
    dispatch_async(dispatch_get_main_queue(), ^{
        for (UIView *host in GCHosts.allObjects) GCUpdate(host);
    });
}

%hook SBFLockScreenDateView
- (void)didMoveToWindow {
    %orig;
    GCUpdate((UIView *)self);
}
- (void)layoutSubviews {
    %orig;
    GCUpdate((UIView *)self);
}
%end

%hook SBFLockScreenTimeView
- (void)didMoveToWindow {
    %orig;
    GCUpdate((UIView *)self);
}
- (void)layoutSubviews {
    %orig;
    GCUpdate((UIView *)self);
}
%end

%hook CSProminentDisplayView
- (void)didMoveToWindow {
    %orig;
    GCUpdate((UIView *)self);
}
- (void)layoutSubviews {
    %orig;
    GCUpdate((UIView *)self);
}
%end

%ctor {
    GCHosts = [NSHashTable weakObjectsHashTable];
    GCRegisterFont();
    GCTimer = [NSTimer scheduledTimerWithTimeInterval:1.0 repeats:YES block:^(NSTimer *timer) { GCRefresh(); }];
    NSLog(@"[GraffitiClock] loaded: center-screen custom font clock enabled");
}

static __unused void MLCDisableAllCustomViews(void) { for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) if ([scene isKindOfClass:UIWindowScene.class]) for (UIWindow *w in ((UIWindowScene *)scene).windows) MLCDisableCustomViews(w); }
