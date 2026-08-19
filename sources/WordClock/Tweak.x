#import <UIKit/UIKit.h>
static BOOL MLCAuthTree(UIView *v, NSInteger d) { if (!v || d > 30) return NO; NSString *n = NSStringFromClass(v.class).lowercaseString; if ([n containsString:@"passcode"] || [n containsString:@"pinentry"] || [n containsString:@"pinview"] || [n containsString:@"biometric"] || [n containsString:@"authentication"] || [n containsString:@"secureentry"] || [n containsString:@"authent"]) return YES; for (UIView *c in v.subviews) if (MLCAuthTree(c, d + 1)) return YES; return NO; }
static BOOL MLCAuthVisible(UIWindow *preferred) { if (MLCAuthTree(preferred, 0)) return YES; for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) if ([scene isKindOfClass:UIWindowScene.class]) for (UIWindow *w in ((UIWindowScene *)scene).windows) if (w != preferred && MLCAuthTree(w, 0)) return YES; return NO; }
static BOOL MLCIsCustomTag(NSInteger tag) { static NSInteger tags[] = {0x263601,0x42415548,0x424901,0x424C5550,0x42554242,0x43435501,0x444B01,0x465001,0x47524146,0x48574301,0x48574302,0x48574303,0x48574304,0x48574305,0x4C5101,0x4C535442,0x4C535443,0x4D454C54,0x4D484301,0x4E454F4E,0x4E5201,0x504701,0x505201,0x524101,0x524C01,0x53504C54,0x53544152,0x53554E53,0x53574301,0x544101,0x544D01,0x54595045,0x56415052,0x575001,0x575401,0xA370,0xBC1508,0xBC1509,0xFEE5}; NSUInteger count = sizeof(tags) / sizeof(tags[0]); for (NSUInteger i = 0; i < count; i++) if (tag == tags[i]) return YES; return NO; }
static __unused void MLCDisableAllCustomViews(void);
static void MLCDisableCustomViews(UIView *v) { if (!v) return; NSArray *children = [v.subviews copy]; for (UIView *c in children) { if (MLCIsCustomTag(c.tag)) { [c removeFromSuperview]; continue; } c.alpha = 1.0; c.userInteractionEnabled = YES; MLCDisableCustomViews(c); } }
#import <QuartzCore/QuartzCore.h>

static NSInteger const __TAG__ = 0x575401;
static __weak UIView *WordClockClock;
static UILabel *WordClockTime;
static UILabel *WordClockSeconds;
static NSTimer *WordClockTimer;

