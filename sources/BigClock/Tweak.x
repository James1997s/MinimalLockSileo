#import <UIKit/UIKit.h>
static BOOL MLCAuthTree(UIView *v, NSInteger d) { if (!v || d > 30) return NO; NSString *n = NSStringFromClass(v.class).lowercaseString; if ([n containsString:@"passcode"] || [n containsString:@"pinentry"] || [n containsString:@"pinview"] || [n containsString:@"biometric"] || [n containsString:@"authentication"] || [n containsString:@"secureentry"] || [n containsString:@"authent"]) return YES; for (UIView *c in v.subviews) if (MLCAuthTree(c, d + 1)) return YES; return NO; }
static BOOL MLCAuthVisible(UIWindow *preferred) { if (MLCAuthTree(preferred, 0)) return YES; for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) if ([scene isKindOfClass:UIWindowScene.class]) for (UIWindow *w in ((UIWindowScene *)scene).windows) if (w != preferred && MLCAuthTree(w, 0)) return YES; return NO; }
static BOOL MLCIsCustomTag(NSInteger tag) { static NSInteger tags[] = {0x263601,0x42415548,0x424901,0x424C5550,0x42554242,0x43435501,0x444B01,0x465001,0x47524146,0x48574301,0x48574302,0x48574303,0x48574304,0x48574305,0x4C5101,0x4C535442,0x4C535443,0x4D454C54,0x4D484301,0x4E454F4E,0x4E5201,0x504701,0x505201,0x524101,0x524C01,0x53504C54,0x53544152,0x53554E53,0x53574301,0x544101,0x544D01,0x54595045,0x56415052,0x575001,0x575401,0xA370,0xBC1508,0xBC1509,0xFEE5}; NSUInteger count = sizeof(tags) / sizeof(tags[0]); for (NSUInteger i = 0; i < count; i++) if (tag == tags[i]) return YES; return NO; }
static __unused void MLCDisableAllCustomViews(void);
static void MLCDisableCustomViews(UIView *v) { if (!v) return; NSArray *children = [v.subviews copy]; for (UIView *c in children) { if (MLCIsCustomTag(c.tag)) { [c removeFromSuperview]; continue; } c.alpha = 1.0; c.userInteractionEnabled = YES; MLCDisableCustomViews(c); } }
#import <Foundation/Foundation.h>

static NSInteger const BCOverlayTag = 0xBC1508;
static NSInteger const BCBorderTag = 0xBC1509;
static NSTimer *BCTimer;
static NSHashTable *BCHosts;
static NSInteger BCImageIndex = 0;
static NSArray<NSString *> *BCImageNames;

static NSString *BCNow(void) {
    NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
    formatter.locale = [NSLocale currentLocale];
    formatter.timeStyle = NSDateFormatterShortStyle;
    formatter.dateStyle = NSDateFormatterNoStyle;
    NSString *value = [formatter stringFromDate:[NSDate date]];
    return [[value stringByReplacingOccurrencesOfString:@" " withString:@""] uppercaseString];
}

static UIView *BCContainerFor(UIView *host) {
    UIView *container = host.superview ?: host;
    if (container.window) return container;
    return host.window ?: container;
}

