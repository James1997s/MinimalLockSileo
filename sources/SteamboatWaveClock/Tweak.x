#import <UIKit/UIKit.h>
static BOOL MLCAuthTree(UIView *v, NSInteger d) { if (!v || d > 30) return NO; NSString *n = NSStringFromClass(v.class).lowercaseString; if ([n containsString:@"passcode"] || [n containsString:@"pinentry"] || [n containsString:@"pinview"] || [n containsString:@"biometric"] || [n containsString:@"authentication"] || [n containsString:@"secureentry"] || [n containsString:@"authent"]) return YES; for (UIView *c in v.subviews) if (MLCAuthTree(c, d + 1)) return YES; return NO; }
static BOOL MLCAuthVisible(UIWindow *preferred) { if (MLCAuthTree(preferred, 0)) return YES; for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) if ([scene isKindOfClass:UIWindowScene.class]) for (UIWindow *w in ((UIWindowScene *)scene).windows) if (w != preferred && MLCAuthTree(w, 0)) return YES; return NO; }
static BOOL MLCIsCustomTag(NSInteger tag) { static NSInteger tags[] = {0x263601,0x42415548,0x424901,0x424C5550,0x42554242,0x43435501,0x444B01,0x465001,0x47524146,0x48574301,0x48574302,0x48574303,0x48574304,0x48574305,0x4C5101,0x4C535442,0x4C535443,0x4D454C54,0x4D484301,0x4E454F4E,0x4E5201,0x504701,0x505201,0x524101,0x524C01,0x53504C54,0x53544152,0x53554E53,0x53574301,0x544101,0x544D01,0x54595045,0x56415052,0x575001,0x575401,0xA370,0xBC1508,0xBC1509,0xFEE5}; NSUInteger count = sizeof(tags) / sizeof(tags[0]); for (NSUInteger i = 0; i < count; i++) if (tag == tags[i]) return YES; return NO; }
static __unused void MLCDisableAllCustomViews(void);
static void MLCDisableCustomViews(UIView *v) { if (!v) return; NSArray *children = [v.subviews copy]; for (UIView *c in children) { if (MLCIsCustomTag(c.tag)) { [c removeFromSuperview]; continue; } c.alpha = 1.0; c.userInteractionEnabled = YES; MLCDisableCustomViews(c); } }
#import <QuartzCore/QuartzCore.h>

static NSInteger const SWCViewTag = 0x53574301;
static __weak UIView *SWCClock;
static UILabel *SWCDigitalEye;
static CAShapeLayer *SWCWave;
static CALayer *SWCHourMarker;
static CALayer *SWCMinuteMarker;
static NSTimer *SWCTimer;

static BOOL SWCPasscodeInView(UIView *view, NSInteger depth) {
    if (!view || depth > 5) return NO;
    NSString *name = NSStringFromClass(view.class).lowercaseString;
    if ([name containsString:@"passcode"] || [name containsString:@"pinentry"] || [name containsString:@"pinview"] || [name containsString:@"biometric"]) return YES;
    for (UIView *child in view.subviews) if (!child.hidden && child.alpha > .01 && SWCPasscodeInView(child, depth + 1)) return YES;
    return NO;
}

static void SWCRemove(void) {
    [SWCClock removeFromSuperview];
    SWCClock = nil; SWCDigitalEye = nil; SWCWave = nil; SWCHourMarker = nil; SWCMinuteMarker = nil;
}

static void SWCSetLabel(UILabel *label, NSString *text, CGFloat size, UIColor *color) {
    label.text = text; label.font = [UIFont monospacedDigitSystemFontOfSize:size weight:UIFontWeightBold]; label.textColor = color;
}

static NSCalendar *SWCUKCalendar(void) {
    NSCalendar *calendar = [[NSCalendar alloc] initWithCalendarIdentifier:NSCalendarIdentifierGregorian];
    calendar.timeZone = [NSTimeZone timeZoneWithName:@"Europe/London"];
    return calendar;
}

static CGFloat SWCY(CGFloat x, CGFloat width, CGFloat phase) {
    return 177.0 + sinf((x / width) * (CGFloat)(M_PI * 2.0) + phase) * 13.0;
}

