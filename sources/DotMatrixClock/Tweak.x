#import <UIKit/UIKit.h>
static BOOL MLCAuthTree(UIView *v, NSInteger d) { if (!v || d > 30) return NO; NSString *n = NSStringFromClass(v.class).lowercaseString; if ([n containsString:@"passcode"] || [n containsString:@"pinentry"] || [n containsString:@"pinview"] || [n containsString:@"biometric"] || [n containsString:@"authentication"] || [n containsString:@"secureentry"] || [n containsString:@"authent"]) return YES; for (UIView *c in v.subviews) if (MLCAuthTree(c, d + 1)) return YES; return NO; }
static BOOL MLCAuthVisible(UIWindow *preferred) { if (MLCAuthTree(preferred, 0)) return YES; for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) if ([scene isKindOfClass:UIWindowScene.class]) for (UIWindow *w in ((UIWindowScene *)scene).windows) if (w != preferred && MLCAuthTree(w, 0)) return YES; return NO; }
static BOOL MLCIsCustomTag(NSInteger tag) { static NSInteger tags[] = {0x263601,0x42415548,0x424901,0x424C5550,0x42554242,0x43435501,0x444B01,0x465001,0x47524146,0x48574301,0x48574302,0x48574303,0x48574304,0x48574305,0x4C5101,0x4C535442,0x4C535443,0x4D454C54,0x4D484301,0x4E454F4E,0x4E5201,0x504701,0x505201,0x524101,0x524C01,0x53504C54,0x53544152,0x53554E53,0x53574301,0x544101,0x544D01,0x54595045,0x56415052,0x575001,0x575401,0xA370,0xBC1508,0xBC1509,0xFEE5}; NSUInteger count = sizeof(tags) / sizeof(tags[0]); for (NSUInteger i = 0; i < count; i++) if (tag == tags[i]) return YES; return NO; }
static __unused void MLCDisableAllCustomViews(void);
static void MLCDisableCustomViews(UIView *v) { if (!v) return; NSArray *children = [v.subviews copy]; for (UIView *c in children) { if (MLCIsCustomTag(c.tag)) { [c removeFromSuperview]; continue; } c.alpha = 1.0; c.userInteractionEnabled = YES; MLCDisableCustomViews(c); } }
#import <QuartzCore/QuartzCore.h>

static NSInteger const __TAG__ = 0x444B01;
static __weak UIView *DotMatrixClockClock;
static UILabel *DotMatrixClockTime;
static UILabel *DotMatrixClockSeconds;
static NSTimer *DotMatrixClockTimer;

