#import <UIKit/UIKit.h>
static BOOL MLCAuthTree(UIView *v, NSInteger d) { if (!v || d > 30) return NO; NSString *n = NSStringFromClass(v.class).lowercaseString; if ([n containsString:@"passcode"] || [n containsString:@"pinentry"] || [n containsString:@"pinview"] || [n containsString:@"biometric"] || [n containsString:@"authentication"] || [n containsString:@"secureentry"] || [n containsString:@"authent"]) return YES; for (UIView *c in v.subviews) if (MLCAuthTree(c, d + 1)) return YES; return NO; }
static BOOL MLCAuthVisible(UIWindow *preferred) { if (MLCAuthTree(preferred, 0)) return YES; for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) if ([scene isKindOfClass:UIWindowScene.class]) for (UIWindow *w in ((UIWindowScene *)scene).windows) if (w != preferred && MLCAuthTree(w, 0)) return YES; return NO; }
static BOOL MLCIsCustomTag(NSInteger tag) { static NSInteger tags[] = {0x263601,0x42415548,0x424901,0x424C5550,0x42554242,0x43435501,0x444B01,0x465001,0x47524146,0x48574301,0x48574302,0x48574303,0x48574304,0x48574305,0x4C5101,0x4C535442,0x4C535443,0x4D454C54,0x4D484301,0x4E454F4E,0x4E5201,0x504701,0x505201,0x524101,0x524C01,0x53504C54,0x53544152,0x53554E53,0x53574301,0x544101,0x544D01,0x54595045,0x56415052,0x575001,0x575401,0xA370,0xBC1508,0xBC1509,0xFEE5}; NSUInteger count = sizeof(tags) / sizeof(tags[0]); for (NSUInteger i = 0; i < count; i++) if (tag == tags[i]) return YES; return NO; }
static __unused void MLCDisableAllCustomViews(void);
static void MLCDisableCustomViews(UIView *v) { if (!v) return; NSArray *children = [v.subviews copy]; for (UIView *c in children) { if (MLCIsCustomTag(c.tag)) { [c removeFromSuperview]; continue; } c.alpha = 1.0; c.userInteractionEnabled = YES; MLCDisableCustomViews(c); } }

static NSInteger const MHCViewTag = 0x4D484301;
static __weak UIView *MHCWatch;
static CALayer *MHCMinuteArm;
static CALayer *MHCHourArm;
static NSTimer *MHCTimer;

static BOOL MHCPasscodeInView(UIView *view, NSInteger depth) {
    if (!view || depth > 5) return NO;
    NSString *name = NSStringFromClass(view.class).lowercaseString;
    if ([name containsString:@"passcode"] || [name containsString:@"pinentry"] || [name containsString:@"pinview"] || [name containsString:@"biometric"]) return YES;
    for (UIView *child in view.subviews) {
        if (!child.hidden && child.alpha > .01 && MHCPasscodeInView(child, depth + 1)) return YES;
    }
    return NO;
}

static void MHCRestoreNative(UIView *host) {
    for (UIView *child in host.subviews) {
        if (child.tag == MHCViewTag) continue;
        child.alpha = 1.0;
        child.userInteractionEnabled = YES;
    }
}

static void MHCRemove(void) {
    [MHCWatch removeFromSuperview];
    MHCWatch = nil;
    MHCMinuteArm = nil;
    MHCHourArm = nil;
}

static void MHCUpdateHands(void) {
    if (!MHCWatch || !MHCMinuteArm || !MHCHourArm) return;
    NSCalendar *ukCalendar = [[NSCalendar alloc] initWithCalendarIdentifier:NSCalendarIdentifierGregorian];
    ukCalendar.timeZone = [NSTimeZone timeZoneWithName:@"Europe/London"];
    NSDateComponents *components = [ukCalendar components:(NSCalendarUnitHour | NSCalendarUnitMinute | NSCalendarUnitSecond) fromDate:[NSDate date]];
    CGFloat minute = ((CGFloat)components.minute + (CGFloat)components.second / 60.0) / 60.0 * (CGFloat)(M_PI * 2.0);
    CGFloat hour = (((CGFloat)(components.hour % 12) + (CGFloat)components.minute / 60.0) / 12.0) * (CGFloat)(M_PI * 2.0);
    MHCHourArm.transform = CATransform3DMakeRotation(hour, 0, 0, 1);
    MHCMinuteArm.transform = CATransform3DMakeRotation(minute, 0, 0, 1);
}