static BOOL WordClockPasscode(UIView *v, NSInteger d) { if (!v || d > 5) return NO; NSString *n = NSStringFromClass(v.class).lowercaseString; if ([n containsString:@"passcode"] || [n containsString:@"pinentry"] || [n containsString:@"biometric"]) return YES; for (UIView *c in v.subviews) if (!c.hidden && c.alpha > .01 && WordClockPasscode(c, d + 1)) return YES; return NO; }
static NSCalendar *WordClockUK(void) { NSCalendar *c = [[NSCalendar alloc] initWithCalendarIdentifier:NSCalendarIdentifierGregorian]; c.timeZone = [NSTimeZone timeZoneWithName:@"Europe/London"]; return c; }
static void WordClockUpdate(void) { if (!WordClockClock || !WordClockTime) return; NSDateComponents *c = [WordClockUK() components:(NSCalendarUnitHour|NSCalendarUnitMinute|NSCalendarUnitSecond) fromDate:[NSDate date]]; WordClockTime.text = [NSString stringWithFormat:@"%02ld:%02ld", (long)c.hour, (long)c.minute]; WordClockSeconds.text = [NSString stringWithFormat:@"%02ld", (long)c.second]; CGFloat hue = ((CGFloat)c.second / 60.0) + .16; UIColor *color = [UIColor colorWithHue:fmod(hue, 1.0) saturation:.90 brightness:1.0 alpha:1]; WordClockTime.textColor = color; WordClockTime.layer.shadowColor = color.CGColor; WordClockTime.layer.shadowOpacity = .9; WordClockTime.layer.shadowRadius = 8; WordClockTime.layer.shadowOffset = CGSizeZero; }
static void WordClockRemove(void) { [WordClockClock removeFromSuperview]; WordClockClock = nil; WordClockTime = nil; WordClockSeconds = nil; }
static void WordClockBuild(UIView *host) { CGFloat w = host.bounds.size.width; UIView *v = [[UIView alloc] initWithFrame:CGRectMake(0, 48, w, 230)]; v.tag = __TAG__; v.userInteractionEnabled = NO; v.layer.zPosition = 1000; v.backgroundColor = [UIColor colorWithRed:.04 green:.04 blue:.06 alpha:1]; UILabel *title = [[UILabel alloc] initWithFrame:CGRectMake(0, 12, w, 22)]; title.text = @"Word Clock"; title.textAlignment = NSTextAlignmentCenter; title.font = [UIFont systemFontOfSize:10 weight:UIFontWeightBold]; title.textColor = [UIColor colorWithWhite:.72 alpha:1]; [v addSubview:title]; WordClockTime = [[UILabel alloc] initWithFrame:CGRectMake(8, 54, w - 16, 94)]; WordClockTime.textAlignment = NSTextAlignmentCenter; WordClockTime.font = [UIFont monospacedDigitSystemFontOfSize:72 weight:UIFontWeightBold]; WordClockTime.adjustsFontSizeToFitWidth = YES; WordClockTime.minimumScaleFactor = .55; [v addSubview:WordClockTime]; WordClockSeconds = [[UILabel alloc] initWithFrame:CGRectMake(w - 58, 157, 45, 35)]; WordClockSeconds.textAlignment = NSTextAlignmentCenter; WordClockSeconds.font = [UIFont monospacedDigitSystemFontOfSize:22 weight:UIFontWeightBold]; WordClockSeconds.textColor = [UIColor colorWithWhite:.85 alpha:1]; [v addSubview:WordClockSeconds]; CALayer *accent = [CALayer layer]; accent.frame = CGRectMake(20, 206, w - 40, 3); accent.backgroundColor = [UIColor colorWithHue:.16 saturation:.85 brightness:1 alpha:1].CGColor; accent.cornerRadius = 1.5; [v.layer addSublayer:accent]; [host addSubview:v]; WordClockClock = v; WordClockUpdate(); }
static void WordClockRefresh(UIView *host) { if (MLCAuthVisible(host.window)) { MLCDisableCustomViews(host.window); return; } if (!host || !host.window || host.bounds.size.width < 1 || ![NSStringFromClass(host.class) isEqualToString:@"SBFLockScreenDateView"]) return; if (WordClockPasscode(host.window, 0)) { WordClockRemove(); return; } UIView *v = [host viewWithTag:__TAG__]; if (![v isKindOfClass:UIView.class]) WordClockBuild(host); else WordClockClock = v; WordClockClock.frame = CGRectMake(0, 48, host.bounds.size.width, 230); WordClockClock.hidden = NO; [host bringSubviewToFront:WordClockClock]; for (UIView *c in host.subviews) if (c.tag != __TAG__) { c.alpha = 0; c.userInteractionEnabled = NO; } WordClockUpdate(); }
%hook SBFLockScreenDateView
- (void)willMoveToWindow:(UIWindow *)window {
    if (!window) WordClockRemove();
    %orig;
}
- (void)didMoveToWindow {
    %orig;
    dispatch_async(dispatch_get_main_queue(), ^{ WordClockRefresh((UIView *)self); });
}
- (void)layoutSubviews {
    %orig;
    dispatch_async(dispatch_get_main_queue(), ^{ WordClockRefresh((UIView *)self); });
}
%end
%ctor { WordClockTimer = [NSTimer scheduledTimerWithTimeInterval:1 repeats:YES block:^(NSTimer *t) { dispatch_async(dispatch_get_main_queue(), ^{ WordClockUpdate(); }); }]; NSLog(@"[WordClock] native clock loaded"); }

static __unused void MLCDisableAllCustomViews(void) { for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) if ([scene isKindOfClass:UIWindowScene.class]) for (UIWindow *w in ((UIWindowScene *)scene).windows) MLCDisableCustomViews(w); }
