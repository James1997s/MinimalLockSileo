#import <UIKit/UIKit.h>
static BOOL MLCAuthTree(UIView *v, NSInteger d) { if (!v || d > 30) return NO; NSString *n = NSStringFromClass(v.class).lowercaseString; if ([n containsString:@"passcode"] || [n containsString:@"pinentry"] || [n containsString:@"pinview"] || [n containsString:@"biometric"] || [n containsString:@"authentication"] || [n containsString:@"secureentry"] || [n containsString:@"authent"]) return YES; for (UIView *c in v.subviews) if (MLCAuthTree(c, d + 1)) return YES; return NO; }
static BOOL MLCAuthVisible(UIWindow *preferred) { if (MLCAuthTree(preferred, 0)) return YES; for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) if ([scene isKindOfClass:UIWindowScene.class]) for (UIWindow *w in ((UIWindowScene *)scene).windows) if (w != preferred && MLCAuthTree(w, 0)) return YES; return NO; }
static BOOL MLCIsCustomTag(NSInteger tag) { static NSInteger tags[] = {0x263601,0x42415548,0x424901,0x424C5550,0x42554242,0x43435501,0x444B01,0x465001,0x47524146,0x48574301,0x48574302,0x48574303,0x48574304,0x48574305,0x4C5101,0x4C535442,0x4C535443,0x4D454C54,0x4D484301,0x4E454F4E,0x4E5201,0x504701,0x505201,0x524101,0x524C01,0x53504C54,0x53544152,0x53554E53,0x53574301,0x544101,0x544D01,0x54595045,0x56415052,0x575001,0x575401,0xA370,0xBC1508,0xBC1509,0xFEE5}; NSUInteger count = sizeof(tags) / sizeof(tags[0]); for (NSUInteger i = 0; i < count; i++) if (tag == tags[i]) return YES; return NO; }
static __unused void MLCDisableAllCustomViews(void);
static void MLCDisableCustomViews(UIView *v) { if (!v) return; NSArray *children = [v.subviews copy]; for (UIView *c in children) { if (MLCIsCustomTag(c.tag)) { [c removeFromSuperview]; continue; } c.alpha = 1.0; c.userInteractionEnabled = YES; MLCDisableCustomViews(c); } }
#import <QuartzCore/QuartzCore.h>

static NSInteger const WPTag = 0x575001;
static __weak UIView *WPPanel;
static UILabel *WPTemp;
static UILabel *WPCondition;
static UILabel *WPLocation;
static UILabel *WPUpdated;
static NSTimer *WPRefreshTimer;
static NSTimeInterval WPLastFetch = 0;

static BOOL WPPasscode(UIView *v, NSInteger depth) {
    if (!v || depth > 5) return NO;
    NSString *name = NSStringFromClass(v.class).lowercaseString;
    if ([name containsString:@"passcode"] || [name containsString:@"pinentry"] || [name containsString:@"biometric"]) return YES;
    for (UIView *child in v.subviews) if (!child.hidden && child.alpha > .01 && WPPasscode(child, depth + 1)) return YES;
    return NO;
}

static NSString *WPConditionForCode(NSInteger code) {
    if (code == 0) return @"Clear sky";
    if (code <= 3) return @"Partly cloudy";
    if (code <= 48) return @"Foggy";
    if (code <= 57) return @"Drizzle";
    if (code <= 67) return @"Rain";
    if (code <= 77) return @"Snow";
    if (code <= 82) return @"Showers";
    if (code <= 86) return @"Snow showers";
    return @"Thunderstorm";
}

static void WPApplyCached(void) {
    NSDictionary *cached = [[NSUserDefaults standardUserDefaults] objectForKey:@"WeatherPanelCache"];
    if (![cached isKindOfClass:NSDictionary.class]) return;
    NSNumber *temperature = cached[@"temperature"];
    NSNumber *code = cached[@"code"];
    NSString *updated = cached[@"updated"];
    if (temperature) WPTemp.text = [NSString stringWithFormat:@"%.1f°", temperature.doubleValue];
    if (code) WPCondition.text = WPConditionForCode(code.integerValue);
    if (updated.length) WPUpdated.text = [NSString stringWithFormat:@"Updated %@", updated];
}

static void WPFetch(void) {
    if (WPLastFetch > 0 && NSDate.date.timeIntervalSince1970 - WPLastFetch < 1800) return;
    WPLastFetch = NSDate.date.timeIntervalSince1970;
    NSURL *url = [NSURL URLWithString:@"https://api.open-meteo.com/v1/forecast?latitude=52.585177&longitude=-1.986343&current=temperature_2m,weather_code&temperature_unit=celsius&timezone=Europe%2FLondon"];
    NSURLSessionDataTask *task = [[NSURLSession sharedSession] dataTaskWithURL:url completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
        if (!data || error) return;
        NSDictionary *json = [NSJSONSerialization JSONObjectWithData:data options:0 error:nil];
        NSDictionary *current = json[@"current"];
        if (![current isKindOfClass:NSDictionary.class]) return;
        NSNumber *temperature = current[@"temperature_2m"];
        NSNumber *code = current[@"weather_code"];
        NSString *time = current[@"time"];
        if (!temperature || !code) return;
        NSDictionary *cache = @{ @"temperature": temperature, @"code": code, @"updated": time ?: @"now" };
        [[NSUserDefaults standardUserDefaults] setObject:cache forKey:@"WeatherPanelCache"];
        dispatch_async(dispatch_get_main_queue(), ^{ WPApplyCached(); });
    }];
    [task resume];
}