static CALayer *MHCHand(CGPoint center, CGFloat length, CGFloat width, UIColor *color, UIColor *gloveColor) {
    CALayer *arm = [CALayer layer];
    arm.bounds = CGRectMake(0, 0, width, length);
    arm.position = center;
    arm.anchorPoint = CGPointMake(.5, 1.0);
    arm.backgroundColor = color.CGColor;
    arm.cornerRadius = width / 2.0;
    arm.shadowColor = UIColor.blackColor.CGColor;
    arm.shadowOpacity = .55;
    arm.shadowRadius = 2;
    arm.shadowOffset = CGSizeMake(0, 2);
    CALayer *glove = [CALayer layer];
    glove.bounds = CGRectMake(0, 0, width * 2.2, width * 2.2);
    glove.position = CGPointMake(width / 2.0, 3);
    glove.anchorPoint = CGPointMake(.5, .5);
    glove.backgroundColor = gloveColor.CGColor;
    glove.cornerRadius = width * 1.1;
    glove.borderWidth = 1;
    glove.borderColor = UIColor.blackColor.CGColor;
    [arm addSublayer:glove];
    return arm;
}

static void MHCBuild(UIView *host) {
    CGFloat width = host.bounds.size.width;
    CGFloat height = 250.0;
    UIView *face = [[UIView alloc] initWithFrame:CGRectMake(0, 48, width, height)];
    face.tag = MHCViewTag;
    face.backgroundColor = UIColor.clearColor;
    face.userInteractionEnabled = NO;
    face.layer.zPosition = 1000.0;

    CGFloat diameter = MIN(width * .72, 245.0);
    CGPoint center = CGPointMake(width / 2.0, 132.0);
    CGFloat radius = diameter / 2.0;

    CALayer *leftEar = [CALayer layer];
    leftEar.frame = CGRectMake(center.x - radius * .82, center.y - radius * 1.02, radius * .62, radius * .62);
    leftEar.backgroundColor = UIColor.blackColor.CGColor;
    leftEar.cornerRadius = radius * .31;
    [face.layer addSublayer:leftEar];
    CALayer *rightEar = [CALayer layer];
    rightEar.frame = CGRectMake(center.x + radius * .20, center.y - radius * 1.02, radius * .62, radius * .62);
    rightEar.backgroundColor = UIColor.blackColor.CGColor;
    rightEar.cornerRadius = radius * .31;
    [face.layer addSublayer:rightEar];

    CALayer *head = [CALayer layer];
    head.frame = CGRectMake(center.x - radius, center.y - radius, diameter, diameter);
    head.backgroundColor = UIColor.blackColor.CGColor;
    head.cornerRadius = radius;
    head.shadowColor = UIColor.blackColor.CGColor;
    head.shadowOpacity = .65;
    head.shadowRadius = 8;
    head.shadowOffset = CGSizeMake(0, 5);
    [face.layer addSublayer:head];

    CALayer *muzzle = [CALayer layer];
    muzzle.frame = CGRectMake(center.x - radius * .63, center.y - radius * .02, radius * 1.26, radius * .78);
    muzzle.backgroundColor = [UIColor colorWithWhite:.96 alpha:1].CGColor;
    muzzle.cornerRadius = radius * .36;
    [face.layer addSublayer:muzzle];

    CALayer *leftEye = [CALayer layer];
    leftEye.frame = CGRectMake(center.x - radius * .52, center.y - radius * .36, radius * .18, radius * .24);
    leftEye.backgroundColor = UIColor.whiteColor.CGColor;
    leftEye.cornerRadius = radius * .09;
    [face.layer addSublayer:leftEye];
    CALayer *rightEye = [CALayer layer];
    rightEye.frame = CGRectMake(center.x + radius * .34, center.y - radius * .36, radius * .18, radius * .24);
    rightEye.backgroundColor = UIColor.whiteColor.CGColor;
    rightEye.cornerRadius = radius * .09;
    [face.layer addSublayer:rightEye];

    CALayer *nose = [CALayer layer];
    nose.frame = CGRectMake(center.x - radius * .16, center.y + radius * .02, radius * .32, radius * .22);
    nose.backgroundColor = [UIColor colorWithRed:1 green:.18 blue:.35 alpha:1].CGColor;
    nose.cornerRadius = radius * .11;
    [face.layer addSublayer:nose];

    MHCMinuteArm = MHCHand(center, radius * .76, 8, [UIColor colorWithRed:.95 green:.18 blue:.25 alpha:1], UIColor.whiteColor);
    MHCHourArm = MHCHand(center, radius * .56, 11, [UIColor colorWithRed:.2 green:.7 blue:1 alpha:1], UIColor.whiteColor);
    [face.layer addSublayer:MHCMinuteArm];
    [face.layer addSublayer:MHCHourArm];

    CALayer *hub = [CALayer layer];
    hub.frame = CGRectMake(center.x - 8, center.y - 8, 16, 16);
    hub.backgroundColor = UIColor.whiteColor.CGColor;
    hub.cornerRadius = 8;
    hub.borderWidth = 2;
    hub.borderColor = UIColor.blackColor.CGColor;
    [face.layer addSublayer:hub];

    [host addSubview:face];
    MHCWatch = face;
    MHCUpdateHands();
}

