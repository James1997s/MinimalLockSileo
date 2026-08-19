#import <UIKit/UIKit.h>
#import <QuartzCore/QuartzCore.h>

static NSInteger const BeeTag = 0xBEE701;
static __weak UIView *BeePanel;
static UILabel *BeeNote;
static UITextField *BeeEditor;
static NSTimer *BeeTimer;

@interface BeeEditDelegate : NSObject <UITextFieldDelegate>
@end
static BeeEditDelegate *BeeDelegate;

@implementation BeeEditDelegate
- (BOOL)textFieldShouldReturn:(UITextField *)textField { [textField resignFirstResponder]; return YES; }
- (void)textFieldDidEndEditing:(UITextField *)textField {
    NSUserDefaults *defaults = [[NSUserDefaults alloc] initWithSuiteName:@"com.manus.beenotepad"];
    NSString *value = [textField.text stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    [defaults setObject:(value.length ? value : @"TODAY: MAKE SOMETHING SWEET") forKey:@"BeeNotepadNote"];
    [defaults synchronize];
    [textField removeFromSuperview];
    BeeEditor = nil;
    BeeNote.hidden = NO;
    BeeNote.text = value.length ? value : @"TODAY: MAKE SOMETHING SWEET";
}
@end

static BOOL BeeAuthTree(UIView *v, NSInteger depth) {
    if (!v || depth > 30) return NO;
    NSString *name = NSStringFromClass(v.class).lowercaseString;
    if ([name containsString:@"passcode"] || [name containsString:@"pinentry"] || [name containsString:@"pinview"] || [name containsString:@"biometric"] || [name containsString:@"authentication"] || [name containsString:@"secureentry"] || [name containsString:@"authent"]) return YES;
    for (UIView *child in v.subviews) if (BeeAuthTree(child, depth + 1)) return YES;
    return NO;
}

static BOOL BeeAuthVisible(UIWindow *preferred) {
    if (BeeAuthTree(preferred, 0)) return YES;
    for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) {
        if ([scene isKindOfClass:UIWindowScene.class]) {
            for (UIWindow *window in ((UIWindowScene *)scene).windows) if (window != preferred && BeeAuthTree(window, 0)) return YES;
        }
    }
    return NO;
}

static void BeeRemove(void) {
    [BeeEditor resignFirstResponder];
    [BeePanel removeFromSuperview];
    BeePanel = nil; BeeNote = nil; BeeEditor = nil;
}

static void BeeBeginEdit(void) {
    if (!BeePanel || BeeAuthVisible(BeePanel.window) || BeeEditor) return;
    NSUserDefaults *defaults = [[NSUserDefaults alloc] initWithSuiteName:@"com.manus.beenotepad"];
    BeeEditor = [[UITextField alloc] initWithFrame:CGRectMake(58, 19, BeePanel.bounds.size.width - 76, 28)];
    BeeEditor.backgroundColor = [UIColor colorWithWhite:1 alpha:.10];
    BeeEditor.textColor = UIColor.whiteColor;
    BeeEditor.tintColor = [UIColor colorWithRed:1 green:.78 blue:.22 alpha:1];
    BeeEditor.font = [UIFont systemFontOfSize:12 weight:UIFontWeightSemibold];
    BeeEditor.text = [defaults stringForKey:@"BeeNotepadNote"] ?: @"TODAY: MAKE SOMETHING SWEET";
    BeeEditor.placeholder = @"Type your note";
    BeeEditor.returnKeyType = UIReturnKeyDone;
    BeeEditor.delegate = BeeDelegate;
    BeeEditor.layer.cornerRadius = 5;
    BeeEditor.leftView = [[UIView alloc] initWithFrame:CGRectMake(0,0,6,1)];
    BeeEditor.leftViewMode = UITextFieldViewModeAlways;
    BeeNote.hidden = YES;
    [BeePanel addSubview:BeeEditor];
    [BeeEditor becomeFirstResponder];
}

@interface BeeTapTarget : NSObject
@end
@implementation BeeTapTarget
- (void)tap { BeeBeginEdit(); }
@end
static BeeTapTarget *BeeTap;


static CALayer *BeePixel(CGRect frame, UIColor *color) {
    CALayer *layer = [CALayer layer]; layer.frame = frame; layer.backgroundColor = color.CGColor; return layer;
}

static CALayer *BeeIcon(void) {
    CALayer *bee = [CALayer layer]; bee.frame = CGRectMake(0, 0, 44, 34);
    UIColor *yellow = [UIColor colorWithRed:1 green:.72 blue:.12 alpha:1];
    UIColor *dark = [UIColor colorWithRed:.08 green:.07 blue:.05 alpha:1];
    [bee addSublayer:BeePixel(CGRectMake(10, 8, 24, 18), yellow)];
    [bee addSublayer:BeePixel(CGRectMake(14, 4, 16, 4), dark)];
    [bee addSublayer:BeePixel(CGRectMake(14, 22, 16, 4), dark)];
    [bee addSublayer:BeePixel(CGRectMake(18, 12, 4, 4), dark)];
    [bee addSublayer:BeePixel(CGRectMake(30, 12, 4, 4), dark)];
    [bee addSublayer:BeePixel(CGRectMake(4, 2, 10, 8), [UIColor colorWithWhite:1 alpha:.72])];
    [bee addSublayer:BeePixel(CGRectMake(30, 2, 10, 8), [UIColor colorWithWhite:1 alpha:.72])];
    [bee addSublayer:BeePixel(CGRectMake(34, 14, 8, 3), dark)];
    [bee addSublayer:BeePixel(CGRectMake(8, 26, 4, 5), dark)];
    [bee addSublayer:BeePixel(CGRectMake(32, 26, 4, 5), dark)];
    return bee;
}

