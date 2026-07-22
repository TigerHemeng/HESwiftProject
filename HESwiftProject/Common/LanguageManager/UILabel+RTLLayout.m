//
//  UILabel+RTLLayout.m
//  HESwiftProject
//
//  Created by HeMeng on 2023/10/24.
//

#import "UILabel+RTLLayout.h"
#import "HESwiftProject-Swift.h"
#import "YYKit.h"

@implementation UILabel (RTLLayout)
+ (void)load {
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        [self swizzleInstanceMethod:@selector(setTextAlignment:) with:@selector(he_setTextAlignment:)];
        
    });
}


//RTLLayout
- (void)he_setTextAlignment:(NSTextAlignment)textAlignment {
    // UILabel.textAlignment默认是NSTextAlignmentNatural
    if ([[HELanguageManager shared] isRTLLayout] && ![self.superview isKindOfClass:[UITextField class]] && ![self.superview isKindOfClass:[UITextView class]]) {
        if (textAlignment == NSTextAlignmentLeft) {
            textAlignment = NSTextAlignmentRight;
        } else if (textAlignment == NSTextAlignmentRight) {
            textAlignment = NSTextAlignmentLeft;
        }
    }
    [self he_setTextAlignment:textAlignment];
}
@end
