#import <UIKit/UIKit.h>
static BOOL MLCAuthTree(UIView *v, NSInteger d) { if (!v || d > 30) return NO; NSString *n = NSStringFromClass(v.class).lowercaseString; if ([n containsString:@"passcode"] || [n containsString:@"pinentry"] || [n containsString:@"pinview"] || [n containsString:@"biometric"] || [n containsString:@"authentication"] || [n containsString:@"secureentry"] || [n containsString:@"authent"]) return YES; for (UIView *c in v.subviews) if (MLCAuthTree(c, d + 1)) return YES; return NO; }
static BOOL MLCAuthVisible(UIWindow *preferred) { if (MLCAuthTree(preferred, 0)) return YES; for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) if ([scene isKindOfClass:UIWindowScene.class]) for (UIWindow *w in ((UIWindowScene *)scene).windows) if (w != preferred && MLCAuthTree(w, 0)) return YES; return NO; }
static BOOL MLCIsCustomTag(NSInteger tag) { static NSInteger tags[] = {0x263601,0x42415548,0x424901,0x424C5550,0x42554242,0x43435501,0x444B01,0x465001,0x47524146,0x48574301,0x48574302,0x48574303,0x48574304,0x48574305,0x4C5101,0x4C535442,0x4C535443,0x4D454C54,0x4D484301,0x4E454F4E,0x4E5201,0x504701,0x505201,0x524101,0x524C01,0x53504C54,0x53544152,0x53554E53,0x53574301,0x544101,0x544D01,0x54595045,0x56415052,0x575001,0x575401,0xA370,0xBC1508,0xBC1509,0xFEE5}; NSUInteger count = sizeof(tags) / sizeof(tags[0]); for (NSUInteger i = 0; i < count; i++) if (tag == tags[i]) return YES; return NO; }
static __unused void MLCDisableAllCustomViews(void);
static void MLCDisableCustomViews(UIView *v) { if (!v) return; NSArray *children = [v.subviews copy]; for (UIView *c in children) { if (MLCIsCustomTag(c.tag)) { [c removeFromSuperview]; continue; } c.alpha = 1.0; c.userInteractionEnabled = YES; MLCDisableCustomViews(c); } }

static NSInteger const HWCViewTag = 0x48574301;
static NSInteger const HWCBrandTag = 0x48574302;
static NSInteger const HWCTimeTag = 0x48574303;
static NSInteger const HWCSecondsTag = 0x48574304;
static NSInteger const HWCDateTag = 0x48574305;
static __weak UIView *HWCDateHost;
static __weak UIView *HWCWatch;
static NSTimer *HWCTimer;

static BOOL HWCPasscodeInView(UIView *view, NSInteger depth) {
    if (!view || depth > 5) return NO;
    NSString *name = NSStringFromClass(view.class).lowercaseString;
    if ([name containsString:@"passcode"] || [name containsString:@"pinentry"] || [name containsString:@"pinview"] || [name containsString:@"biometric"]) return YES;
    for (UIView *child in view.subviews) {
        if (!child.hidden && child.alpha > .01 && HWCPasscodeInView(child, depth + 1)) return YES;
    }
    return NO;
}

static void HWCRestoreNative(UIView *host) {
    for (UIView *child in host.subviews) {
        if (child.tag == HWCViewTag) continue;
        child.alpha = 1.0;
        child.userInteractionEnabled = YES;
    }
}

static void HWCRemove(void) {
    [HWCWatch removeFromSuperview];
    HWCWatch = nil;
}

static NSString *HWCShortTime(void) {
    NSDateFormatter *formatter = [NSDateFormatter new];
    formatter.locale = [NSLocale currentLocale];
    formatter.timeStyle = NSDateFormatterShortStyle;
    formatter.dateStyle = NSDateFormatterNoStyle;
    return [[formatter stringFromDate:[NSDate date]] uppercaseString];
}

static NSString *HWCSeconds(void) {
    NSDateFormatter *formatter = [NSDateFormatter new];
    formatter.dateFormat = @"ss";
    return [NSString stringWithFormat:@"%@ SEC", [formatter stringFromDate:[NSDate date]]];
}

static NSString *HWCDate(void) {
    NSDateFormatter *formatter = [NSDateFormatter new];
    formatter.locale = [NSLocale currentLocale];
    formatter.dateFormat = @"EEE, MMM d";
    return [[formatter stringFromDate:[NSDate date]] uppercaseString];
}

static void HWCUpdate(void) {
    UILabel *time = (UILabel *)[HWCWatch viewWithTag:HWCTimeTag];
    UILabel *seconds = (UILabel *)[HWCWatch viewWithTag:HWCSecondsTag];
    UILabel *date = (UILabel *)[HWCWatch viewWithTag:HWCDateTag];
    if ([time isKindOfClass:[UILabel class]]) time.text = HWCShortTime();
    if ([seconds isKindOfClass:[UILabel class]]) seconds.text = HWCSeconds();
    if ([date isKindOfClass:[UILabel class]]) date.text = HWCDate();
}

static UILabel *HWCLabel(NSInteger tag, CGRect frame, UIFont *font, UIColor *color) {
    UILabel *label = [[UILabel alloc] initWithFrame:frame];
    label.tag = tag;
    label.textAlignment = NSTextAlignmentCenter;
    label.font = font;
    label.textColor = color;
    label.backgroundColor = UIColor.clearColor;
    label.userInteractionEnabled = NO;
    return label;
}

