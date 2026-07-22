//
//  HEPlayerListViewController.m
//  HESwiftProject
//
//  Created by HeMeng on 2021/3/4.
//  Copyright © 2021 hemeng. All rights reserved.
//

#import "HEPlayerListViewController.h"
#import "HPVideoPlayerCell.h"
#import <AVFoundation/AVFoundation.h>
#import <YYKit.h>

@interface HEPlayerListViewController ()<UITableViewDataSource, UITableViewDelegate>
@property (nonatomic, strong) NSMutableArray *dataArray;
@property (nonatomic, strong) NSMutableArray *colorArray;
@property (nonatomic, assign) NSInteger currentIndex;
@property (nonatomic, strong) UITableView *tableView;
@property (nonatomic, strong) NSMutableArray *videoArray;
@property (nonatomic, strong) AVPlayerLayer *playerLayer;
@property (nonatomic, strong) NSMutableArray *playerArray;
@end

static NSString *const VideoPlayerCellID = @"VideoPlayerCellID";

@implementation HEPlayerListViewController

#pragma mark - Life Cycle
- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    
    _videoArray = @[@"https://stream7.iqilu.com/10339/upload_transcode/202002/18/20200218114723HDu3hhxqIT.mp4",@"https://stream7.iqilu.com/10339/upload_transcode/202002/18/20200218093206z8V1JuPlpe.mp4",@"https://stream7.iqilu.com/10339/article/202002/18/2fca1c77730e54c7b500573c2437003f.mp4",@"https://stream7.iqilu.com/10339/upload_transcode/202002/18/20200218025702PSiVKDB5ap.mp4",@"https://stream7.iqilu.com/10339/upload_transcode/202002/18/202002181038474liyNnnSzz.mp4",@"https://stream7.iqilu.com/10339/article/202002/18/02319a81c80afed90d9a2b9dc47f85b9.mp4",@"http://stream4.iqilu.com/ksd/video/2020/02/17/c5e02420426d58521a8783e754e9f4e6.mp4",@"http://stream4.iqilu.com/ksd/video/2020/02/17/87d03387a05a0e8aa87370fb4c903133.mp4",@"https://stream7.iqilu.com/10339/article/202002/17/c292033ef110de9f42d7d539fe0423cf.mp4",@"http://stream4.iqilu.com/ksd/video/2020/02/17/97e3c56e283a10546f22204963086f65.mp4"].mutableCopy;
    _playerArray = @[].mutableCopy;
    for (NSString *videoUrl in _videoArray) {
        AVPlayerItem *item = [AVPlayerItem playerItemWithURL:[NSURL URLWithString:videoUrl]];
        [item addObserver:self forKeyPath:@"loadedTimeRanges" options:NSKeyValueObservingOptionNew context:nil];
        [item addObserver:self forKeyPath:@"status" options:NSKeyValueObservingOptionNew context:nil];
        AVPlayer *player = [AVPlayer playerWithPlayerItem:item];
        [_playerArray addObject:player];
    }
    _playerLayer = [[AVPlayerLayer alloc] init];
    _playerLayer.frame = CGRectMake(0, 0, kScreenWidth, kScreenHeight);
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(playToEnd:) name:AVPlayerItemDidPlayToEndTimeNotification object:nil];
     
    self.dataArray = @[@"0",@"1",@"2",@"3",@"4",@"5",@"6",@"7",@"8",@"9"].mutableCopy;
    self.colorArray = @[[UIColor redColor],[UIColor yellowColor],[UIColor orangeColor],[UIColor greenColor],[UIColor cyanColor],[UIColor blueColor],[UIColor purpleColor],[UIColor lightGrayColor],[UIColor grayColor],[UIColor orangeColor]].mutableCopy;
    [self initTableView];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(statusBarTouchBegin) name:@"StatusBarTouchBeginNotification" object:nil];
}

- (void)dealloc {
    [self removeObserver:self forKeyPath:@"currentIndex"];
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}


