#import <UIKit/UIKit.h>
static BOOL MLCAuthTree(UIView *v, NSInteger d) { if (!v || d > 30) return NO; NSString *n = NSStringFromClass(v.class).lowercaseString; if ([n containsString:@"passcode"] || [n containsString:@"pinentry"] || [n containsString:@"pinview"] || [n containsString:@"biometric"] || [n containsString:@"authentication"] || [n containsString:@"secureentry"] || [n containsString:@"authent"]) return YES; for (UIView *c in v.subviews) if (MLCAuthTree(c, d + 1)) return YES; return NO; }
static BOOL MLCAuthVisible(UIWindow *preferred) { if (MLCAuthTree(preferred, 0)) return YES; for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) if ([scene isKindOfClass:UIWindowScene.class]) for (UIWindow *w in ((UIWindowScene *)scene).windows) if (w != preferred && MLCAuthTree(w, 0)) return YES; return NO; }
static BOOL MLCIsCustomTag(NSInteger tag) { static NSInteger tags[] = {0x263601,0x42415548,0x424901,0x424C5550,0x42554242,0x43435501,0x444B01,0x465001,0x47524146,0x48574301,0x48574302,0x48574303,0x48574304,0x48574305,0x4C5101,0x4C535442,0x4C535443,0x4D454C54,0x4D484301,0x4E454F4E,0x4E5201,0x504701,0x505201,0x524101,0x524C01,0x53504C54,0x53544152,0x53554E53,0x53574301,0x544101,0x544D01,0x54595045,0x56415052,0x575001,0x575401,0xA370,0xBC1508,0xBC1509,0xFEE5}; NSUInteger count = sizeof(tags) / sizeof(tags[0]); for (NSUInteger i = 0; i < count; i++) if (tag == tags[i]) return YES; return NO; }
static __unused void MLCDisableAllCustomViews(void);
static void MLCDisableCustomViews(UIView *v) { if (!v) return; NSArray *children = [v.subviews copy]; for (UIView *c in children) { if (MLCIsCustomTag(c.tag)) { [c removeFromSuperview]; continue; } c.alpha = 1.0; c.userInteractionEnabled = YES; MLCDisableCustomViews(c); } }
#import <Foundation/Foundation.h>

static NSString *const FLDomain = @"com.manus.freshlock";
static NSString *const FLChangedNotification = @"com.manus.freshlock/preferences.changed";
static UILabel *FLWeatherLabel;
static NSTimer *FLTimer;
static BOOL FLBusy;

static id FLPreference(NSString *key, id fallback) {
    CFPropertyListRef value = CFPreferencesCopyAppValue((__bridge CFStringRef)key, (__bridge CFStringRef)FLDomain);
    if (!value) return fallback;
    id result = CFBridgingRelease(value);
    return result ?: fallback;
}

static BOOL FLEnabled(void) {
    id value = FLPreference(@"Enabled", @YES);
    return [value respondsToSelector:@selector(boolValue)] ? [value boolValue] : YES;
}

static NSString *FLString(NSString *key, NSString *fallback) {
    id value = FLPreference(key, fallback);
    return [value isKindOfClass:[NSString class]] && [value length] ? value : fallback;
}

static CGFloat FLNumber(NSString *key, CGFloat fallback) {
    id value = FLPreference(key, @(fallback));
    return [value respondsToSelector:@selector(doubleValue)] ? [value doubleValue] : fallback;
}

static void FLApplyStyle(UILabel *label, BOOL isTime) {
    label.textColor = [UIColor colorWithRed:0.00 green:0.82 blue:1.00 alpha:1.0];
    label.layer.shadowColor = [UIColor blackColor].CGColor;
    label.layer.shadowOpacity = 0.55;
    label.layer.shadowRadius = 2.0;
    label.layer.shadowOffset = CGSizeMake(0, 1);
    if (isTime) label.accessibilityIdentifier = @"FreshLockTime";
}

static void FLVisit(UIView *view, BOOL *foundTime, BOOL *foundDate) {
    if (![view isKindOfClass:[UIView class]]) return;
    if ([view isKindOfClass:[UILabel class]]) {
        UILabel *label = (UILabel *)view;
        CGFloat size = label.font.pointSize;
        NSString *text = label.text ?: @"";
        if (size >= 45.0 && label.bounds.size.width > 100.0) {
            FLApplyStyle(label, YES);
            *foundTime = YES;
        } else if (size >= 12.0 && size <= 35.0 && label.bounds.size.width > 80.0 && text.length > 0) {
            FLApplyStyle(label, NO);
            *foundDate = YES;
        }
    }
    for (UIView *child in view.subviews) FLVisit(child, foundTime, foundDate);
}

static NSArray *FLAllWindows(void) {
    NSMutableArray *windows = [NSMutableArray array];
    for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) {
        if (![scene isKindOfClass:[UIWindowScene class]]) continue;
        [windows addObjectsFromArray:((UIWindowScene *)scene).windows ?: @[]];
    }
    return windows;
}