static void BeeUpdate(void) {
    if (!BeePanel || !BeeNote) return;
    NSUserDefaults *defaults = [[NSUserDefaults alloc] initWithSuiteName:@"com.manus.beenotepad"];
    NSString *note = [defaults stringForKey:@"BeeNotepadNote"];
    BeeNote.text = note.length ? note : @"TODAY: MAKE SOMETHING SWEET";
    CALayer *bee = [BeePanel.layer.sublayers filteredArrayUsingPredicate:[NSPredicate predicateWithBlock:^BOOL(CALayer *obj, NSDictionary *bindings) { return obj.name.length > 0 && [obj.name isEqualToString:@"BeeAnimated"]; }]].firstObject;
    if (bee) {
        CGFloat phase = fmod(CACurrentMediaTime(), 4.0) / 4.0;
        bee.position = CGPointMake(phase < .5 ? 30 : 34, 28);
        bee.transform = CATransform3DMakeScale(phase < .5 ? 1.0 : -1.0, 1, 1);
    }
}

static void BeeBuild(UIView *host) {
    CGFloat width = host.bounds.size.width;
    UIView *panel = [[UIView alloc] initWithFrame:CGRectMake(14, 92, width - 28, 58)];
    panel.tag = BeeTag; panel.userInteractionEnabled = NO; panel.layer.zPosition = 800;
    panel.backgroundColor = [UIColor colorWithWhite:.04 alpha:.86]; panel.layer.cornerRadius = 14;
    panel.layer.borderWidth = 1; panel.layer.borderColor = [UIColor colorWithRed:1 green:.72 blue:.12 alpha:.48].CGColor;
    UILabel *heading = [[UILabel alloc] initWithFrame:CGRectMake(58, 7, width - 90, 12)];
    heading.font = [UIFont systemFontOfSize:8 weight:UIFontWeightBold]; heading.textColor = [UIColor colorWithRed:1 green:.78 blue:.22 alpha:1]; heading.text = @"BEE NOTEBOOK"; [panel addSubview:heading];
    BeeNote = [[UILabel alloc] initWithFrame:CGRectMake(58, 21, width - 80, 25)];
    BeeNote.font = [UIFont systemFontOfSize:12 weight:UIFontWeightSemibold]; BeeNote.textColor = UIColor.whiteColor; BeeNote.adjustsFontSizeToFitWidth = YES; BeeNote.minimumScaleFactor = .55; BeeNote.numberOfLines = 1; [panel addSubview:BeeNote];
    CALayer *bee = BeeIcon(); bee.name = @"BeeAnimated"; bee.position = CGPointMake(32, 28); [panel.layer addSublayer:bee];
    UILabel *hint = [[UILabel alloc] initWithFrame:CGRectMake(58, 43, width - 80, 10)];
    hint.font = [UIFont systemFontOfSize:7 weight:UIFontWeightMedium]; hint.textColor = [UIColor colorWithWhite:.55 alpha:1]; hint.text = @"TAP TO EDIT"; [panel addSubview:hint];
    panel.userInteractionEnabled = YES;
    if (!BeeTap) BeeTap = [BeeTapTarget new];
    [panel addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:BeeTap action:@selector(tap)]];
    if (!BeeDelegate) BeeDelegate = [BeeEditDelegate new];
    [host addSubview:panel]; BeePanel = panel; BeeUpdate();
}

static void BeeRefresh(UIView *host) {
    if (!host || !host.window || host.bounds.size.width < 1 || ![NSStringFromClass(host.class) isEqualToString:@"SBFLockScreenDateView"]) return;
    if (BeeAuthVisible(host.window)) { BeeRemove(); return; }
    UIView *panel = [host viewWithTag:BeeTag]; if (![panel isKindOfClass:UIView.class]) BeeBuild(host); else BeePanel = panel;
    BeePanel.frame = CGRectMake(14, 92, host.bounds.size.width - 28, 58); BeePanel.hidden = NO; [host bringSubviewToFront:BeePanel]; BeeUpdate();
}

%hook SBFLockScreenDateView
- (void)willMoveToWindow:(UIWindow *)window {
    if (!window) BeeRemove();
    %orig;
}
- (void)didMoveToWindow {
    %orig;
    dispatch_async(dispatch_get_main_queue(), ^{ BeeRefresh((UIView *)self); });
}
- (void)layoutSubviews {
    %orig;
    dispatch_async(dispatch_get_main_queue(), ^{ BeeRefresh((UIView *)self); });
}
%end

%ctor {
    BeeTimer = [NSTimer scheduledTimerWithTimeInterval:1 repeats:YES block:^(NSTimer *timer) { dispatch_async(dispatch_get_main_queue(), ^{ if (BeePanel && BeeAuthVisible(BeePanel.window)) BeeRemove(); else BeeUpdate(); }); }];
    NSLog(@"[BeeNotepad] stock clock preserved; bee note panel loaded below date host");
}
