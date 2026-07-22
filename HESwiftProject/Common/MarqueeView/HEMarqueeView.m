//
//  HEMarqueeView.m
//  OCTemplate
//
//  Created by 何猛 on 2018/5/16.
//  Copyright © 2018年 HeMeng. All rights reserved.
//

#import "HEMarqueeView.h"
#import <YYKit.h>

@interface HEMarqueeView()
@property (nonatomic, strong) UIView *containerView;
@property (nonatomic, strong) CADisplayLink *displayLink;
@property (nonatomic, assign) BOOL isReversing;
@end

@implementation HEMarqueeView

- (instancetype)init {
    if (self = [super init]) {
        [self initializeViews];
    }
    return self;
}

- (instancetype)initWithFrame:(CGRect)frame {
    if (self = [super initWithFrame:frame]) {
        [self initializeViews];
    }
    return self;
}

- (instancetype)initWithCoder:(NSCoder *)aDecoder {
    if (self = [super initWithCoder:aDecoder]) {
        [self initializeViews];
    }
    return self;
}

- (void)initializeViews {
    self.backgroundColor = [UIColor clearColor];
    self.clipsToBounds = YES;
    
    self.marqueeType = HEMarqueeViewTypeLeft;
    self.contentMargin = 0;
    self.frameInterval = 1;
    self.pointsPerFrame = 0.5;
    self.isReversing = NO;
    
    self.containerView = [[UIView alloc] init];
    _containerView.backgroundColor = [UIColor clearColor];
    [self addSubview:_containerView];
}

- (void)willMoveToSuperview:(UIView *)newSuperview {
    //骚操作：当视图将被移除父视图的时候，newSuperview就为nil。在这个时候，停止掉CADisplayLink，断开循环引用，视图就可以被正确释放掉了。
    if (newSuperview == nil) {
        [self stopMarquee];
    }
}

- (void)layoutSubviews {
    [super layoutSubviews];
    
    if (_contentView == nil) {
        return;
    }
    
    [_containerView.subviews makeObjectsPerformSelector:@selector(removeFromSuperview)];
    
    if ([_contentView isKindOfClass:[UIImageView class]]) {
        CGSize imageSize = ((UIImageView *)_contentView).image.size;
        _contentView.frame = CGRectMake(0, 0, self.bounds.size.height * (imageSize.width*1.0 / imageSize.height), self.bounds.size.height);
    } else {
        //对于复杂的视图，需要自己重写contentView的sizeThatFits方法，返回正确的size
        [_contentView sizeToFit];
        _contentView.frame = CGRectMake(0, 0, _contentView.bounds.size.width, self.bounds.size.height);
    }
    [_containerView addSubview:_contentView];
    
    if (_marqueeType == HEMarqueeViewTypeReverse) {
        _containerView.frame = CGRectMake(0, 0, _contentView.bounds.size.width, self.bounds.size.height);
    } else {
        _containerView.frame = CGRectMake(0, 0, _contentView.bounds.size.width*2 + _contentMargin, self.bounds.size.height);
    }
    
    if (_contentView.bounds.size.width > self.bounds.size.width || _isNeedForceRoll) {
        if (_marqueeType != HEMarqueeViewTypeReverse) {
            if ([_contentView isKindOfClass:[UIImageView class]]) {//UIImageView没有遵从拷贝协议，所以这里专门处理下
                UIImage *image = ((UIImageView *)_contentView).image;
                UIImageView *otherContentView = [[UIImageView alloc] initWithFrame:CGRectMake(_contentView.bounds.size.width + _contentMargin, 0, _contentView.bounds.size.width, self.bounds.size.height)];
                otherContentView.image = [image copy];
                otherContentView.contentMode = ((UIImageView *)_contentView).contentMode;
                [_containerView addSubview:otherContentView];
            } else {
                //骚操作：UIView是没有遵从拷贝协议的。可以通过UIView支持NSCoding协议，间接来复制一个视图
                NSData *otherContentViewData = [NSKeyedArchiver archivedDataWithRootObject:_contentView];
                UIView *otherContentView = [NSKeyedUnarchiver unarchiveObjectWithData:otherContentViewData];
                otherContentView.frame = CGRectMake(_contentView.bounds.size.width + _contentMargin, 0, _contentView.bounds.size.width, self.bounds.size.height);
                [_containerView addSubview:otherContentView];
            }
        }
        [self startMarquee];
    }
}

/**
 * 如果你的contentView的内容在初始化的时候，无法确定。需要通过网络等延迟获取，那么在内容赋值之后，在调用该方法即可。
 */
- (void)reloadData {
    [self setNeedsLayout];
}

#pragma mark - Private Methods
- (void)startMarquee {
    [self stopMarquee];
    
    if (_marqueeType == HEMarqueeViewTypeRight) {
        CGRect frame = _containerView.frame;
        frame.origin.x = self.bounds.size.width - frame.size.width;
        _containerView.frame = frame;
    }
    
    self.displayLink = [CADisplayLink displayLinkWithTarget:[YYWeakProxy proxyWithTarget:self] selector:@selector(processMarquee)];
    _displayLink.frameInterval = _frameInterval;
    [_displayLink addToRunLoop:[NSRunLoop mainRunLoop] forMode:NSRunLoopCommonModes];
}

- (void)stopMarquee {
    [_displayLink invalidate];
    _displayLink = nil;
}

- (void)processMarquee {
    CGRect frame = _containerView.frame;
    CGFloat targetX_left = -(_contentView.bounds.size.width + _contentMargin);
    CGFloat targetX_right = self.bounds.size.width - _contentView.bounds.size.width;
    CGFloat targetX_reverse = self.bounds.size.width - self.containerView.bounds.size.width;
    switch (_marqueeType) {
        case HEMarqueeViewTypeLeft:
            if (frame.origin.x <= targetX_left) {
                frame.origin.x = 0;
                self.containerView.frame = frame;
            } else {
                frame.origin.x -= _pointsPerFrame;
                if (frame.origin.x < targetX_left) {
                    frame.origin.x = targetX_left;
                }
                self.containerView.frame = frame;
            }
            break;
        case HEMarqueeViewTypeRight:
            if (frame.origin.x >= targetX_right) {
                frame.origin.x = self.bounds.size.width - _containerView.bounds.size.width;
                self.containerView.frame = frame;
            } else {
                frame.origin.x += _pointsPerFrame;
                if (frame.origin.x > targetX_right) {
                    frame.origin.x = targetX_right;
                }
                self.containerView.frame = frame;
            }
            break;
        case HEMarqueeViewTypeReverse:
            if (_isReversing) {
                if (frame.origin.x > 0) {
                    frame.origin.x = 0;
                    self.containerView.frame = frame;
                    self.isReversing = NO;
                } else {
                    frame.origin.x += _pointsPerFrame;
                    if (frame.origin.x > 0) {
                        frame.origin.x = 0;
                        self.isReversing = NO;
                    }
                    self.containerView.frame = frame;
                }
            } else {
                if (frame.origin.x < targetX_reverse) {
                    self.isReversing = YES;
                } else {
                    frame.origin.x -= _pointsPerFrame;
                    if (frame.origin.x < targetX_reverse) {
                        frame.origin.x = targetX_reverse;
                        self.isReversing = YES;
                    }
                    self.containerView.frame = frame;
                }
            }
            break;
        default:
            break;
    }
}

/*
// Only override drawRect: if you perform custom drawing.
// An empty implementation adversely affects performance during animation.
- (void)drawRect:(CGRect)rect {
    // Drawing code
}
*/

@end
