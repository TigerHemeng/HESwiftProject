//
//  HPAVPlayerManager.h
//  hapi
//
//  Created by HeMeng on 2020/3/1.
//  Copyright © 2020 youxi. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <AVFoundation/AVFoundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface HPAVPlayerManager : NSObject
@property (nonatomic, strong) NSMutableArray<AVPlayer *>* playerArray;  //用于存储AVPlayer的数组

+ (HPAVPlayerManager *)shareManager;
+ (void)setAudioMode;
- (void)play:(AVPlayer *)player;
- (void)pause:(AVPlayer *)player;
- (void)pauseAll;
- (void)replay:(AVPlayer *)player;
- (void)removeAllPlayers;
@end

NS_ASSUME_NONNULL_END
