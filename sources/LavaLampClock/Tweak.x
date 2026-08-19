#import <UIKit/UIKit.h>
#import <QuartzCore/QuartzCore.h>

static NSInteger const LLTag = 0x4C4C01;
static __weak UIView *LLPanel;
static UILabel *LLTime;
static UILabel *LLStatus;
static UILabel *LLDate;
static CAShapeLayer *LLFluid;
static CALayer *LLBlob;
static UIView *LLLamp;
static NSTimer *LLTimer;
static CGFloat LLPhase;
static void LLBlobPulse(void);

@interface LLTouchLampView : UIView
@end
@implementation LLTouchLampView
- (void)touchesEnded:(NSSet *)touches withEvent:(UIEvent *)event { LLBlobPulse(); [super touchesEnded:touches withEvent:event]; }
@end

static BOOL LLAuthTree(UIView *v, NSInteger depth) {
    if (!v || depth > 30) return NO;
    NSString *name = NSStringFromClass(v.class).lowercaseString;
    if ([name containsString:@"passcode"] || [name containsString:@"pinentry"] || [name containsString:@"pinview"] || [name containsString:@"biometric"] || [name containsString:@"authentication"] || [name containsString:@"secureentry"] || [name containsString:@"authent"]) return YES;
    for (UIView *child in v.subviews) if (LLAuthTree(child, depth + 1)) return YES;
    return NO;
}
static BOOL LLAuthVisible(UIWindow *preferred) {
    if (LLAuthTree(preferred, 0)) return YES;
    for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) if ([scene isKindOfClass:UIWindowScene.class]) for (UIWindow *window in ((UIWindowScene *)scene).windows) if (window != preferred && LLAuthTree(window, 0)) return YES;
    return NO;
}
static NSCalendar *LLUK(void) { NSCalendar *c = [[NSCalendar alloc] initWithCalendarIdentifier:NSCalendarIdentifierGregorian]; c.timeZone = [NSTimeZone timeZoneWithName:@"Europe/London"]; return c; }

static void LLRemove(void) { [LLPanel removeFromSuperview]; LLPanel=nil; LLTime=nil; LLDate=nil; LLStatus=nil; LLFluid=nil; LLBlob=nil; LLLamp=nil; }

static UIBezierPath *LLWavePath(CGSize size, CGFloat phase) {
    UIBezierPath *path = [UIBezierPath bezierPath]; CGFloat w=size.width, h=size.height;
    [path moveToPoint:CGPointMake(0, h*.62)];
    for (NSInteger x=0; x<=w; x+=4) { CGFloat fx=(CGFloat)x/w; CGFloat y=h*.55 + sinf(fx*9.0 + phase)*h*.065 + sinf(fx*17.0 - phase*1.4)*h*.035; [path addLineToPoint:CGPointMake(x,y)]; }
    [path addLineToPoint:CGPointMake(w,h)]; [path addLineToPoint:CGPointMake(0,h)]; [path closePath]; return path;
}

static void LLBlobPulse(void) {
    if (!LLLamp || !LLBlob || !LLPanel || LLAuthVisible(LLPanel.window)) return;
    LLPhase += .65;
    [CATransaction begin]; [CATransaction setAnimationDuration:.18];
    LLBlob.transform = CATransform3DMakeScale(1.18, .78, 1);
    LLBlob.shadowOpacity = 1.0; LLBlob.shadowRadius = 24;
    [CATransaction setCompletionBlock:^{
        [CATransaction begin]; [CATransaction setAnimationDuration:.55];
        LLBlob.transform = CATransform3DIdentity; LLBlob.shadowOpacity = .75; LLBlob.shadowRadius = 16;
        [CATransaction commit];
    }]; [CATransaction commit];
    CAShapeLayer *ripple=[CAShapeLayer layer]; ripple.frame=LLLamp.bounds; ripple.path=[UIBezierPath bezierPathWithOvalInRect:CGRectMake(LLLamp.bounds.size.width*.18, LLLamp.bounds.size.height*.40, LLLamp.bounds.size.width*.64, LLLamp.bounds.size.height*.22)].CGPath; ripple.fillColor=UIColor.clearColor.CGColor; ripple.strokeColor=[UIColor colorWithRed:1 green:.65 blue:.22 alpha:.9].CGColor; ripple.lineWidth=2; [LLLamp.layer addSublayer:ripple];
    CAKeyframeAnimation *scale=[CAKeyframeAnimation animationWithKeyPath:@"transform.scale"]; scale.values=@[@.72,@1.0,@1.15]; scale.duration=.65;
    CABasicAnimation *fade=[CABasicAnimation animationWithKeyPath:@"opacity"]; fade.fromValue=@.9; fade.toValue=@0; fade.duration=.65;
    [CATransaction begin]; [CATransaction setCompletionBlock:^{ [ripple removeFromSuperlayer]; }]; [ripple addAnimation:scale forKey:@"rippleScale"]; [ripple addAnimation:fade forKey:@"rippleFade"]; [CATransaction commit];
}

