//
//  HPVideoPlayerCell.m
//  hapi
//
//  Created by HeMeng on 2020/3/1.
//  Copyright © 2020 youxi. All rights reserved.
//

#import "HPVideoPlayerCell.h"
#import "HPAVPlayerView.h"

@interface HPVideoPlayerCell ()
@property (nonatomic, strong) HPAVPlayerView *playerView;
@property (nonatomic, strong) UILabel *rowLabel;
@end

@implementation HPVideoPlayerCell

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        [self initSubviews];
    }
    return self;
}

- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
    [self initSubviews];
}

- (void)initSubviews {
    self.playerView = [[HPAVPlayerView alloc] initWithFrame:self.contentView.bounds];
    [self.contentView addSubview:_playerView];
    
    self.rowLabel = [[UILabel alloc] initWithFrame:CGRectMake(100, 100, 100, 100)];
    _rowLabel.font = [UIFont systemFontOfSize:30];
    _rowLabel.textColor = [UIColor whiteColor];
    [self.contentView addSubview:_rowLabel];
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

- (void)configureCellWithRow:(NSInteger)row {
    _rowLabel.text = [@(row) stringValue];
}

@end