static void FLUpdateLabel(NSString *text) {
    dispatch_async(dispatch_get_main_queue(), ^{
        if (!FLEnabled()) {
            [FLWeatherLabel removeFromSuperview];
            FLWeatherLabel = nil;
            return;
        }
        if (!FLWeatherLabel) {
            FLWeatherLabel = [[UILabel alloc] initWithFrame:CGRectZero];
            FLWeatherLabel.tag = 0xFEE5;
            FLWeatherLabel.textAlignment = NSTextAlignmentCenter;
            FLWeatherLabel.font = [UIFont systemFontOfSize:18.0 weight:UIFontWeightMedium];
            FLWeatherLabel.textColor = [UIColor whiteColor];
            FLWeatherLabel.shadowColor = [UIColor blackColor];
            FLWeatherLabel.shadowOffset = CGSizeMake(0, 1);
            FLWeatherLabel.numberOfLines = 1;
            FLWeatherLabel.userInteractionEnabled = NO;
        }
        UIWindow *bestWindow = nil;
        for (UIWindow *window in FLAllWindows()) {
            if (window.hidden || window.alpha < 0.01 || window.bounds.size.height < 500) continue;
            bestWindow = window;
            break;
        }
        if (!bestWindow) return;
        if (!FLWeatherLabel.superview) [bestWindow addSubview:FLWeatherLabel];
        CGFloat width = bestWindow.bounds.size.width;
        FLWeatherLabel.frame = CGRectMake(20.0, 345.0, width - 40.0, 28.0);
        FLWeatherLabel.text = text;
        [bestWindow bringSubviewToFront:FLWeatherLabel];
    });
}

static NSString *FLIcon(NSInteger code) {
    if (code == 0) return @"☀︎";
    if (code <= 3) return @"☁︎";
    if (code <= 48) return @"〰";
    if (code <= 67) return @"☂︎";
    if (code <= 77) return @"❄︎";
    if (code <= 82) return @"☂︎";
    return @"⚡︎";
}

static void FLFetchWeather(void) {
    if (FLBusy || !FLEnabled()) return;
    FLBusy = YES;
    NSString *city = FLString(@"City", @"London");
    NSString *lat = FLString(@"Latitude", @"51.5072");
    NSString *lon = FLString(@"Longitude", @"-0.1276");
    NSString *unit = FLString(@"Unit", @"C");
    NSString *tempUnit = [unit.uppercaseString isEqualToString:@"F"] ? @"fahrenheit" : @"celsius";
    NSString *urlString = [NSString stringWithFormat:@"https://api.open-meteo.com/v1/forecast?latitude=%@&longitude=%@&current_weather=true&temperature_unit=%@", lat, lon, tempUnit];
    NSURL *url = [NSURL URLWithString:urlString];
    if (!url) { FLBusy = NO; return; }
    [[[NSURLSession sharedSession] dataTaskWithURL:url completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
        FLBusy = NO;
        if (error || !data) return;
        NSDictionary *json = [NSJSONSerialization JSONObjectWithData:data options:0 error:nil];
        NSDictionary *weather = [json isKindOfClass:[NSDictionary class]] ? json[@"current_weather"] : nil;
        NSNumber *temperature = weather[@"temperature"];
        NSNumber *code = weather[@"weathercode"];
        if (!temperature || !code) return;
        NSString *display = [NSString stringWithFormat:@"%@  %.0f°%@  %@", FLIcon(code.integerValue), temperature.doubleValue, unit.uppercaseString, city];
        FLUpdateLabel(display);
    }] resume];
}

static void FLScanLockScreen(void) { if (MLCAuthVisible(nil)) { MLCDisableAllCustomViews(); return; }
    if (!FLEnabled()) return;
    BOOL foundTime = NO;
    BOOL foundDate = NO;
    for (UIWindow *window in FLAllWindows()) {
        if (!window.hidden && window.alpha > 0.01) FLVisit(window, &foundTime, &foundDate);
    }
    if (foundTime || foundDate) NSLog(@"[FreshLock] view scan active: time=%d date=%d", foundTime, foundDate);
}

static void FLPreferencesChanged(void) {
    [FLTimer invalidate];
    FLTimer = [NSTimer scheduledTimerWithTimeInterval:FLNumber(@"RefreshMinutes", 30.0) * 60.0 target:[NSBlockOperation blockOperationWithBlock:^{ FLFetchWeather(); FLScanLockScreen(); }] selector:@selector(main) userInfo:nil repeats:YES];
    FLFetchWeather();
}

%ctor {
    NSLog(@"[FreshLock] from-scratch widget loaded into SpringBoard");
    dispatch_async(dispatch_get_main_queue(), ^{
        [[NSNotificationCenter defaultCenter] addObserverForName:FLChangedNotification object:nil queue:[NSOperationQueue mainQueue] usingBlock:^(__unused NSNotification *note) {
            FLPreferencesChanged();
        }];
        FLPreferencesChanged();
        [NSTimer scheduledTimerWithTimeInterval:2.0 target:[NSBlockOperation blockOperationWithBlock:^{ FLScanLockScreen(); }] selector:@selector(main) userInfo:nil repeats:YES];
    });
}

static __unused void MLCDisableAllCustomViews(void) { for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) if ([scene isKindOfClass:UIWindowScene.class]) for (UIWindow *w in ((UIWindowScene *)scene).windows) MLCDisableCustomViews(w); }