static void LLAnimate(void) {
    if (!LLPanel || !LLFluid) return;
    LLPhase += .035;
    LLFluid.path = LLWavePath(LLFluid.bounds.size, LLPhase).CGPath;
    NSDateComponents *p = [LLUK() components:(NSCalendarUnitHour|NSCalendarUnitMinute|NSCalendarUnitSecond) fromDate:[NSDate date]];
    LLTime.text = [NSString stringWithFormat:@"%02ld:%02ld:%02ld",(long)p.hour,(long)p.minute,(long)p.second];
    NSDateFormatter *formatter = [[NSDateFormatter alloc] init]; formatter.calendar = LLUK(); formatter.timeZone = [NSTimeZone timeZoneWithName:@"Europe/London"]; formatter.locale = [NSLocale localeWithLocaleIdentifier:@"en_GB"]; formatter.dateFormat = @"EEEE  •  d MMMM yyyy";
    LLDate.text = [[formatter stringFromDate:[NSDate date]] uppercaseString];
    LLStatus.text = (p.second % 2) ? @"WARM GLOW / 80s MODE" : @"LIQUID MOTION / LIVE";
}

static void LLBuild(UIView *host) {
    CGFloat w=host.bounds.size.width; CGFloat panelW=w-16; CGFloat x=8;
    UIView *panel=[[UIView alloc] initWithFrame:CGRectMake(x,8,panelW,620)]; panel.tag=LLTag; panel.userInteractionEnabled=YES; panel.layer.zPosition=1000; panel.backgroundColor=[UIColor colorWithRed:.025 green:.015 blue:.08 alpha:.98]; panel.layer.cornerRadius=28; panel.layer.borderWidth=1.5; panel.layer.borderColor=[UIColor colorWithRed:.95 green:.22 blue:.58 alpha:.75].CGColor; panel.layer.shadowColor=[UIColor colorWithRed:.95 green:.1 blue:.5 alpha:1].CGColor; panel.layer.shadowOpacity=.38; panel.layer.shadowRadius=20; panel.layer.shadowOffset=CGSizeMake(0,8);
    UILabel *brand=[[UILabel alloc] initWithFrame:CGRectMake(18,16,panelW-36,20)]; brand.text=@"LAVA//LAMP  •  1984 EDITION"; brand.font=[UIFont monospacedDigitSystemFontOfSize:11 weight:UIFontWeightBold]; brand.textColor=[UIColor colorWithRed:1 green:.65 blue:.22 alpha:1]; brand.textAlignment=NSTextAlignmentCenter; [panel addSubview:brand];
    LLTouchLampView *lamp=[[LLTouchLampView alloc] initWithFrame:CGRectMake(22,50,panelW-44,390)]; lamp.userInteractionEnabled=YES; lamp.multipleTouchEnabled=NO; lamp.layer.cornerRadius=(panelW-44)/2; lamp.layer.borderWidth=2.5; lamp.layer.borderColor=[UIColor colorWithRed:.18 green:.75 blue:1 alpha:.72].CGColor; lamp.backgroundColor=[UIColor colorWithRed:.03 green:.06 blue:.16 alpha:.95]; lamp.clipsToBounds=YES; [panel addSubview:lamp];
    CAGradientLayer *gl=[CAGradientLayer layer]; gl.frame=lamp.bounds; gl.colors=@[(id)[UIColor colorWithRed:.12 green:.05 blue:.28 alpha:1].CGColor,(id)[UIColor colorWithRed:.03 green:.24 blue:.34 alpha:1].CGColor,(id)[UIColor colorWithRed:.1 green:.03 blue:.24 alpha:1].CGColor]; [lamp.layer addSublayer:gl];
    LLLamp=lamp;
    LLFluid=[CAShapeLayer layer]; LLFluid.frame=lamp.bounds; LLFluid.fillColor=[UIColor colorWithRed:1 green:.18 blue:.42 alpha:.88].CGColor; LLFluid.shadowColor=[UIColor colorWithRed:1 green:.08 blue:.35 alpha:1].CGColor; LLFluid.shadowOpacity=.85; LLFluid.shadowRadius=14; [lamp.layer addSublayer:LLFluid];
    CALayer *blob=[CALayer layer]; blob.frame=CGRectMake(55,190,panelW-154,105); blob.cornerRadius=52; blob.backgroundColor=[UIColor colorWithRed:1 green:.55 blue:.08 alpha:.78].CGColor; blob.shadowColor=[UIColor colorWithRed:1 green:.4 blue:.08 alpha:1].CGColor; blob.shadowOpacity=.75; blob.shadowRadius=16; [lamp.layer addSublayer:blob]; LLBlob=blob;
    CAGradientLayer *shine=[CAGradientLayer layer]; shine.frame=CGRectMake(26,28,52,325); shine.colors=@[(id)[UIColor colorWithWhite:1 alpha:.25].CGColor,(id)[UIColor clearColor].CGColor]; shine.startPoint=CGPointMake(0,0); shine.endPoint=CGPointMake(1,0); [lamp.layer addSublayer:shine];
    UIView *base=[[UIView alloc] initWithFrame:CGRectMake(24,458,panelW-48,90)]; base.backgroundColor=[UIColor colorWithRed:.95 green:.12 blue:.46 alpha:1]; base.layer.cornerRadius=18; base.layer.borderWidth=1; base.layer.borderColor=[UIColor colorWithWhite:1 alpha:.38].CGColor; [panel addSubview:base];
    LLTime=[[UILabel alloc] initWithFrame:CGRectMake(8,7,base.bounds.size.width-16,48)]; LLTime.font=[UIFont monospacedDigitSystemFontOfSize:40 weight:UIFontWeightBold]; LLTime.textColor=UIColor.whiteColor; LLTime.textAlignment=NSTextAlignmentCenter; [base addSubview:LLTime];
    LLDate=[[UILabel alloc] initWithFrame:CGRectMake(8,57,base.bounds.size.width-16,22)]; LLDate.font=[UIFont systemFontOfSize:10 weight:UIFontWeightBold]; LLDate.textColor=[UIColor colorWithWhite:1 alpha:.9]; LLDate.textAlignment=NSTextAlignmentCenter; [base addSubview:LLDate];
    LLStatus=[[UILabel alloc] initWithFrame:CGRectMake(20,570,panelW-40,20)]; LLStatus.font=[UIFont monospacedDigitSystemFontOfSize:9 weight:UIFontWeightBold]; LLStatus.textColor=[UIColor colorWithRed:.35 green:.85 blue:1 alpha:1]; LLStatus.textAlignment=NSTextAlignmentCenter; LLStatus.text=@"TAP THE LAVA  /  LIQUID MOTION"; [panel addSubview:LLStatus];
    host.clipsToBounds = NO;
    [host addSubview:panel]; LLPanel=panel; LLAnimate();
}

