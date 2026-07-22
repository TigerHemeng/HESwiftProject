//
//  HPVideoEditPreviewVC.m
//  hapi
//
//  Created by HeMeng on 2020/3/24.
//  Copyright © 2020 youxi. All rights reserved.
//

#import "HPVideoEditPreviewVC.h"
#import "HPVideoEditor.h"
#import <AVFoundation/AVFoundation.h>
#import <CoreMedia/CoreMedia.h>
#import <AssetsLibrary/AssetsLibrary.h>
#import <MobileCoreServices/MobileCoreServices.h>

@interface PlayerView : UIView

@property (nonatomic, retain) AVPlayer *player;

@end

@implementation PlayerView

+ (Class)layerClass
{
    return [AVPlayerLayer class];
}

- (AVPlayer *)player
{
    return [(AVPlayerLayer *)[self layer] player];
}

- (void)setPlayer:(AVPlayer *)player
{
    [(AVPlayerLayer *)[self layer] setPlayer:player];
}

@end

static NSString* const AVCDVPlayerViewControllerStatusObservationContext    = @"AVCDVPlayerViewControllerStatusObservationContext";
static NSString* const AVCDVPlayerViewControllerRateObservationContext = @"AVCDVPlayerViewControllerRateObservationContext";
static void testContext(){};

@interface HPVideoEditPreviewVC ()
{
    BOOL            _playing;
    BOOL            _scrubInFlight;
    BOOL            _seekToZeroBeforePlaying;
    float            _lastScrubSliderValue;
    float            _playRateToRestore;
    id                _timeObserver;
    
    float            _transitionDuration;
    BOOL            _transitionsEnabled;
    AVAssetExportSession *_assetExportSession;
}

@property HPVideoEditor       *editor;
@property NSMutableArray        *clips;
@property NSMutableArray        *clipTimeRanges;
@property (nonatomic, strong) NSMutableArray *arrVaild;
@property (nonatomic, strong) PlayerView *playerView;
@property (nonatomic, strong) UILabel *currentTimeLabel;
@property AVPlayer                *player;
@property AVPlayerItem            *playerItem;

@end

@implementation HPVideoEditPreviewVC

- (void)viewDidLoad
{
    [super viewDidLoad];
    self.editor = [[HPVideoEditor alloc] init];
    self.clips = [[NSMutableArray alloc] init];
    self.clipTimeRanges = [[NSMutableArray alloc] init];
    
    _transitionDuration = 3.0; // 默认变换时间
    _transitionsEnabled = YES;
    
    _playerView = [[PlayerView alloc] initWithFrame:self.view.bounds];
    [self.view addSubview:_playerView];
    
    _currentTimeLabel = [[UILabel alloc] initWithFrame:CGRectMake(20, 50, 100, 40)];
    _currentTimeLabel.text = @"0:0";
    _currentTimeLabel.font = [UIFont systemFontOfSize:16];
    _currentTimeLabel.textColor = [UIColor redColor];
    [self.view addSubview:_currentTimeLabel];
    
    UIButton *button = [UIButton buttonWithType:UIButtonTypeCustom];
    button.frame = CGRectMake(100, 200, 100, 100);
    [button setTitle:@"play" forState:UIControlStateNormal];
    [button setTitleColor:[UIColor redColor] forState:UIControlStateNormal];
    button.titleLabel.font = [UIFont systemFontOfSize:16];
    [button addTarget:self action:@selector(togglePlayPause:) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:button];
    
    UIButton *button1 = [UIButton buttonWithType:UIButtonTypeCustom];
    button1.frame = CGRectMake(100, 400, 100, 100);
    [button1 setTitle:@"export" forState:UIControlStateNormal];
    [button1 setTitleColor:[UIColor redColor] forState:UIControlStateNormal];
    button1.titleLabel.font = [UIFont systemFontOfSize:16];
    [button1 addTarget:self action:@selector(exportVideo) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:button1];
    
    [self updateScrubber];
    [self updateTimeLabel];
    
    [self setupEditingAndPlayback];
}

