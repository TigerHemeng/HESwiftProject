//
//  HPVideoEditor.h
//  hapi
//
//  Created by HeMeng on 2020/3/24.
//  Copyright © 2020 youxi. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <CoreMedia/CMTime.h>
#import <AVFoundation/AVFoundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface HPVideoEditor : NSObject

@property (nonatomic, copy) NSArray<AVURLAsset *> *clips;
@property (nonatomic, copy) NSArray *clipTimeRanges;
@property (nonatomic) CMTime transitionDuration;

@property (nonatomic, strong) AVMutableComposition *composition;
@property (nonatomic, strong) AVMutableVideoComposition *videoComposition;
@property (nonatomic, strong) AVMutableAudioMix *audioMix;

- (void)buildCompositionObjectsForPlayback;
- (AVPlayerItem *)playerItem;

@end

NS_ASSUME_NONNULL_END