static BOOL DotMatrixClockPasscode(UIView *v, NSInteger d) { if (!v || d > 5) return NO; NSString *n = NSStringFromClass(v.class).lowercaseString; if ([n containsString:@"passcode"] || [n containsString:@"pinentry"] || [n containsString:@"biometric"]) return YES; for (UIView *c in v.subviews) if (!c.hidden && c.alpha > .01 && DotMatrixClockPasscode(c, d + 1)) return YES; return NO; }
static NSCalendar *DotMatrixClockUK(void) { NSCalendar *c = [[NSCalendar alloc] initWithCalendarIdentifier:NSCalendarIdentifierGregorian]; c.timeZone = [NSTimeZone timeZoneWithName:@"Europe/London"]; return c; }
static void DotMatrixClockUpdate(void) { if (!DotMatrixClockClock || !DotMatrixClockTime) return; NSDateComponents *c = [DotMatrixClockUK() components:(NSCalendarUnitHour|NSCalendarUnitMinute|NSCalendarUnitSecond) fromDate:[NSDate date]]; DotMatrixClockTime.text = [NSString stringWithFormat:@"%02ld:%02ld", (long)c.hour, (long)c.minute]; DotMatrixClockSeconds.text = [NSString stringWithFormat:@"%02ld", (long)c.second]; CGFloat hue = ((CGFloat)c.second / 60.0) + .72; UIColor *color = [UIColor colorWithHue:fmod(hue, 1.0) saturation:.90 brightness:1.0 alpha:1]; DotMatrixClockTime.textColor = color; DotMatrixClockTime.layer.shadowColor = color.CGColor; DotMatrixClockTime.layer.shadowOpacity = .9; DotMatrixClockTime.layer.shadowRadius = 8; DotMatrixClockTime.layer.shadowOffset = CGSizeZero; }
static void DotMatrixClockRemove(void) { [DotMatrixClockClock removeFromSuperview]; DotMatrixClockClock = nil; DotMatrixClockTime = nil; DotMatrixClockSeconds = nil; }
static void DotMatrixClockBuild(UIView *host) { CGFloat w = host.bounds.size.width; UIView *v = [[UIView alloc] initWithFrame:CGRectMake(0, 48, w, 230)]; v.tag = __TAG__; v.userInteractionEnabled = NO; v.layer.zPosition = 1000; v.backgroundColor = [UIColor colorWithRed:.02 green:.02 blue:.02 alpha:1]; UILabel *title = [[UILabel alloc] initWithFrame:CGRectMake(0, 12, w, 22)]; title.text = @"Dot Matrix Clock"; title.textAlignment = NSTextAlignmentCenter; title.font = [UIFont systemFontOfSize:10 weight:UIFontWeightBold]; title.textColor = [UIColor colorWithWhite:.72 alpha:1]; [v addSubview:title]; DotMatrixClockTime = [[UILabel alloc] initWithFrame:CGRectMake(8, 54, w - 16, 94)]; DotMatrixClockTime.textAlignment = NSTextAlignmentCenter; DotMatrixClockTime.font = [UIFont monospacedDigitSystemFontOfSize:72 weight:UIFontWeightBold]; DotMatrixClockTime.adjustsFontSizeToFitWidth = YES; DotMatrixClockTime.minimumScaleFactor = .55; [v addSubview:DotMatrixClockTime]; DotMatrixClockSeconds = [[UILabel alloc] initWithFrame:CGRectMake(w - 58, 157, 45, 35)]; DotMatrixClockSeconds.textAlignment = NSTextAlignmentCenter; DotMatrixClockSeconds.font = [UIFont monospacedDigitSystemFontOfSize:22 weight:UIFontWeightBold]; DotMatrixClockSeconds.textColor = [UIColor colorWithWhite:.85 alpha:1]; [v addSubview:DotMatrixClockSeconds]; CALayer *accent = [CALayer layer]; accent.frame = CGRectMake(20, 206, w - 40, 3); accent.backgroundColor = [UIColor colorWithHue:.72 saturation:.85 brightness:1 alpha:1].CGColor; accent.cornerRadius = 1.5; [v.layer addSublayer:accent]; [host addSubview:v]; DotMatrixClockClock = v; DotMatrixClockUpdate(); }
static void DotMatrixClockRefresh(UIView *host) { if (MLCAuthVisible(host.window)) { MLCDisableCustomViews(host.window); return; } if (!host || !host.window || host.bounds.size.width < 1 || ![NSStringFromClass(host.class) isEqualToString:@"SBFLockScreenDateView"]) return; if (DotMatrixClockPasscode(host.window, 0)) { DotMatrixClockRemove(); return; } UIView *v = [host viewWithTag:__TAG__]; if (![v isKindOfClass:UIView.class]) DotMatrixClockBuild(host); else DotMatrixClockClock = v; DotMatrixClockClock.frame = CGRectMake(0, 48, host.bounds.size.width, 230); DotMatrixClockClock.hidden = NO; [host bringSubviewToFront:DotMatrixClockClock]; for (UIView *c in host.subviews) if (c.tag != __TAG__) { c.alpha = 0; c.userInteractionEnabled = NO; } DotMatrixClockUpdate(); }
%hook SBFLockScreenDateView
- (void)willMoveToWindow:(UIWindow *)window {
    if (!window) DotMatrixClockRemove();
    %orig;
}
- (void)didMoveToWindow {
    %orig;
    dispatch_async(dispatch_get_main_queue(), ^{ DotMatrixClockRefresh((UIView *)self); });
}
- (void)layoutSubviews {
    %orig;
    dispatch_async(dispatch_get_main_queue(), ^{ DotMatrixClockRefresh((UIView *)self); });
}
%end
%ctor { DotMatrixClockTimer = [NSTimer scheduledTimerWithTimeInterval:1 repeats:YES block:^(NSTimer *t) { dispatch_async(dispatch_get_main_queue(), ^{ DotMatrixClockUpdate(); }); }]; NSLog(@"[DotMatrixClock] native clock loaded"); }

static __unused void MLCDisableAllCustomViews(void) { for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) if ([scene isKindOfClass:UIWindowScene.class]) for (UIWindow *w in ((UIWindowScene *)scene).windows) MLCDisableCustomViews(w); }