#pragma mark - Setup Views
- (void)initTableView {
    _tableView = [[UITableView alloc] initWithFrame:CGRectMake(0, -kScreenHeight, kScreenWidth, kScreenHeight*3) style:UITableViewStylePlain];
    _tableView.contentInset = UIEdgeInsetsMake(kScreenHeight, 0, kScreenHeight, 0);
    _tableView.backgroundColor = [UIColor blackColor];
    _tableView.estimatedRowHeight = self.view.frame.size.height;
    _tableView.rowHeight = self.view.frame.size.height;
    _tableView.delegate = self;
    _tableView.dataSource = self;
    _tableView.showsVerticalScrollIndicator = NO;
    _tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    [_tableView registerClass:[HPVideoPlayerCell class] forCellReuseIdentifier:VideoPlayerCellID];
    [self.view addSubview:_tableView];
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [self.tableView scrollToRowAtIndexPath:[NSIndexPath indexPathForRow:0 inSection:0] atScrollPosition:UITableViewScrollPositionMiddle
                                      animated:NO];
        [self addObserver:self forKeyPath:@"currentIndex" options:NSKeyValueObservingOptionInitial|NSKeyValueObservingOptionNew context:nil];
    });
}


#pragma mark - UITableViewDataSource & UITableViewDelegate
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return _dataArray.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    HPVideoPlayerCell *cell = [tableView dequeueReusableCellWithIdentifier:VideoPlayerCellID];
    [cell configureCellWithRow:indexPath.row];
    cell.contentView.backgroundColor = _colorArray[indexPath.row];
    return cell;
}


#pragma mark - UIScrollViewDelegate
- (void)scrollViewDidEndDragging:(UIScrollView *)scrollView willDecelerate:(BOOL)decelerate {
    dispatch_async(dispatch_get_main_queue(), ^{
        CGPoint point = [scrollView.panGestureRecognizer translationInView:scrollView];
        scrollView.panGestureRecognizer.enabled = NO;//UITableView禁止响应其他滑动手势
        if (point.y < -kScreenHeight/2 && self->_currentIndex < self->_dataArray.count-1) {
            self.currentIndex++;//向下滑动索引递增
        } else if (point.y > kScreenHeight/2 && self->_currentIndex > 0) {
            self.currentIndex--;//向上滑动索引递减
        }
        [UIView animateWithDuration:0.15 delay:0 options:UIViewAnimationOptionCurveEaseOut animations:^{
            [self->_tableView scrollToRowAtIndexPath:[NSIndexPath indexPathForRow:self->_currentIndex inSection:0] atScrollPosition:UITableViewScrollPositionMiddle animated:NO];
        } completion:^(BOOL finished) {
            scrollView.panGestureRecognizer.enabled = YES;
        }];
    });
}


#pragma mark - KVO
- (void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary<NSKeyValueChangeKey,id> *)change context:(void *)context {
    if ([keyPath isEqualToString:@"currentIndex"]) {
        int currentIndex = [[change objectForKeyedSubscript:@"new"] intValue];
        NSLog(@"currentIndex = %d",currentIndex);
        [self updateVideo];
    }
    if ([keyPath isEqualToString:@"loadedTimeRanges"]) {
        AVPlayerItem *item = object;
        NSArray *array = item.loadedTimeRanges;
        CMTimeRange timeRange = [array.firstObject CMTimeRangeValue];//本次缓冲时间范围
        float startSeconds = CMTimeGetSeconds(timeRange.start);
        float durationSeconds = CMTimeGetSeconds(timeRange.duration);
        #pragma unused(startSeconds, durationSeconds)
//        NSTimeInterval totalBuffer = startSeconds + durationSeconds;//缓冲总长度
//        NSLog(@"item = %@, 共缓冲：%.2f",item,totalBuffer);
    } else if ([keyPath isEqualToString:@"status"]) {
        AVPlayerItem *item = object;
        AVPlayerStatus status = [[change objectForKeyedSubscript:@"new"]intValue];
        NSLog(@"status = %ld, item.status = %ld",(long)status,(long)item.status);
    }
}
- (void)updateVideo {
    if (_playerLayer.superlayer) {
        [_playerLayer removeFromSuperlayer];
        [_playerLayer.player pause];
        [_playerLayer.player seekToTime:kCMTimeZero];
    }
    AVPlayer *player = (AVPlayer *)_playerArray[_currentIndex];
    _playerLayer.player = player;
    [player play];
    HPVideoPlayerCell *cell = [_tableView cellForRowAtIndexPath:[NSIndexPath indexPathForRow:_currentIndex inSection:0]];
    [cell.contentView.layer addSublayer:_playerLayer];
}
- (void)playToEnd:(NSNotification *)notification {
    
}


#pragma mark - Notification Action
- (void)statusBarTouchBegin {
    self.currentIndex = 0;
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