- (void)viewDidAppear:(BOOL)animated
{
    [super viewDidAppear:animated];
    
    if (!self.player) {
        _seekToZeroBeforePlaying = NO;
        self.player = [[AVPlayer alloc] init];
        [self.player addObserver:self forKeyPath:@"rate" options:NSKeyValueObservingOptionOld|NSKeyValueObservingOptionNew context:(__bridge void *)(AVCDVPlayerViewControllerRateObservationContext)];
        [self.playerView setPlayer:self.player];
    }
    
    [self addTimeObserverToPlayer];
    
    
//    [self.editor buildCompositionObjectsForPlayback];
//    [self synchronizePlayerWithEditor];
}

- (void)viewWillDisappear:(BOOL)animated
{
    [super viewWillDisappear:animated];
    
    [self.player pause];
    [self removeTimeObserverFromPlayer];
}

#pragma mark - Simple Editor

- (void)setupEditingAndPlayback
{
    AVURLAsset *asset1 = [AVURLAsset assetWithURL:[NSURL fileURLWithPath:[[NSBundle mainBundle] pathForResource:@"def" ofType:@"mp4"]]];
    AVURLAsset *asset2 = [AVURLAsset assetWithURL:[NSURL fileURLWithPath:[[NSBundle mainBundle] pathForResource:@"def" ofType:@"mp4"]]];
    AVURLAsset *asset3 = [AVURLAsset assetWithURL:[NSURL fileURLWithPath:[[NSBundle mainBundle] pathForResource:@"efg" ofType:@"mp4"]]];
    AVURLAsset *asset4 = [AVURLAsset assetWithURL:[NSURL fileURLWithPath:[[NSBundle mainBundle] pathForResource:@"efg" ofType:@"mp4"]]];
//    NSLog(@"asset1 = %.2f, asset2 = %.2f, asset3 = %.2f, asset4 = %.2f",CMTimeGetSeconds(asset1.duration),CMTimeGetSeconds(asset2.duration),CMTimeGetSeconds(asset3.duration),CMTimeGetSeconds(asset4.duration));
    
    dispatch_group_t dispatchGroup = dispatch_group_create();
    NSArray *assetKeysToLoadAndTest = @[@"tracks", @"duration", @"composable"];
    
    // 加载视频
    [self loadAsset:asset1 withKeys:assetKeysToLoadAndTest usingDispatchGroup:dispatchGroup index:1];
    [self loadAsset:asset2 withKeys:assetKeysToLoadAndTest usingDispatchGroup:dispatchGroup index:2];
    [self loadAsset:asset3 withKeys:assetKeysToLoadAndTest usingDispatchGroup:dispatchGroup index:3];
    [self loadAsset:asset4 withKeys:assetKeysToLoadAndTest usingDispatchGroup:dispatchGroup index:4];
    
    // 等待就绪
    dispatch_group_notify(dispatchGroup, dispatch_get_main_queue(), ^(){
        [self synchronizeWithEditor];
    });
}

- (void)loadAsset:(AVAsset *)asset withKeys:(NSArray *)assetKeysToLoad usingDispatchGroup:(dispatch_group_t)dispatchGroup index:(int)index
{
    dispatch_group_enter(dispatchGroup);
    [asset loadValuesAsynchronouslyForKeys:assetKeysToLoad completionHandler:^(){
        // 测试是否成功加载
        BOOL bSuccess = YES;
        for (NSString *key in assetKeysToLoad) {
            NSError *error;
            
            if ([asset statusOfValueForKey:key error:&error] == AVKeyValueStatusFailed) {
                NSLog(@"Key value loading failed for key:%@ with error: %@", key, error);
                bSuccess = NO;
                break;
            }
        }
        if (![asset isComposable]) {
            NSLog(@"Asset is not composable");
            bSuccess = NO;
        }
        if (bSuccess && CMTimeGetSeconds(asset.duration) > 5) {
            [self.clips addObject:asset];
            [self.clipTimeRanges addObject:[NSValue valueWithCMTimeRange:CMTimeRangeMake(CMTimeMakeWithSeconds(0, 1), CMTimeMakeWithSeconds(5, 1))]];
        }
        else {
            NSLog(@"error ");
        }
        dispatch_group_leave(dispatchGroup);
    }];
}

