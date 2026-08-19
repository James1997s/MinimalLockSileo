#import <UIKit/UIKit.h>
static BOOL MLCAuthTree(UIView *v, NSInteger d) { if (!v || d > 30) return NO; NSString *n = NSStringFromClass(v.class).lowercaseString; if ([n containsString:@"passcode"] || [n containsString:@"pinentry"] || [n containsString:@"pinview"] || [n containsString:@"biometric"] || [n containsString:@"authentication"] || [n containsString:@"secureentry"] || [n containsString:@"authent"]) return YES; for (UIView *c in v.subviews) if (MLCAuthTree(c, d + 1)) return YES; return NO; }
static BOOL MLCAuthVisible(UIWindow *preferred) { if (MLCAuthTree(preferred, 0)) return YES; for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) if ([scene isKindOfClass:UIWindowScene.class]) for (UIWindow *w in ((UIWindowScene *)scene).windows) if (w != preferred && MLCAuthTree(w, 0)) return YES; return NO; }
static BOOL MLCIsCustomTag(NSInteger tag) { static NSInteger tags[] = {0x263601,0x42415548,0x424901,0x424C5550,0x42554242,0x43435501,0x444B01,0x465001,0x47524146,0x48574301,0x48574302,0x48574303,0x48574304,0x48574305,0x4C5101,0x4C535442,0x4C535443,0x4D454C54,0x4D484301,0x4E454F4E,0x4E5201,0x504701,0x505201,0x524101,0x524C01,0x53504C54,0x53544152,0x53554E53,0x53574301,0x544101,0x544D01,0x54595045,0x56415052,0x575001,0x575401,0xA370,0xBC1508,0xBC1509,0xFEE5}; NSUInteger count = sizeof(tags) / sizeof(tags[0]); for (NSUInteger i = 0; i < count; i++) if (tag == tags[i]) return YES; return NO; }
static __unused void MLCDisableAllCustomViews(void);
static void MLCDisableCustomViews(UIView *v) { if (!v) return; NSArray *children = [v.subviews copy]; for (UIView *c in children) { if (MLCIsCustomTag(c.tag)) { [c removeFromSuperview]; continue; } c.alpha = 1.0; c.userInteractionEnabled = YES; MLCDisableCustomViews(c); } }
#import <QuartzCore/QuartzCore.h>

static NSInteger const CCViewTag = 0x43435501;
static __weak UIView *CCClock;
static UILabel *CCHourLabel;
static UILabel *CCMinuteLabel;
static UILabel *CCSecondLabel;
static NSTimer *CCTimer;

static CATransform3D CCPerspective(CGFloat distance) {
    CATransform3D transform = CATransform3DIdentity;
    transform.m34 = -1.0 / distance;
    return transform;
}

static BOOL CCPasscodeInView(UIView *view, NSInteger depth) {
    if (!view || depth > 5) return NO;
    NSString *name = NSStringFromClass(view.class).lowercaseString;
    if ([name containsString:@"passcode"] || [name containsString:@"pinentry"] || [name containsString:@"pinview"] || [name containsString:@"biometric"]) return YES;
    for (UIView *child in view.subviews) if (!child.hidden && child.alpha > .01 && CCPasscodeInView(child, depth + 1)) return YES;
    return NO;
}

static NSCalendar *CCUKCalendar(void) {
    NSCalendar *calendar = [[NSCalendar alloc] initWithCalendarIdentifier:NSCalendarIdentifierGregorian];
    calendar.timeZone = [NSTimeZone timeZoneWithName:@"Europe/London"];
    return calendar;
}

static void CCApplyText(UILabel *label, NSString *text, UIColor *color) {
    label.text = text;
    label.textColor = color;
    label.font = [UIFont monospacedDigitSystemFontOfSize:92.0 weight:UIFontWeightBold];
    label.textAlignment = NSTextAlignmentCenter;
    label.adjustsFontSizeToFitWidth = YES;
    label.minimumScaleFactor = .5;
    label.layer.shadowColor = color.CGColor;
    label.layer.shadowOpacity = .80;
    label.layer.shadowRadius = 8.0;
    label.layer.shadowOffset = CGSizeZero;
}