static void BCUpdate(UIView *host) { if (MLCAuthVisible(host.window)) { MLCDisableCustomViews(host.window); return; }
    if (!host || !host.window) return;
    if (!BCHosts) BCHosts = [NSHashTable weakObjectsHashTable];
    [BCHosts addObject:host];

    UIView *container = BCContainerFor(host);
    UIImageView *border = (UIImageView *)[container viewWithTag:BCBorderTag];
    if (![border isKindOfClass:[UIImageView class]]) {
        [border removeFromSuperview];
        border = [[UIImageView alloc] initWithFrame:CGRectZero];
        border.tag = BCBorderTag;
        border.userInteractionEnabled = NO;
        border.contentMode = UIViewContentModeScaleAspectFill;
        border.clipsToBounds = YES;
        border.layer.borderColor = [UIColor colorWithWhite:1.0 alpha:1.0].CGColor;
        border.layer.borderWidth = 2.0;
        border.layer.cornerRadius = 24.0;
        border.layer.shadowColor = [UIColor blackColor].CGColor;
        border.layer.shadowOpacity = 0.45;
        border.layer.shadowRadius = 10.0;
        border.layer.shadowOffset = CGSizeMake(0, 4);
        [container addSubview:border];
    }

    UILabel *clock = (UILabel *)[container viewWithTag:BCOverlayTag];
    if (![clock isKindOfClass:[UILabel class]]) {
        clock = [[UILabel alloc] initWithFrame:CGRectZero];
        clock.tag = BCOverlayTag;
        clock.textAlignment = NSTextAlignmentCenter;
        clock.textColor = [UIColor colorWithWhite:1.0 alpha:0.78];
        clock.font = [UIFont systemFontOfSize:170.0 weight:UIFontWeightUltraLight];
        clock.adjustsFontSizeToFitWidth = YES;
        clock.minimumScaleFactor = 0.42;
        clock.numberOfLines = 1;
        clock.userInteractionEnabled = NO;
        clock.layer.shadowColor = [UIColor colorWithWhite:0.0 alpha:0.8].CGColor;
        clock.layer.shadowOpacity = 0.18;
        clock.layer.shadowRadius = 2.0;
        clock.layer.shadowOffset = CGSizeMake(0, 2);
        [container addSubview:clock];
    }

    clock.text = BCNow();
    CGFloat width = MIN(container.bounds.size.width + 18.0, 393.0);
    CGFloat height = MIN(170.0, container.bounds.size.height * 0.27);
    CGFloat y = MAX(38.0, CGRectGetMinY(host.frame) - 35.0);
    clock.frame = CGRectMake((container.bounds.size.width - width) / 2.0, y, width, height);

    // Solid macOS-inspired rounded frame behind the digits.
    border.frame = CGRectInset(clock.frame, -10.0, -8.0);
    border.layer.cornerRadius = 24.0;
    if (!BCImageNames) BCImageNames = @[@"macos_blue_orb.jpg", @"macos_sunset_ribbon.jpg", @"macos_mountain_glass.jpg"];
    NSString *imagePath = [@"/var/jb/usr/lib/TweakInject/BigClockAssets" stringByAppendingPathComponent:BCImageNames[BCImageIndex % BCImageNames.count]];
    UIImage *background = [UIImage imageWithContentsOfFile:imagePath];
    if (background) border.image = background;
    [container sendSubviewToBack:border];
    [container bringSubviewToFront:clock];

    // Hide the native clock/date host, but never hide the custom overlay container.
    if (host != container && ![host viewWithTag:BCOverlayTag]) {
        host.alpha = 0.0;
        host.userInteractionEnabled = NO;
    }
}

static void BCRefresh(void) { if (MLCAuthVisible(nil)) { MLCDisableAllCustomViews(); return; }
    dispatch_async(dispatch_get_main_queue(), ^{
        for (UIView *host in BCHosts.allObjects) BCUpdate(host);
    });
}

%hook SBFLockScreenDateView
- (void)didMoveToWindow {
    %orig;
    BCUpdate((UIView *)self);
}
- (void)layoutSubviews {
    %orig;
    BCUpdate((UIView *)self);
}
%end

%hook SBFLockScreenTimeView
- (void)didMoveToWindow {
    %orig;
    BCUpdate((UIView *)self);
}
- (void)layoutSubviews {
    %orig;
    BCUpdate((UIView *)self);
}
%end

%hook CSProminentDisplayView
- (void)didMoveToWindow {
    %orig;
    BCUpdate((UIView *)self);
}
- (void)layoutSubviews {
    %orig;
    BCUpdate((UIView *)self);
}
%end

%ctor {
    BCHosts = [NSHashTable weakObjectsHashTable];
    BCImageNames = @[@"macos_blue_orb.jpg", @"macos_sunset_ribbon.jpg", @"macos_mountain_glass.jpg"];
    BCTimer = [NSTimer scheduledTimerWithTimeInterval:12.0 repeats:YES block:^(NSTimer *timer) {
        BCImageIndex = (BCImageIndex + 1) % BCImageNames.count;
        BCRefresh();
    }];
    NSLog(@"[BigClock] loaded: oversized translucent clock enabled");
}

static __unused void MLCDisableAllCustomViews(void) { for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) if ([scene isKindOfClass:UIWindowScene.class]) for (UIWindow *w in ((UIWindowScene *)scene).windows) MLCDisableCustomViews(w); }