/**
 *  开始播放
 */
- (void)synchronizePlayerWithEditor
{
    if ( self.player == nil )
        return;
    
    AVPlayerItem *playerItem = [self.editor playerItem];
    
    if (self.playerItem != playerItem) {
        if ( self.playerItem ) {
            [self.playerItem removeObserver:self forKeyPath:@"status"];
            [[NSNotificationCenter defaultCenter] removeObserver:self name:AVPlayerItemDidPlayToEndTimeNotification object:self.playerItem]; // 移除监听
        }
        
        self.playerItem = playerItem;
        
        if ( self.playerItem ) {
            // 监听status属性，是否已经就绪
            [self.playerItem addObserver:self forKeyPath:@"status" options:(NSKeyValueObservingOptionNew|NSKeyValueObservingOptionInitial) context:(__bridge void *)(AVCDVPlayerViewControllerStatusObservationContext)];
            
            // 播放完成的监听
            [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(playerItemDidReachEnd:) name:AVPlayerItemDidPlayToEndTimeNotification object:self.playerItem];
        }
        [self.player replaceCurrentItemWithPlayerItem:playerItem];
    }
}

- (void)synchronizeWithEditor
{
    // Clips
    [self synchronizeEditorClipsWithOurClips];
    [self synchronizeEditorClipTimeRangesWithOurClipTimeRanges];
    
    
    // Transitions
    if (_transitionsEnabled) {
        self.editor.transitionDuration = CMTimeMakeWithSeconds(_transitionDuration, 600);
    } else {
        self.editor.transitionDuration = kCMTimeInvalid;
    }
    
    [self.editor buildCompositionObjectsForPlayback];
    [self synchronizePlayerWithEditor];
    
}

- (void)synchronizeEditorClipsWithOurClips
{
    NSMutableArray *validClips = [NSMutableArray array];
    for (AVURLAsset *asset in self.clips) {
        if (![asset isKindOfClass:[NSNull class]]) {
            [validClips addObject:asset];
        }
    }
    
    self.editor.clips = validClips;
}

- (void)synchronizeEditorClipTimeRangesWithOurClipTimeRanges
{
    NSMutableArray *validClipTimeRanges = [NSMutableArray array];
    for (NSValue *timeRange in self.clipTimeRanges) {
        if (! [timeRange isKindOfClass:[NSNull class]]) {
            [validClipTimeRanges addObject:timeRange];
        }
    }
    
    self.editor.clipTimeRanges = validClipTimeRanges;
}

#pragma mark - Utilities

- (void)addTimeObserverToPlayer
{
    if (_timeObserver)
        return;
    
    if (self.player == nil)
        return;
    
    if (self.player.currentItem.status != AVPlayerItemStatusReadyToPlay)
        return;
    
    double duration = CMTimeGetSeconds([self playerItemDuration]);
    
    if (isfinite(duration)) {
//        CGFloat width = CGRectGetWidth([self.scrubber bounds]);
//        double interval = 0.5 * duration / width;
        double interval = 1;
        /* The time label needs to update at least once per second. */
        if (interval > 1.0)
            interval = 1.0;
        __weak HPVideoEditPreviewVC *weakSelf = self;
        _timeObserver = [self.player addPeriodicTimeObserverForInterval:CMTimeMakeWithSeconds(interval, NSEC_PER_SEC) queue:dispatch_get_main_queue() usingBlock:
                         ^(CMTime time) {
                             [weakSelf updateScrubber];
                             [weakSelf updateTimeLabel];
                         }];
    }
}

