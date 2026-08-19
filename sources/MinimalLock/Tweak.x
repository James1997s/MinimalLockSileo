// Copyright (c) 2023 Nightwind
static BOOL MLCAuthTree(UIView *v, NSInteger d) { if (!v || d > 30) return NO; NSString *n = NSStringFromClass(v.class).lowercaseString; if ([n containsString:@"passcode"] || [n containsString:@"pinentry"] || [n containsString:@"pinview"] || [n containsString:@"biometric"] || [n containsString:@"authentication"] || [n containsString:@"secureentry"] || [n containsString:@"authent"]) return YES; for (UIView *c in v.subviews) if (MLCAuthTree(c, d + 1)) return YES; return NO; }
static BOOL MLCAuthVisible(UIWindow *preferred) { if (MLCAuthTree(preferred, 0)) return YES; for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) if ([scene isKindOfClass:UIWindowScene.class]) for (UIWindow *w in ((UIWindowScene *)scene).windows) if (w != preferred && MLCAuthTree(w, 0)) return YES; return NO; }
static BOOL MLCIsCustomTag(NSInteger tag) { static NSInteger tags[] = {0x263601,0x42415548,0x424901,0x424C5550,0x42554242,0x43435501,0x444B01,0x465001,0x47524146,0x48574301,0x48574302,0x48574303,0x48574304,0x48574305,0x4C5101,0x4C535442,0x4C535443,0x4D454C54,0x4D484301,0x4E454F4E,0x4E5201,0x504701,0x505201,0x524101,0x524C01,0x53504C54,0x53544152,0x53554E53,0x53574301,0x544101,0x544D01,0x54595045,0x56415052,0x575001,0x575401,0xA370,0xBC1508,0xBC1509,0xFEE5}; NSUInteger count = sizeof(tags) / sizeof(tags[0]); for (NSUInteger i = 0; i < count; i++) if (tag == tags[i]) return YES; return NO; }
static __unused void MLCDisableAllCustomViews(void);
static void MLCDisableCustomViews(UIView *v) { if (!v) return; NSArray *children = [v.subviews copy]; for (UIView *c in children) { if (MLCIsCustomTag(c.tag)) { [c removeFromSuperview]; continue; } c.alpha = 1.0; c.userInteractionEnabled = YES; MLCDisableCustomViews(c); } }

@import UIKit;

// Hardcoded offsets for the locations
#define kSubtitlePadding 102
#define kTimeFontSize 80
#define kDateFontSize 22
#define kAccentColor [UIColor colorWithRed:0.00 green:0.78 blue:1.00 alpha:1.0]

// Interfaces for the three classes relating to the items around the clock (date, battery charging text, etc.)
@interface CSProminentSubtitleDateView : UIView
@end

@interface CSProminentEmptyElementView : UIView
@end

@interface CSProminentTextElementView : UIView
@end

// Inspired from: https://www.reddit.com/r/TweakBounty/comments/18gvc7l/comment/kd95qej/?utm_source=share&utm_medium=web2x&context=3
%hook SBFLockScreenDateView

+ (UIFont *)timeFont {
    return [UIFont systemFontOfSize:kTimeFontSize weight:UIFontWeightThin];
}
- (UIFont *)customTimeFont {
    return [UIFont systemFontOfSize:kTimeFontSize weight:UIFontWeightThin];
}
- (void)setCustomTimeFont:(UIFont *)customTimeFont {
    %orig([UIFont systemFontOfSize:kTimeFontSize weight:UIFontWeightThin]);
}

%end

// Time text
%hook CSProminentTimeView

// Changing positioning
- (CGRect)frame {
	CGRect orig = %orig;
	return CGRectMake(orig.origin.x, 5, orig.size.width, orig.size.height);
}

- (void)setFrame:(CGRect)frame {
	%orig(CGRectMake(frame.origin.x, 5, frame.size.width, frame.size.height));
}

// Changing font
- (UIFont *)primaryFont {
    return [UIFont systemFontOfSize:kTimeFontSize weight:UIFontWeightThin];
}

- (void)setPrimaryFont:(UIFont *)primaryFont {
    %orig([UIFont systemFontOfSize:kTimeFontSize weight:UIFontWeightThin]);
}

%end

// Date text
%hook CSProminentSubtitleDateView

// Changing positioning
- (CGRect)frame {
	CGRect orig = %orig;
	return CGRectMake(orig.origin.x, kSubtitlePadding, orig.size.width, orig.size.height);
}

- (void)setFrame:(CGRect)frame {
	%orig(CGRectMake(frame.origin.x, kSubtitlePadding, frame.size.width, frame.size.height));
}

// Changing font
- (void)didMoveToWindow {
	%orig;

	UILabel *textLabel = [self valueForKey:@"_textLabel"];
	[textLabel setFont:[UIFont systemFontOfSize:kDateFontSize weight:UIFontWeightRegular]];
    [textLabel setTextColor:kAccentColor];
}

%end

// Miscellaneous text hooks
%hook CSProminentEmptyElementView

// Changing positioning
- (CGRect)frame {
	CGRect orig = %orig;
	return CGRectMake(orig.origin.x, kSubtitlePadding, orig.size.width, orig.size.height);
}

- (void)setFrame:(CGRect)frame {
	%orig(CGRectMake(frame.origin.x, kSubtitlePadding, frame.size.width, frame.size.height));
}

%end

%hook CSProminentTextElementView

// Changing positioning
- (CGRect)frame {
	if (![self isKindOfClass:%c(CSProminentTimeView)]) {
		CGRect orig = %orig;
		return CGRectMake(orig.origin.x, kSubtitlePadding, orig.size.width, orig.size.height);
	} else return %orig;
}

- (void)setFrame:(CGRect)frame {
	if (![self isKindOfClass:%c(CSProminentTimeView)]) {
		%orig(CGRectMake(frame.origin.x, kSubtitlePadding, frame.size.width, frame.size.height));
	} else %orig;
}

%end

static __unused void MLCDisableAllCustomViews(void) { for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) if ([scene isKindOfClass:UIWindowScene.class]) for (UIWindow *w in ((UIWindowScene *)scene).windows) MLCDisableCustomViews(w); }
