#import <UIKit/UIKit.h>
#import <QuartzCore/QuartzCore.h>

static BOOL MLCAuthTree(UIView *v, NSInteger d) {
    if (!v || d > 30) return NO;
    NSString *n = NSStringFromClass(v.class).lowercaseString;
    if ([n containsString:@"passcode"] || [n containsString:@"pinentry"] || [n containsString:@"pinview"] || [n containsString:@"biometric"] || [n containsString:@"authentication"] || [n containsString:@"secureentry"] || [n containsString:@"authent"]) return YES;
    for (UIView *c in v.subviews) if (MLCAuthTree(c, d + 1)) return YES;
    return NO;
}
static BOOL MLCAuthVisible(UIWindow *preferred) {
    if (MLCAuthTree(preferred, 0)) return YES;
    for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) {
        if ([scene isKindOfClass:UIWindowScene.class]) {
            for (UIWindow *w in ((UIWindowScene *)scene).windows) if (w != preferred && MLCAuthTree(w, 0)) return YES;
        }
    }
    return NO;
}

static NSInteger const TCTag = 0x544101;
static __weak UIView *TCPanel;
static UILabel *TCTime;
static UILabel *TCMode;
static UIImageView *TCPet;
static NSTimer *TCTimer;
static NSInteger TCFrame;

static NSCalendar *TCUKCalendar(void) {
    NSCalendar *calendar = [[NSCalendar alloc] initWithCalendarIdentifier:NSCalendarIdentifierGregorian];
    calendar.timeZone = [NSTimeZone timeZoneWithName:@"Europe/London"];
    return calendar;
}

static void TCRemove(void) {
    [TCPanel removeFromSuperview];
    TCPanel = nil; TCTime = nil; TCMode = nil; TCPet = nil;
}

static UILabel *TCLabel(CGRect frame, UIFont *font, UIColor *color, NSTextAlignment alignment) {
    UILabel *label = [[UILabel alloc] initWithFrame:frame];
    label.font = font; label.textColor = color; label.textAlignment = alignment;
    label.userInteractionEnabled = NO;
    return label;
}

static UIView *TCBar(CGRect frame, UIColor *color) {
    UIView *bar = [[UIView alloc] initWithFrame:frame];
    bar.backgroundColor = color; bar.layer.cornerRadius = 3; bar.userInteractionEnabled = NO;
    return bar;
}

static void TCUpdate(void) {
    if (!TCPanel || !TCTime) return;
    NSDateComponents *parts = [TCUKCalendar() components:(NSCalendarUnitHour|NSCalendarUnitMinute|NSCalendarUnitSecond) fromDate:[NSDate date]];
    TCTime.text = [NSString stringWithFormat:@"%02ld:%02ld", (long)parts.hour, (long)parts.minute];
    TCFrame = (TCFrame + 1) % 2;
    if (TCPet) {
        CGFloat y = TCFrame ? 0.5 : 0.0;
        TCPet.transform = CGAffineTransformMakeTranslation(0, y);
    }
    if (TCMode) TCMode.text = (parts.second % 2) ? @"IDLE / HAPPY" : @"IDLE / READY";
}