- (void)removeTimeObserverFromPlayer
{
    if (_timeObserver) {
        [self.player removeTimeObserver:_timeObserver];
        _timeObserver = nil;
    }
}

- (CMTime)playerItemDuration
{
    AVPlayerItem *playerItem = [self.player currentItem];
    CMTime itemDuration = kCMTimeInvalid;
    
    if (playerItem.status == AVPlayerItemStatusReadyToPlay) {
        itemDuration = [playerItem duration];
    }
    
    /* Will be kCMTimeInvalid if the item is not ready to play. */
    return itemDuration;
}

- (void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary *)change context:(void *)context
{
    if ( context == (__bridge void *)(AVCDVPlayerViewControllerRateObservationContext) ) {
        float newRate = [[change objectForKey:NSKeyValueChangeNewKey] floatValue];
        NSNumber *oldRateNum = [change objectForKey:NSKeyValueChangeOldKey];
        if ( [oldRateNum isKindOfClass:[NSNumber class]] && newRate != [oldRateNum floatValue] ) {
            _playing = ((newRate != 0.f) || (_playRateToRestore != 0.f));
            [self updatePlayPauseButton];
            [self updateScrubber];
            [self updateTimeLabel];
        }
    }
    else if ( context == (__bridge void *)(AVCDVPlayerViewControllerStatusObservationContext) ) {
        AVPlayerItem *playerItem = (AVPlayerItem *)object;
        if (playerItem.status == AVPlayerItemStatusReadyToPlay) {
            // 加载完成可以读取duration属性
            
            [self addTimeObserverToPlayer];
        }
        else if (playerItem.status == AVPlayerItemStatusFailed) {
            [self reportError:playerItem.error];
        }
    }
    else {
        [super observeValueForKeyPath:keyPath ofObject:object change:change context:context];
    }
    if (context != testContext) {
        //        NSLog(@"this also yes");
    }
}

- (void)updatePlayPauseButton
{
//    UIBarButtonSystemItem style = _playing ? UIBarButtonSystemItemPause : UIBarButtonSystemItemPlay;
//    UIBarButtonItem *newPlayPauseButton = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:style target:self action:@selector(togglePlayPause:)];
//
//    NSMutableArray *items = [NSMutableArray arrayWithArray:self.toolbar.items];
//    [items replaceObjectAtIndex:[items indexOfObject:self.playPauseButton] withObject:newPlayPauseButton];
//    [self.toolbar setItems:items];
//
//    self.playPauseButton = newPlayPauseButton;
}

- (void)updateTimeLabel
{
    double seconds = CMTimeGetSeconds([self.player currentTime]);
    if (!isfinite(seconds)) {
        seconds = 0;
    }
    
    int secondsInt = round(seconds);
    int minutes = secondsInt/60;
    secondsInt -= minutes*60;
    
    self.currentTimeLabel.textColor = [UIColor redColor];
    self.currentTimeLabel.textAlignment = NSTextAlignmentCenter;
    
    self.currentTimeLabel.text = [NSString stringWithFormat:@"%.2i:%.2i", minutes, secondsInt];
}

- (void)updateScrubber
{
//    double duration = CMTimeGetSeconds([self playerItemDuration]);
//
//    if (isfinite(duration)) {
//        double time = CMTimeGetSeconds([self.player currentTime]);
//        [self.scrubber setValue:time / duration];
//    }
//    else {
//        [self.scrubber setValue:0.0];
//    }
}

- (void)reportError:(NSError *)error
{
    dispatch_async(dispatch_get_main_queue(), ^{
        if (error) {
            UIAlertView *alertView = [[UIAlertView alloc] initWithTitle:[error localizedDescription]
                                                                message:[error localizedRecoverySuggestion]
                                                               delegate:nil
                                                      cancelButtonTitle:NSLocalizedString(@"OK", nil)
                                                      otherButtonTitles:nil];
            
            [alertView show];
        }
    });
}

#pragma mark - IBActions