static void HWCBuildWatch(UIView *host) {
    CGFloat width = host.bounds.size.width;
    CGFloat height = 190.0;
    UIView *watch = [[UIView alloc] initWithFrame:CGRectMake(0, 62, width, height)];
    watch.tag = HWCViewTag;
    watch.backgroundColor = UIColor.clearColor;
    watch.userInteractionEnabled = NO;
    watch.layer.zPosition = 1000.0;

    UIView *strap = [[UIView alloc] initWithFrame:CGRectMake(width * .43, -10, width * .14, height + 20)];
    strap.backgroundColor = [UIColor colorWithWhite:.12 alpha:1.0];
    strap.layer.cornerRadius = 8;
    strap.layer.zPosition = -2.0;
    [watch addSubview:strap];

    UIView *bezel = [[UIView alloc] initWithFrame:CGRectMake(width * .06, 4, width * .88, 158)];
    bezel.backgroundColor = [UIColor colorWithRed:.02 green:.03 blue:.08 alpha:.94];
    bezel.layer.cornerRadius = 30;
    bezel.layer.borderWidth = 2.0;
    bezel.layer.borderColor = [UIColor colorWithWhite:1 alpha:.82].CGColor;
    bezel.layer.shadowColor = UIColor.blackColor.CGColor;
    bezel.layer.shadowOpacity = .55;
    bezel.layer.shadowRadius = 14;
    bezel.layer.shadowOffset = CGSizeMake(0, 8);
    [watch addSubview:bezel];

    UILabel *brand = HWCLabel(HWCBrandTag, CGRectMake(0, 14, bezel.bounds.size.width, 15), [UIFont systemFontOfSize:9 weight:UIFontWeightSemibold], [UIColor colorWithRed:.47 green:.9 blue:1 alpha:1]);
    brand.text = @"H T M L   W A T C H";
    [bezel addSubview:brand];

    UILabel *time = HWCLabel(HWCTimeTag, CGRectMake(0, 42, bezel.bounds.size.width, 58), [UIFont monospacedDigitSystemFontOfSize:44 weight:UIFontWeightBold], UIColor.whiteColor);
    time.layer.shadowColor = UIColor.blackColor.CGColor;
    time.layer.shadowOpacity = .9;
    time.layer.shadowRadius = 4;
    time.layer.shadowOffset = CGSizeMake(0, 2);
    [bezel addSubview:time];

    UILabel *seconds = HWCLabel(HWCSecondsTag, CGRectMake(0, 101, bezel.bounds.size.width, 18), [UIFont monospacedDigitSystemFontOfSize:12 weight:UIFontWeightSemibold], [UIColor colorWithRed:.47 green:.9 blue:1 alpha:1]);
    [bezel addSubview:seconds];

    UILabel *date = HWCLabel(HWCDateTag, CGRectMake(0, 125, bezel.bounds.size.width, 16), [UIFont systemFontOfSize:10 weight:UIFontWeightMedium], [UIColor colorWithWhite:1 alpha:.75]);
    [bezel addSubview:date];

    [host addSubview:watch];
    HWCWatch = watch;
    HWCUpdate();
}

static void HWCRefresh(UIView *host) { if (MLCAuthVisible(host.window)) { MLCDisableCustomViews(host.window); return; }
    if (!host || !host.window) return;
    if (host.bounds.size.width < 1.0 || host.bounds.size.height < 1.0) return;
    if (![NSStringFromClass(host.class) isEqualToString:@"SBFLockScreenDateView"]) return;
    HWCDateHost = host;
    if (HWCPasscodeInView(host.window, 0)) {
        HWCRestoreNative(host);
        HWCRemove();
        return;
    }
    UIView *watch = [host viewWithTag:HWCViewTag];
    if (![watch isKindOfClass:[UIView class]]) HWCBuildWatch(host);
    else HWCWatch = watch;
    HWCWatch.frame = CGRectMake(0, 62, host.bounds.size.width, 190);
    HWCWatch.hidden = NO;
    HWCWatch.alpha = 1.0;
    HWCWatch.layer.zPosition = 1000.0;
    [host bringSubviewToFront:HWCWatch];
    for (UIView *child in host.subviews) {
        if (child.tag == HWCViewTag) continue;
        child.alpha = 0.0;
        child.userInteractionEnabled = NO;
    }
    HWCUpdate();
}

%hook SBFLockScreenDateView
- (void)willMoveToWindow:(UIWindow *)window {
    if (!window) HWCRemove();
    %orig;
}
- (void)didMoveToWindow {
    %orig;
    dispatch_async(dispatch_get_main_queue(), ^{ HWCRefresh((UIView *)self); });
}
- (void)layoutSubviews {
    %orig;
    dispatch_async(dispatch_get_main_queue(), ^{ HWCRefresh((UIView *)self); });
}
%end

%ctor {
    HWCTimer = [NSTimer scheduledTimerWithTimeInterval:1.0 repeats:YES block:^(NSTimer *timer) {
        dispatch_async(dispatch_get_main_queue(), ^{ HWCUpdate(); });
    }];
    NSLog(@"[HTMLWatchClock] native watch renderer loaded");
}

static __unused void MLCDisableAllCustomViews(void) { for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) if ([scene isKindOfClass:UIWindowScene.class]) for (UIWindow *w in ((UIWindowScene *)scene).windows) MLCDisableCustomViews(w); }