static void TCBuild(UIView *host) {
    CGFloat w = host.bounds.size.width;
    UIView *panel = [[UIView alloc] initWithFrame:CGRectMake(12, 304, w - 24, 230)];
    panel.tag = TCTag; panel.userInteractionEnabled = NO; panel.layer.zPosition = 1000;
    panel.backgroundColor = [UIColor colorWithRed:.035 green:.055 blue:.075 alpha:.97];
    panel.layer.cornerRadius = 18; panel.layer.borderWidth = 1.2;
    panel.layer.borderColor = [UIColor colorWithRed:.27 green:.82 blue:.70 alpha:.75].CGColor;
    panel.layer.shadowColor = UIColor.blackColor.CGColor; panel.layer.shadowOpacity = .42; panel.layer.shadowRadius = 12; panel.layer.shadowOffset = CGSizeMake(0, 6);

    UILabel *brand = TCLabel(CGRectMake(18, 12, w - 60, 16), [UIFont systemFontOfSize:10 weight:UIFontWeightBold], [UIColor colorWithRed:.48 green:1 blue:.82 alpha:1], NSTextAlignmentLeft);
    brand.text = @"TAMA-01  /  VIRTUAL PET"; [panel addSubview:brand];
    UILabel *dot = TCLabel(CGRectMake(w - 56, 12, 30, 16), [UIFont monospacedDigitSystemFontOfSize:9 weight:UIFontWeightBold], [UIColor colorWithRed:1 green:.76 blue:.28 alpha:1], NSTextAlignmentRight);
    dot.text = @"LIVE"; [panel addSubview:dot];

    UIView *screen = [[UIView alloc] initWithFrame:CGRectMake(18, 36, w - 60, 108)];
    screen.backgroundColor = [UIColor colorWithRed:.08 green:.18 blue:.17 alpha:1]; screen.layer.cornerRadius = 12;
    screen.layer.borderWidth = 1; screen.layer.borderColor = [UIColor colorWithRed:.25 green:.75 blue:.62 alpha:.45].CGColor; [panel addSubview:screen];
    for (NSInteger i = 0; i < 7; i++) {
        UIView *line = [[UIView alloc] initWithFrame:CGRectMake(8, 12 + i * 14, screen.bounds.size.width - 16, 1)];
        line.backgroundColor = [UIColor colorWithWhite:1 alpha:.035]; [screen addSubview:line];
    }
    UIImage *petImage = [UIImage imageWithContentsOfFile:@"/var/jb/usr/lib/TweakInject/TamagotchiClockAssets/pet_sprite.png"];
    TCPet = [[UIImageView alloc] initWithImage:petImage]; TCPet.frame = CGRectMake((screen.bounds.size.width - 72) / 2, 20, 72, 72); TCPet.contentMode = UIViewContentModeScaleAspectFit; TCPet.layer.magnificationFilter = kCAFilterNearest; [screen addSubview:TCPet];
    UILabel *petName = TCLabel(CGRectMake(10, 86, screen.bounds.size.width - 20, 16), [UIFont systemFontOfSize:8 weight:UIFontWeightSemibold], [UIColor colorWithRed:.55 green:1 blue:.78 alpha:.82], NSTextAlignmentCenter); petName.text = @"PIXEL PET // ONLINE"; [screen addSubview:petName];

    TCTime = TCLabel(CGRectMake(20, 149, 138, 48), [UIFont monospacedDigitSystemFontOfSize:38 weight:UIFontWeightBold], UIColor.whiteColor, NSTextAlignmentLeft); TCTime.adjustsFontSizeToFitWidth = YES; [panel addSubview:TCTime];
    TCMode = TCLabel(CGRectMake(165, 153, w - 205, 18), [UIFont monospacedDigitSystemFontOfSize:9 weight:UIFontWeightBold], [UIColor colorWithRed:.55 green:1 blue:.78 alpha:1], NSTextAlignmentRight); [panel addSubview:TCMode];
    UILabel *location = TCLabel(CGRectMake(165, 174, w - 205, 18), [UIFont systemFontOfSize:8 weight:UIFontWeightMedium], [UIColor colorWithWhite:.62 alpha:1], NSTextAlignmentRight); location.text = @"EUROPE/LONDON"; [panel addSubview:location];

    NSArray *names = @[@"HUNGER", @"MOOD", @"ENERGY"];
    NSArray *colors = @[[UIColor colorWithRed:1 green:.45 blue:.28 alpha:1], [UIColor colorWithRed:.98 green:.78 blue:.24 alpha:1], [UIColor colorWithRed:.35 green:.82 blue:1 alpha:1]];
    for (NSInteger i = 0; i < 3; i++) {
        CGFloat y = 202 + i * 8;
        UILabel *name = TCLabel(CGRectMake(20, y, 45, 7), [UIFont monospacedDigitSystemFontOfSize:6 weight:UIFontWeightBold], [UIColor colorWithWhite:.58 alpha:1], NSTextAlignmentLeft); name.text = names[i]; [panel addSubview:name];
        UIView *track = TCBar(CGRectMake(68, y + 1, w - 105, 5), [UIColor colorWithWhite:1 alpha:.10]); [panel addSubview:track];
        UIView *fill = TCBar(CGRectMake(68, y + 1, (w - 105) * (0.74 - i * .11), 5), colors[i]); [panel addSubview:fill];
    }
    [host addSubview:panel]; TCPanel = panel; TCUpdate();
}

static void TCRefresh(UIView *host) {
    if (!host || !host.window || host.bounds.size.width < 1 || ![NSStringFromClass(host.class) isEqualToString:@"SBFLockScreenDateView"]) return;
    if (MLCAuthVisible(host.window)) { TCRemove(); return; }
    UIView *view = [host viewWithTag:TCTag]; if (![view isKindOfClass:UIView.class]) TCBuild(host); else TCPanel = view;
    TCPanel.frame = CGRectMake(12, 304, host.bounds.size.width - 24, 230); TCPanel.hidden = NO; [host bringSubviewToFront:TCPanel];
    for (UIView *child in host.subviews) if (child.tag != TCTag) { child.alpha = 0; child.userInteractionEnabled = NO; }
    TCUpdate();
}

%hook SBFLockScreenDateView
- (void)willMoveToWindow:(UIWindow *)window {
    if (!window) TCRemove();
    %orig;
}
- (void)didMoveToWindow {
    %orig;
    dispatch_async(dispatch_get_main_queue(), ^{ TCRefresh((UIView *)self); });
}
- (void)layoutSubviews {
    %orig;
    dispatch_async(dispatch_get_main_queue(), ^{ TCRefresh((UIView *)self); });
}
%end

%ctor {
    TCTimer = [NSTimer scheduledTimerWithTimeInterval:1 repeats:YES block:^(NSTimer *timer) { dispatch_async(dispatch_get_main_queue(), ^{ TCUpdate(); }); }];
    NSLog(@"[TamagotchiClock] professional native CC0 sprite panel loaded");
}