- (void)togglePlayPause:(id)sender
{
    _playing = !_playing;
    if ( _playing ) {
        if ( _seekToZeroBeforePlaying ) {
            [self.player seekToTime:kCMTimeZero];
            _seekToZeroBeforePlaying = NO;
        }
        [self.player play];
    }
    else {
        [self.player pause];
    }
}

- (IBAction)beginScrubbing:(id)sender
{
    _seekToZeroBeforePlaying = NO;
    _playRateToRestore = [self.player rate];
    [self.player setRate:0.0];
    
    [self removeTimeObserverFromPlayer];
}

- (IBAction)scrub:(id)sender
{
//    _lastScrubSliderValue = [self.scrubber value];
    
    if ( ! _scrubInFlight )
        [self scrubToSliderValue:_lastScrubSliderValue];
}

- (void)scrubToSliderValue:(float)sliderValue
{
//    double duration = CMTimeGetSeconds([self playerItemDuration]);
//
//    if (isfinite(duration)) {
//        CGFloat width = CGRectGetWidth([self.scrubber bounds]);
//
//        double time = duration*sliderValue;
//        double tolerance = 1.0f * duration / width;
//
//        _scrubInFlight = YES;
//
//        [self.player seekToTime:CMTimeMakeWithSeconds(time, NSEC_PER_SEC)
//                toleranceBefore:CMTimeMakeWithSeconds(tolerance, NSEC_PER_SEC)
//                 toleranceAfter:CMTimeMakeWithSeconds(tolerance, NSEC_PER_SEC)
//              completionHandler:^(BOOL finished) {
//                  _scrubInFlight = NO;
//                  [self updateTimeLabel];
//              }];
//    }
}

- (IBAction)endScrubbing:(id)sender
{
    if ( _scrubInFlight )
        [self scrubToSliderValue:_lastScrubSliderValue];
    [self addTimeObserverToPlayer];
    
    [self.player setRate:_playRateToRestore];
    _playRateToRestore = 0.f;
}

- (void)playerItemDidReachEnd:(NSNotification *)notification
{
    _seekToZeroBeforePlaying = YES;
}

- (void)exportVideo {
    [self exportVideoWith:_editor.composition videoComposition:_editor.videoComposition];
}