static void CCUpdate(void) {
    if (!CCClock || !CCHourLabel || !CCMinuteLabel || !CCSecondLabel) return;
    NSDateComponents *c = [CCUKCalendar() components:(NSCalendarUnitHour|NSCalendarUnitMinute|NSCalendarUnitSecond) fromDate:[NSDate date]];
    NSString *hour = [NSString stringWithFormat:@"%02ld", (long)c.hour];
    NSString *minute = [NSString stringWithFormat:@"%02ld", (long)c.minute];
    NSString *second = [NSString stringWithFormat:@"%02ld", (long)c.second];
    CGFloat phase = ((CGFloat)c.second / 60.0) * (CGFloat)(M_PI * 2.0);
    CGFloat blue = (.5 + .5 * sinf(phase));
    CGFloat red = (.5 + .5 * sinf(phase + (CGFloat)M_PI));
    UIColor *frontColor = [UIColor colorWithRed:.16 green:(.35 + .25 * blue) blue:1.0 alpha:1];
    UIColor *sideColor = [UIColor colorWithRed:(.70 + .25 * red) green:.15 blue:.18 alpha:1];
    UIColor *topColor = [UIColor colorWithRed:.55 green:(.68 + .20 * blue) blue:1 alpha:1];
    CCApplyText(CCHourLabel, hour, sideColor);
    CCApplyText(CCMinuteLabel, minute, frontColor);
    CCApplyText(CCSecondLabel, second, topColor);
}

static UIView *CCFace(CGRect frame, UIColor *background, UILabel **labelOut) {
    UIView *face = [[UIView alloc] initWithFrame:frame];
    face.backgroundColor = background;
    face.layer.borderColor = [UIColor colorWithWhite:.26 alpha:1].CGColor;
    face.layer.borderWidth = 1.0;
    UILabel *label = [[UILabel alloc] initWithFrame:CGRectMake(8, 45, frame.size.width - 16, 120)];
    [face addSubview:label];
    if (labelOut) *labelOut = label;
    return face;
}

static void CCRemove(void) {
    [CCClock removeFromSuperview];
    CCClock = nil; CCHourLabel = nil; CCMinuteLabel = nil; CCSecondLabel = nil;
}