static void WPRemove(void) {
    [WPPanel removeFromSuperview];
    WPPanel = nil; WPTemp = nil; WPCondition = nil; WPLocation = nil; WPUpdated = nil;
}

static void WPBuild(UIView *host) {
    CGFloat width = host.bounds.size.width;
    UIView *panel = [[UIView alloc] initWithFrame:CGRectMake(0, 292, width, 92)];
    panel.tag = WPTag;
    panel.userInteractionEnabled = NO;
    panel.layer.zPosition = 1000;
    panel.backgroundColor = [UIColor colorWithWhite:.02 alpha:.82];
    panel.layer.cornerRadius = 16;
    panel.layer.borderWidth = 1;
    panel.layer.borderColor = [UIColor colorWithWhite:1 alpha:.16].CGColor;
    WPLocation = [[UILabel alloc] initWithFrame:CGRectMake(18, 10, width - 36, 18)];
    WPLocation.text = @"WS2 9LB  •  WALSALL";
    WPLocation.font = [UIFont systemFontOfSize:10 weight:UIFontWeightSemibold];
    WPLocation.textColor = [UIColor colorWithWhite:.72 alpha:1];
    [panel addSubview:WPLocation];
    WPTemp = [[UILabel alloc] initWithFrame:CGRectMake(16, 27, 120, 48)];
    WPTemp.font = [UIFont systemFontOfSize:38 weight:UIFontWeightLight];
    WPTemp.textColor = UIColor.whiteColor;
    [panel addSubview:WPTemp];
    WPCondition = [[UILabel alloc] initWithFrame:CGRectMake(140, 33, width - 156, 25)];
    WPCondition.font = [UIFont systemFontOfSize:15 weight:UIFontWeightMedium];
    WPCondition.textColor = [UIColor colorWithRed:.62 green:.86 blue:1 alpha:1];
    [panel addSubview:WPCondition];
    WPUpdated = [[UILabel alloc] initWithFrame:CGRectMake(140, 57, width - 156, 18)];
    WPUpdated.font = [UIFont systemFontOfSize:9 weight:UIFontWeightRegular];
    WPUpdated.textColor = [UIColor colorWithWhite:.58 alpha:1];
    [panel addSubview:WPUpdated];
    [host addSubview:panel];
    WPPanel = panel;
    WPApplyCached();
    WPFetch();
}

static void WPRefresh(UIView *host) { if (MLCAuthVisible(host.window)) { MLCDisableCustomViews(host.window); return; }
    if (!host || !host.window || host.bounds.size.width < 1 || ![NSStringFromClass(host.class) isEqualToString:@"SBFLockScreenDateView"]) return;
    if (WPPasscode(host.window, 0)) { WPRemove(); return; }
    UIView *panel = [host viewWithTag:WPTag];
    if (![panel isKindOfClass:UIView.class]) WPBuild(host); else WPPanel = panel;
    WPPanel.frame = CGRectMake(0, 292, host.bounds.size.width, 92);
    WPPanel.hidden = NO;
    [host bringSubviewToFront:WPPanel];
    for (UIView *child in host.subviews) if (child.tag != WPTag) { child.alpha = 0; child.userInteractionEnabled = NO; }
}

%hook SBFLockScreenDateView
- (void)willMoveToWindow:(UIWindow *)window {
    if (!window) WPRemove();
    %orig;
}
- (void)didMoveToWindow {
    %orig;
    dispatch_async(dispatch_get_main_queue(), ^{ WPRefresh((UIView *)self); });
}
- (void)layoutSubviews {
    %orig;
    dispatch_async(dispatch_get_main_queue(), ^{ WPRefresh((UIView *)self); });
}
%end

%ctor {
    WPRefreshTimer = [NSTimer scheduledTimerWithTimeInterval:1800 repeats:YES block:^(NSTimer *timer) { dispatch_async(dispatch_get_main_queue(), ^{ WPFetch(); }); }];
    NSLog(@"[WeatherPanel] native cached Walsall weather panel loaded");
}

static __unused void MLCDisableAllCustomViews(void) { for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) if ([scene isKindOfClass:UIWindowScene.class]) for (UIWindow *w in ((UIWindowScene *)scene).windows) MLCDisableCustomViews(w); }
