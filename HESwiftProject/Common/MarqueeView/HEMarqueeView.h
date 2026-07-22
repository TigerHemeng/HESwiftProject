//
//  HEMarqueeView.h
//  OCTemplate
//
//  Created by 何猛 on 2018/5/16.
//  Copyright © 2018年 HeMeng. All rights reserved.
//

#import <UIKit/UIKit.h>

typedef NS_ENUM(NSInteger, HEMarqueeViewType) {
    HEMarqueeViewTypeLeft,
    HEMarqueeViewTypeRight,
    HEMarqueeViewTypeReverse,
};

@interface HEMarqueeView : UIView

/**
 * 跑马灯移动的类型，默认：HEMarqueeViewTypeLeft
 */
@property (nonatomic, assign) HEMarqueeViewType marqueeType;

/**
 * 两个视图之间的间隔
 */
@property (nonatomic, assign) CGFloat contentMargin;

/**
 * 多少帧回调一次，一帧时间1/60秒
 */
@property (nonatomic, assign) NSTimeInterval frameInterval;

/**
 * 每次回调移动多少点
 */
@property (nonatomic, assign) CGFloat pointsPerFrame;

@property (nonatomic, strong) UIView *contentView;

/**
 * 设置为强制滚动
 */
@property (nonatomic, assign) BOOL isNeedForceRoll;

@end