static void LLRefresh(UIView *host) {
    if (!host || !host.window || host.bounds.size.width<1 || ![NSStringFromClass(host.class) isEqualToString:@"SBFLockScreenDateView"]) return;
    if (LLAuthVisible(host.window)) { LLRemove(); return; }
    UIView *v=[host viewWithTag:LLTag]; if (![v isKindOfClass:UIView.class]) LLBuild(host); else LLPanel=v;
    CGFloat panelW=host.bounds.size.width-16; LLPanel.frame=CGRectMake(8,8,panelW,620); LLPanel.hidden=NO; [host bringSubviewToFront:LLPanel];
    for (UIView *child in host.subviews) if (child.tag!=LLTag) { child.alpha=0; child.userInteractionEnabled=NO; }
    LLAnimate();
}

%hook SBFLockScreenDateView
- (void)willMoveToWindow:(UIWindow *)window {
    if (!window) LLRemove();
    %orig;
}
- (void)didMoveToWindow {
    %orig;
    dispatch_async(dispatch_get_main_queue(), ^{ LLRefresh((UIView *)self); });
}
- (void)layoutSubviews {
    %orig;
    dispatch_async(dispatch_get_main_queue(), ^{ LLRefresh((UIView *)self); });
}
%end

%ctor { LLTimer=[NSTimer scheduledTimerWithTimeInterval:.033 repeats:YES block:^(NSTimer *timer){ dispatch_async(dispatch_get_main_queue(), ^{ if (LLPanel && LLAuthVisible(LLPanel.window)) LLRemove(); else LLAnimate(); }); }]; NSLog(@"[LavaLampClock] professional 80s fluid clock loaded; stock clock hidden"); }
