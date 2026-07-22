//
//  UIButton+RTLLayout.m
//  HESwiftProject
//
//  Created by HeMeng on 2023/10/25.
//

#import "UIButton+RTLLayout.h"
#import "HESwiftProject-Swift.h"
#import "YYKit.h"

@implementation UIButton (RTLLayout)

UIEdgeInsets RTLEdgeInsetsWithInsets(UIEdgeInsets insets) {
    if (insets.left != insets.right && [[HELanguageManager shared] isRTLLayout]) {
        CGFloat temp = insets.left;
        insets.left = insets.right;
        insets.right = temp;
    }
    return insets;
}

+ (void)load {
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        [self swizzleInstanceMethod:@selector(setContentEdgeInsets:) with:@selector(he_setContentEdgeInsets:)];
        [self swizzleInstanceMethod:@selector(setImageEdgeInsets:) with:@selector(he_setImageEdgeInsets:)];
        [self swizzleInstanceMethod:@selector(setTitleEdgeInsets:) with:@selector(he_setTitleEdgeInsets:)];
    });
}


//RTLLayout
- (void)he_setContentEdgeInsets:(UIEdgeInsets)contentEdgeInsets {
    [self he_setContentEdgeInsets:RTLEdgeInsetsWithInsets(contentEdgeInsets)];
}

- (void)he_setImageEdgeInsets:(UIEdgeInsets)imageEdgeInsets {
    [self he_setImageEdgeInsets:RTLEdgeInsetsWithInsets(imageEdgeInsets)];
}

- (void)he_setTitleEdgeInsets:(UIEdgeInsets)titleEdgeInsets {
    [self he_setTitleEdgeInsets:RTLEdgeInsetsWithInsets(titleEdgeInsets)];
}

@end