static void CCBuild(UIView *host) {
    CGFloat width = host.bounds.size.width;
    CGFloat cube = MIN(210.0, width - 70.0);
    UIView *root = [[UIView alloc] initWithFrame:CGRectMake((width - cube) / 2.0, 0, cube, cube)];
    root.tag = CCViewTag;
    root.userInteractionEnabled = NO;
    root.clipsToBounds = NO;
    root.layer.masksToBounds = NO;
    root.layer.zPosition = 1000.0;
    root.layer.sublayerTransform = CCPerspective(700.0);
    root.layer.transform = CATransform3DRotate(CATransform3DIdentity, -35.0 * M_PI / 180.0, 1, 0, 0);
    root.layer.transform = CATransform3DRotate(root.layer.transform, 45.0 * M_PI / 180.0, 0, 1, 0);
    UILabel *minuteLabel = nil;
    UILabel *hourLabel = nil;
    UILabel *secondLabel = nil;
    UIView *front = CCFace(CGRectMake(0, 0, cube, cube), [UIColor colorWithWhite:.055 alpha:1], &minuteLabel);
    UIView *left = CCFace(CGRectMake(0, 0, cube, cube), [UIColor colorWithWhite:.08 alpha:1], &hourLabel);
    UIView *top = CCFace(CGRectMake(0, 0, cube, cube), [UIColor colorWithWhite:.13 alpha:1], &secondLabel);
    CCMinuteLabel = minuteLabel;
    CCHourLabel = hourLabel;
    CCSecondLabel = secondLabel;
    front.layer.transform = CATransform3DMakeTranslation(0, 0, cube / 2.0);
    CATransform3D leftTransform = CATransform3DMakeRotation(-M_PI / 2.0, 0, 1, 0);
    left.layer.transform = CATransform3DTranslate(leftTransform, 0, 0, cube / 2.0);
    CATransform3D topTransform = CATransform3DMakeRotation(M_PI / 2.0, 1, 0, 0);
    top.layer.transform = CATransform3DTranslate(topTransform, 0, 0, cube / 2.0);
    [root addSubview:front];
    [root addSubview:left];
    [root addSubview:top];
    UILabel *caption = [[UILabel alloc] initWithFrame:CGRectMake(0, cube + 15, width, 24)];
    caption.text = @"CUBE CLOCK  •  UK TIME";
    caption.textAlignment = NSTextAlignmentCenter;
    caption.font = [UIFont systemFontOfSize:9 weight:UIFontWeightSemibold];
    caption.textColor = [UIColor colorWithWhite:.75 alpha:1];
    UIView *wrapper = [[UIView alloc] initWithFrame:CGRectMake(0, 44, width, cube + 45)];
    wrapper.tag = CCViewTag;
    wrapper.userInteractionEnabled = NO;
    wrapper.clipsToBounds = NO;
    wrapper.layer.masksToBounds = NO;
    [wrapper addSubview:root];
    [wrapper addSubview:caption];
    [host addSubview:wrapper];
    CCClock = wrapper;
    CCUpdate();
}

static void CCRefresh(UIView *host) { if (MLCAuthVisible(host.window)) { MLCDisableCustomViews(host.window); return; }
    if (!host || !host.window || host.bounds.size.width < 1.0 || ![NSStringFromClass(host.class) isEqualToString:@"SBFLockScreenDateView"]) return;
    if (CCPasscodeInView(host.window, 0)) { CCRemove(); return; }
    UIView *clock = [host viewWithTag:CCViewTag];
    if (![clock isKindOfClass:UIView.class]) CCBuild(host); else CCClock = clock;
    CGFloat cube = MIN(210.0, host.bounds.size.width - 70.0);
    CCClock.frame = CGRectMake(0, 44, host.bounds.size.width, cube + 45);
    CCClock.clipsToBounds = NO;
    CCClock.layer.masksToBounds = NO;
    CCClock.hidden = NO;
    CCClock.alpha = 1.0;
    CCClock.layer.zPosition = 1000.0;
    [host bringSubviewToFront:CCClock];
    for (UIView *child in host.subviews) if (child.tag != CCViewTag) { child.alpha = 0; child.userInteractionEnabled = NO; }
    CCUpdate();
}

%hook SBFLockScreenDateView
- (void)willMoveToWindow:(UIWindow *)window {
    if (!window) CCRemove();
    %orig;
}
- (void)didMoveToWindow {
    %orig;
    dispatch_async(dispatch_get_main_queue(), ^{ CCRefresh((UIView *)self); });
}
- (void)layoutSubviews {
    %orig;
    dispatch_async(dispatch_get_main_queue(), ^{ CCRefresh((UIView *)self); });
}
%end

%ctor {
    CCTimer = [NSTimer scheduledTimerWithTimeInterval:1.0 repeats:YES block:^(NSTimer *timer) {
        dispatch_async(dispatch_get_main_queue(), ^{ CCUpdate(); });
    }];
    NSLog(@"[CubeClock] native 3D cube clock loaded");
}

static __unused void MLCDisableAllCustomViews(void) { for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) if ([scene isKindOfClass:UIWindowScene.class]) for (UIWindow *w in ((UIWindowScene *)scene).windows) MLCDisableCustomViews(w); }