static void SWCUpdate(void) {
    if (!SWCClock || !SWCDigitalEye || !SWCWave) return;
    NSDateComponents *c = [SWCUKCalendar() components:(NSCalendarUnitHour|NSCalendarUnitMinute|NSCalendarUnitSecond) fromDate:[NSDate date]];
    SWCSetLabel(SWCDigitalEye, [NSString stringWithFormat:@"%02ld:%02ld", (long)c.hour, (long)c.minute], 10.0, [UIColor colorWithRed:.98 green:.82 blue:.25 alpha:1]);
    CGFloat minute = ((CGFloat)c.minute + (CGFloat)c.second / 60.0) / 60.0;
    CGFloat hour = (((CGFloat)(c.hour % 12) + (CGFloat)c.minute / 60.0) / 12.0);
    CGFloat width = SWCClock.bounds.size.width;
    SWCHourMarker.position = CGPointMake(28.0 + hour * (width - 56.0), SWCY(28.0 + hour * (width - 56.0), width, 0));
    SWCMinuteMarker.position = CGPointMake(28.0 + minute * (width - 56.0), SWCY(28.0 + minute * (width - 56.0), width, 0));
    CGMutablePathRef path = CGPathCreateMutable();
    for (NSInteger i = 0; i <= 80; i++) { CGFloat x = width * ((CGFloat)i / 80.0); CGFloat y = SWCY(x, width, CACurrentMediaTime() * .8); if (i == 0) CGPathMoveToPoint(path, NULL, x, y); else CGPathAddLineToPoint(path, NULL, x, y); }
    SWCWave.path = path; CGPathRelease(path);
}

static CALayer *SWCMarker(UIColor *color, CGFloat size) {
    CALayer *marker = [CALayer layer]; marker.bounds = CGRectMake(0, 0, size, size); marker.cornerRadius = size / 2.0; marker.backgroundColor = color.CGColor; marker.borderWidth = 2; marker.borderColor = UIColor.blackColor.CGColor; marker.shadowColor = UIColor.blackColor.CGColor; marker.shadowOpacity = .7; marker.shadowRadius = 3; return marker;
}