- (void)exportVideoWith:(AVAsset *)asset videoComposition:(AVMutableVideoComposition *)videoComposition {
    NSString *_presetName = AVAssetExportPreset1280x720;
    _assetExportSession = [[AVAssetExportSession alloc] initWithAsset:asset presetName:_presetName];
    _assetExportSession.videoComposition = videoComposition;
    NSString *outputPath = [NSTemporaryDirectory() stringByAppendingPathComponent:[NSString stringWithFormat:@"%.f.mp4",[[NSDate date] timeIntervalSince1970]]];
    //混合后的视频输出路径
    NSURL *outputURL = [NSURL fileURLWithPath:outputPath];
    //输出视频格式 AVFileTypeMPEG4 AVFileTypeQuickTimeMovie...
    _assetExportSession.outputFileType = AVFileTypeMPEG4;
    _assetExportSession.outputURL = outputURL;
    //输出文件是否网络优化
    _assetExportSession.shouldOptimizeForNetworkUse = YES;
    //设置导出后的视频文件最大限度
//    long long fileLengthLimit;
//    Float64 fileTimeLimit = CMTimeGetSeconds(_timeRange.duration);
//    if (_presetName == AVAssetExportPreset1280x720) {
//        //720P控制fileLengthLimit为3MB/10S
//        fileLengthLimit = (long long)(3*1024*1024*(fileTimeLimit/10.0));
//    } else if (_presetName == AVAssetExportPreset640x480) {
//        //480P控制fileLengthLimit为0.8MB/10S
//        fileLengthLimit = (long long)(0.8*1024*1024*(fileTimeLimit/10.0));
//    } else {
//        //480P以下控制fileLengthLimit为0.4MB/10S
//        fileLengthLimit = (long long)(0.4*1024*1024*(fileTimeLimit/10.0));
//    }
//    _assetExportSession.fileLengthLimit = fileLengthLimit;
    
    NSArray *supportedFileTypes = [_assetExportSession supportedFileTypes];
    if (supportedFileTypes.count <= 0) {
        NSLog(@"invaild video format");
        return;
    } else if (![supportedFileTypes containsObject:AVFileTypeMPEG4]) {
        _assetExportSession.outputFileType = supportedFileTypes.firstObject;
    }
    
    if ([[NSFileManager defaultManager] fileExistsAtPath:outputPath]) {
        [[NSFileManager defaultManager] removeItemAtPath:outputPath error:nil];
    }
    
    //监听进入后台通知;视频导出过程中如果enterBackground则导出会中断，所以这里在导出之前保证进入后台也会一直处于active的状态
//    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(applicationEnterBackground) name:UIApplicationDidEnterBackgroundNotification object:nil];
    
//    _progressHUD = [MBProgressHUD showHUDAddedTo:[UIApplication sharedApplication].keyWindow animated:YES];
//    _progressHUD.detailsLabel.text = [NSString stringWithFormat:@"%@ 0%%",@"progress"];
//
//    _progressTimer = [NSTimer scheduledTimerWithTimeInterval:0.3 target:[YYWeakProxy proxyWithTarget:self] selector:@selector(updateExportProgress) userInfo:nil repeats:YES];
//    [_progressTimer fire];
    
    [_assetExportSession exportAsynchronouslyWithCompletionHandler:^{
//        dispatch_async(dispatch_get_main_queue(), ^{
//            [MBProgressHUD hideHUDForView:[UIApplication sharedApplication].keyWindow animated:YES];
//        });
        //导出后销毁保持后台运行的定时器并移除通知
//        if (_timer) {
//            [_timer invalidate];
//            _timer = nil;
//        }
//        [[NSNotificationCenter defaultCenter] removeObserver:self name:UIApplicationDidEnterBackgroundNotification object:nil];
        
        NSLog(@"视频导出完成 status = %ld",(long)_assetExportSession.status);
        if (_assetExportSession.status == AVAssetExportSessionStatusCompleted) {
            NSLog(@"outputURL = %@, newVideoFileSize = %.2fM",outputURL,[[NSFileManager defaultManager] attributesOfItemAtPath:outputPath error:nil].fileSize*1.0/(1024*1024));
//            if (completion) {
//                completion(outputURL,_assetExportSession.error);
//            }
            UISaveVideoAtPathToSavedPhotosAlbum(outputPath,self,nil,nil);
        } else if (_assetExportSession.status == AVAssetExportSessionStatusFailed) {
            if (_assetExportSession.error.localizedFailureReason.length > 0) {
                NSLog(@"_assetExportSession.error.localizedFailureReason = %@",_assetExportSession.error.localizedFailureReason);
            } else {
                NSLog(@"failed");
            }
            NSLog(@"error = %@",_assetExportSession.error);
        } else if (_assetExportSession.status == AVAssetExportSessionStatusCancelled) {
            NSLog(@"AVAssetExportSessionStatusCancelled");
        } else if (_assetExportSession.status == AVAssetExportSessionStatusExporting) {
            NSLog(@"AVAssetExportSessionStatusExporting, progress = %.f",_assetExportSession.progress);
        } else if (_assetExportSession.status == AVAssetExportSessionStatusWaiting) {
            NSLog(@"AVAssetExportSessionStatusWaiting");
        } else if (_assetExportSession.status == AVAssetExportSessionStatusUnknown) {
            NSLog(@"AVAssetExportSessionStatusUnknown");
        }
    }];
}

/*
#pragma mark - Navigation

// In a storyboard-based application, you will often want to do a little preparation before navigation
- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    // Get the new view controller using [segue destinationViewController].
    // Pass the selected object to the new view controller.
}
*/

@end
