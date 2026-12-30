//
//  PLVLWTopToolPopupContentView.m
//  PolyvLiveScenesDemo
//
//  Created by polyv on 2025/1/8.
//  Copyright © 2025 PLV. All rights reserved.
//

#import "PLVLWTopToolPopupContentView.h"
#import "PLVLWMultiMeetingViewController.h"
#import "PLVLWDescViewController.h"
#import "PLVRoomData.h"
#import "PLVLWUtils.h"

@interface PLVLWTopToolPopupContentView ()
@property (nonatomic, strong) UIView *contentView;

@property (nonatomic, strong) PLVLWMultiMeetingViewController *meetingVC;
@property (nonatomic, strong) PLVLWDescViewController *liveInfoVC;

@property (nonatomic, assign) PLVRoomData *roomData;
@property (nonatomic, assign) BOOL isPortraitMode;
@end

@implementation PLVLWTopToolPopupContentView

#pragma mark -- lifecyle

- (void)layoutSubviews {
    [super layoutSubviews];

    CGFloat start_x = 16;
    CGFloat start_y = 0;
    // 标题居中，距顶部16pt
    self.titleLabel.frame = CGRectMake(start_x, start_y, self.bounds.size.width -2*start_x, 44);

    // 关闭按钮位于右侧，距右边距16pt，与标题垂直居中对齐
    self.closeButton.frame = CGRectMake(self.bounds.size.width - 16 - 24,(44- 24)/2, 24, 24);

    // content view
    start_y = CGRectGetMaxY(self.titleLabel.frame);
    self.contentView.frame = CGRectMake(0, start_y, self.bounds.size.width , self.bounds.size.height - CGRectGetHeight(self.titleLabel.frame));
}

#pragma mark init --
- (instancetype)initWithRoomData:(PLVRoomData *)roomData {
    return [self initWithRoomData:roomData isPortraitMode:YES];
}

- (instancetype)initWithRoomData:(PLVRoomData *)roomData isPortraitMode:(BOOL)isPortraitMode {
    if (self = [super init]) {
        self.roomData = roomData;
        self.isPortraitMode = isPortraitMode;
        [self setupUI];
    }
    return self;
}

- (void)setupUI {
    self.backgroundColor = [UIColor whiteColor];

    // 设置圆角
    self.layer.cornerRadius = 12.0;
    self.layer.maskedCorners = kCALayerMinXMinYCorner | kCALayerMaxXMinYCorner;
    self.clipsToBounds = YES;

    [self addSubview:self.titleLabel];
    [self addSubview:self.contentView];
    [self addSubview:self.closeButton];
}

#pragma mark - Getter

- (UILabel *)titleLabel {
    if (!_titleLabel) {
        _titleLabel = [[UILabel alloc] init];
        _titleLabel.text = @"直播介绍";
        _titleLabel.textColor = [UIColor blackColor];
        _titleLabel.textAlignment = NSTextAlignmentCenter;
        _titleLabel.font = [UIFont systemFontOfSize:16 weight:UIFontWeightMedium];
        [_titleLabel sizeToFit];
    }
    return _titleLabel;
}

- (UIButton *)closeButton {
    if (!_closeButton) {
        _closeButton = [UIButton buttonWithType:UIButtonTypeCustom];
        _closeButton.frame = CGRectMake(0, 0, 24, 24);
        [_closeButton setImage:[PLVLWUtils imageForWatchResource:@"plv_floatView_close_btn"] forState:UIControlStateNormal];
        [_closeButton addTarget:self action:@selector(closeButtonAction) forControlEvents:UIControlEventTouchUpInside];
    }
    return _closeButton;
}

- (UIView *)contentView{
    if (!_contentView){
        _contentView = [[UIView alloc] init];
    }

    return _contentView;
}

- (PLVLWDescViewController *)liveInfoVC{
    if (!_liveInfoVC){
        _liveInfoVC = [[PLVLWDescViewController alloc] initWithChannelInfo:self.roomData.menuInfo
                                                                   content:[self getLiveInfoContent]
                                                            isPortraitMode:self.isPortraitMode];
    }

    return _liveInfoVC;
}

- (PLVLWMultiMeetingViewController *)meetingVC{
    if (!_meetingVC){
        _meetingVC = [[PLVLWMultiMeetingViewController alloc] initWithRoomData:self.roomData];
    }

    return _meetingVC;
}


- (void)closeButtonAction {
    if (self.superview) {
        [self removeFromSuperview];
    }
}

- (NSString *)getLiveInfoContent{
    NSString *content = @"";
    NSArray<PLVLiveVideoChannelMenu *> *data = self.roomData.menuInfo.channelMenus;
    if ([data isKindOfClass:[NSArray class]] && data.count > 0){
        for (PLVLiveVideoChannelMenu *menu in data){
            if ([menu.menuType isEqualToString:@"desc"]){
                content = menu.content;
                break;
            }
        }
    }
    return content;
}

#pragma mark --
- (void)showWithType:(PLVLWTopToolPopupType)type{
    for (UIView *sub in self.contentView.subviews){
        [sub removeFromSuperview];
    }

    if (type == PLVLWTopToolPopupTypeLiveInfo) {
        self.titleLabel.text = @"直播介绍";
        [self.contentView addSubview:self.liveInfoVC.view];
        self.liveInfoVC.view.frame = self.contentView.bounds;
    } else if (type == PLVLWTopToolPopupTypeMeetings) {
        self.titleLabel.text = @"选择分会场";
        [self.contentView addSubview:self.meetingVC.view];
        self.meetingVC.view.frame = self.contentView.bounds;
    }
}

- (void)updateLiveStatus:(PLVLWLiveStatus)liveStatus {
    if (_liveInfoVC) {
        [self.liveInfoVC updateLiveStatus:liveStatus];
    }
}

@end