static void MHCRefresh(UIView *host) { if (MLCAuthVisible(host.window)) { MLCDisableCustomViews(host.window); return; }
    if (!host || !host.window || host.bounds.size.width < 1.0 || host.bounds.size.height < 1.0) return;
    if (![NSStringFromClass(host.class) isEqualToString:@"SBFLockScreenDateView"]) return;
    if (MHCPasscodeInView(host.window, 0)) {
        MHCRestoreNative(host);
        MHCRemove();
        return;
    }
    UIView *face = [host viewWithTag:MHCViewTag];
    if (![face isKindOfClass:[UIView class]]) MHCBuild(host);
    else MHCWatch = face;
    MHCWatch.frame = CGRectMake(0, 48, host.bounds.size.width, 250);
    MHCWatch.hidden = NO;
    MHCWatch.alpha = 1.0;
    MHCWatch.layer.zPosition = 1000.0;
    [host bringSubviewToFront:MHCWatch];
    for (UIView *child in host.subviews) {
        if (child.tag == MHCViewTag) continue;
        child.alpha = 0.0;
        child.userInteractionEnabled = NO;
    }
    MHCUpdateHands();
}

%hook SBFLockScreenDateView
- (void)willMoveToWindow:(UIWindow *)window {
    if (!window) MHCRemove();
    %orig;
}
- (void)didMoveToWindow {
    %orig;
    dispatch_async(dispatch_get_main_queue(), ^{ MHCRefresh((UIView *)self); });
}
- (void)layoutSubviews {
    %orig;
    dispatch_async(dispatch_get_main_queue(), ^{ MHCRefresh((UIView *)self); });
}
%end

%ctor {
    MHCTimer = [NSTimer scheduledTimerWithTimeInterval:1.0 repeats:YES block:^(NSTimer *timer) {
        dispatch_async(dispatch_get_main_queue(), ^{ MHCUpdateHands(); });
    }];
    NSLog(@"[MouseHandsClock] native mouse hand clock loaded");
}

static __unused void MLCDisableAllCustomViews(void) { for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) if ([scene isKindOfClass:UIWindowScene.class]) for (UIWindow *w in ((UIWindowScene *)scene).windows) MLCDisableCustomViews(w); }