static void SWCBuild(UIView *host) {
    CGFloat width = host.bounds.size.width;
    UIView *face = [[UIView alloc] initWithFrame:CGRectMake(0, 42, width, 250)]; face.tag = SWCViewTag; face.userInteractionEnabled = NO; face.layer.zPosition = 1000;
    CGFloat r = MIN(width * .31, 118.0); CGPoint center = CGPointMake(width / 2.0, 105.0);
    CALayer *earL = [CALayer layer]; earL.frame = CGRectMake(center.x-r*1.25, center.y-r*1.12, r*.75, r*.75); earL.backgroundColor = UIColor.blackColor.CGColor; earL.cornerRadius = r*.38; [face.layer addSublayer:earL];
    CALayer *earR = [CALayer layer]; earR.frame = CGRectMake(center.x+r*.50, center.y-r*1.12, r*.75, r*.75); earR.backgroundColor = UIColor.blackColor.CGColor; earR.cornerRadius = r*.38; [face.layer addSublayer:earR];
    CALayer *head = [CALayer layer]; head.frame = CGRectMake(center.x-r, center.y-r, r*2, r*2); head.backgroundColor = UIColor.blackColor.CGColor; head.cornerRadius = r; [face.layer addSublayer:head];
    CALayer *muzzle = [CALayer layer]; muzzle.frame = CGRectMake(center.x-r*.60, center.y-r*.02, r*1.20, r*.72); muzzle.backgroundColor = [UIColor colorWithWhite:.94 alpha:1].CGColor; muzzle.cornerRadius = r*.34; [face.layer addSublayer:muzzle];
    CALayer *eyeL = [CALayer layer]; eyeL.frame = CGRectMake(center.x-r*.53, center.y-r*.42, r*.27, r*.34); eyeL.backgroundColor = UIColor.whiteColor.CGColor; eyeL.cornerRadius = r*.12; [face.layer addSublayer:eyeL];
    CALayer *eyeR = [CALayer layer]; eyeR.frame = CGRectMake(center.x+r*.24, center.y-r*.42, r*.40, r*.34); eyeR.backgroundColor = [UIColor colorWithRed:.07 green:.09 blue:.08 alpha:1].CGColor; eyeR.cornerRadius = r*.08; eyeR.borderWidth = 2; eyeR.borderColor = [UIColor colorWithRed:.93 green:.75 blue:.25 alpha:1].CGColor; [face.layer addSublayer:eyeR];
    SWCDigitalEye = [[UILabel alloc] initWithFrame:eyeR.bounds]; SWCDigitalEye.textAlignment = NSTextAlignmentCenter; SWCDigitalEye.adjustsFontSizeToFitWidth = YES; [eyeR addSublayer:SWCDigitalEye.layer];
    CALayer *nose = [CALayer layer]; nose.frame = CGRectMake(center.x-r*.17, center.y+r*.03, r*.34, r*.22); nose.backgroundColor = [UIColor colorWithRed:.85 green:.12 blue:.10 alpha:1].CGColor; nose.cornerRadius = r*.11; [face.layer addSublayer:nose];
    SWCWave = [CAShapeLayer layer]; SWCWave.frame = CGRectMake(0, 0, width, 225); SWCWave.strokeColor = [UIColor colorWithRed:.96 green:.84 blue:.30 alpha:1].CGColor; SWCWave.fillColor = UIColor.clearColor.CGColor; SWCWave.lineWidth = 5; SWCWave.lineCap = kCALineCapRound; [face.layer addSublayer:SWCWave];
    SWCHourMarker = SWCMarker([UIColor colorWithRed:.90 green:.14 blue:.12 alpha:1], 18); SWCMinuteMarker = SWCMarker(UIColor.whiteColor, 13); [face.layer addSublayer:SWCHourMarker]; [face.layer addSublayer:SWCMinuteMarker];
    UILabel *caption = [[UILabel alloc] initWithFrame:CGRectMake(0, 218, width, 24)]; caption.text = @"STEAMBOAT TIME"; caption.textAlignment = NSTextAlignmentCenter; caption.font = [UIFont systemFontOfSize:9 weight:UIFontWeightBold]; caption.textColor = UIColor.whiteColor; [face addSubview:caption];
    [host addSubview:face]; SWCClock = face; SWCUpdate();
}

static void SWCRefresh(UIView *host) { if (MLCAuthVisible(host.window)) { MLCDisableCustomViews(host.window); return; }
    if (!host || !host.window || host.bounds.size.width < 1 || ![NSStringFromClass(host.class) isEqualToString:@"SBFLockScreenDateView"]) return;
    if (SWCPasscodeInView(host.window, 0)) { SWCRemove(); return; }
    UIView *face = [host viewWithTag:SWCViewTag]; if (![face isKindOfClass:UIView.class]) SWCBuild(host); else SWCClock = face;
    SWCClock.frame = CGRectMake(0, 42, host.bounds.size.width, 250); SWCClock.hidden = NO; [host bringSubviewToFront:SWCClock];
    for (UIView *child in host.subviews) if (child.tag != SWCViewTag) { child.alpha = 0; child.userInteractionEnabled = NO; }
    SWCUpdate();
}

%hook SBFLockScreenDateView
- (void)willMoveToWindow:(UIWindow *)window {
    if (!window) SWCRemove();
    %orig;
}
- (void)didMoveToWindow {
    %orig;
    dispatch_async(dispatch_get_main_queue(), ^{ SWCRefresh((UIView *)self); });
}
- (void)layoutSubviews {
    %orig;
    dispatch_async(dispatch_get_main_queue(), ^{ SWCRefresh((UIView *)self); });
}
%end

%ctor {
    SWCTimer = [NSTimer scheduledTimerWithTimeInterval:1.0 repeats:YES block:^(NSTimer *timer) { dispatch_async(dispatch_get_main_queue(), ^{ SWCUpdate(); }); }];
    NSLog(@"[SteamboatWaveClock] native wave clock loaded");
}

static __unused void MLCDisableAllCustomViews(void) { for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) if ([scene isKindOfClass:UIWindowScene.class]) for (UIWindow *w in ((UIWindowScene *)scene).windows) MLCDisableCustomViews(w); }
