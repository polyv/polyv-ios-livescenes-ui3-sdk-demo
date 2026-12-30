//
//  PLVLWLinkMicWindowCellContentView.m
//  PolyvLiveScenesDemo
//
//  Created by Dhan on 2025/1/22.
//  Copyright © 2025 PLV. All rights reserved.
//

#import "PLVLWLinkMicWindowCellContentView.h"
#import "PLVRoomData.h"
#import "PLVLWLinkMicCanvasView.h"
#import "PLVLinkMicOnlineUser+LW.h"
#import "PLVLWUtils.h"
#import "PLVMultiLanguageManager.h"
#import <PLVFoundationSDK/PLVFoundationSDK.h>
#import <PLVLiveScenesSDK/PLVConsoleLogger.h>

@interface PLVLWLinkMicWindowCellContentView ()

#pragma mark 数据
@property (nonatomic, weak) PLVLinkMicOnlineUser * userModel;
@property (nonatomic, copy, readwrite, nullable) NSString *linkMicUserId;
@property (nonatomic, assign, readonly) BOOL isOnlyAudio;
@property (nonatomic, weak) PLVRoomData *roomData;

#pragma mark UI
@property (nonatomic, strong) UIView * contentBackgroudView;      // 内容背景视图 (负责承载 RTC画面；直接决定了'内容画面'在Cell中的布局、图层、圆角)
@property (nonatomic, strong) CAGradientLayer * shadowLayerLeft;  // 左边阴影背景 (负责展示 阴影背景)
@property (nonatomic, strong) CAGradientLayer * shadowLayer;      // 阴影背景   (负责展示 阴影背景)
@property (nonatomic, strong) UIButton * micButton;               // 麦克风按钮 (负责展示 不同状态下的麦克风图标)
@property (nonatomic, strong) UILabel * nicknameLabel;            // 昵称文本框 (负责展示 用户昵称)

@end

@implementation PLVLWLinkMicWindowCellContentView

#pragma mark - [ Life Period ]
- (void)dealloc{
    PLV_LOG_INFO(PLVConsoleLogModuleTypeLinkMic,@"%s",__FUNCTION__);
}

- (instancetype)init {
    if (self = [super init]) {
        [self setupUI];
        self.showInWindowCell = YES;
    }
    return self;
}

- (void)layoutSubviews{
    [super layoutSubviews];
    CGFloat cellWidth = CGRectGetWidth(self.bounds);
    CGFloat cellHeight = CGRectGetHeight(self.bounds);

    self.contentBackgroudView.frame = self.bounds;
    self.contentBackgroudView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    // 显式同步 contentBackgroudView 内子视图（canvasView 等）的 frame：
    // canvasView 在 setModel: 时以 contentBackgroudView.bounds=CGRectZero 加入，
    // autoresizing 从零扩展行为 undefined，子视图可能短暂保持零尺寸导致画面压缩；
    // 每次 layoutSubviews 时显式更新可保证布局正确。
    for (UIView *contentSubview in self.contentBackgroudView.subviews) {
        contentSubview.frame = self.contentBackgroudView.bounds;
    }

    // CAGradientLayer 属性变化受 Core Animation 隐式事务管理：视图从小窗格移到主屏时，
    // frame 跳变会被 CA 自动动画化，渐变层从格子底部滑向主屏底部，形似底部工具栏冒出的残影。
    // 关闭隐式动画确保 frame 即时到位，不产生 CA 动画。
    [CATransaction begin];
    [CATransaction setDisableActions:YES];
    self.shadowLayerLeft.frame = CGRectMake(0, 0, 16.0, cellHeight);
    self.shadowLayer.frame = CGRectMake(0, cellHeight - 24.0, cellWidth, 24.0);
    [CATransaction commit];

    CGFloat micButtonSize = 16.0;
    self.micButton.frame = CGRectMake(4.0, cellHeight - 4.0 - micButtonSize, micButtonSize, micButtonSize);

    CGFloat nicknameLabelHeight = 16.0;
    CGFloat nicknameLabelOriginX = CGRectGetMaxX(self.micButton.frame);
    CGFloat nicknameLabelRightInset = 4.0;
    CGFloat nicknameLabelWidth = MAX(0.0, cellWidth - nicknameLabelOriginX - nicknameLabelRightInset);
    self.nicknameLabel.frame = CGRectMake(nicknameLabelOriginX,
                                          cellHeight - 4.0 - nicknameLabelHeight,
                                          nicknameLabelWidth,
                                          nicknameLabelHeight);

    [self windowCellCornerShow];
}

#pragma mark - [ Public Methods ]
- (void)setModel:(PLVLinkMicOnlineUser *)userModel roomData:(nonnull PLVRoomData *)roomData{
    // 设置
    /// 数据模型
    self.userModel = userModel;
    self.linkMicUserId = userModel.linkMicUserId;
    self.roomData = roomData;

    /// 昵称文本
    NSString * actor = [PLVFdUtil checkStringUseable:userModel.actor] ? [NSString stringWithFormat:@"%@-",userModel.actor] : @"";
    self.nicknameLabel.text = [PLVFdUtil checkStringUseable:userModel.nickname] ? [NSString stringWithFormat:@"%@%@",actor,userModel.nickname] : [NSString stringWithFormat:@"unknown%@",userModel.linkMicUserId];

    /// 麦克风图标
    self.micButton.selected = !userModel.currentMicOpen;
    __weak typeof(self) weakSelf = self;
    userModel.micOpenChangedBlock = ^(PLVLinkMicOnlineUser * _Nonnull onlineUser) {
        if ([onlineUser.linkMicUserId isEqualToString:weakSelf.userModel.linkMicUserId]) {
            weakSelf.micButton.selected = !onlineUser.currentMicOpen;
        }
    };

    /// 摄像画面
    [self contentBackgroudViewAddView:userModel.canvasView];
    [userModel.canvasView rtcViewShow:userModel.currentCameraShouldShow];
    if (self.isOnlyAudio && userModel.isRealMainSpeaker) {
        [userModel.canvasView setSplashImageWithURLString:roomData.menuInfo.splashImg];
        [userModel.canvasView rtcViewShow:NO];
    }
    userModel.cameraShouldShowChangedBlock = ^(PLVLinkMicOnlineUser * _Nonnull onlineUser) {
        [onlineUser.canvasView rtcViewShow:onlineUser.currentCameraShouldShow];
    };

    /// 音量
    [self setMicButtonNormalImageWithVolume:userModel.currentVolume];
    userModel.volumeChangedBlock = ^(PLVLinkMicOnlineUser * _Nonnull onlineUser) {
        if ([onlineUser.linkMicUserId isEqualToString:weakSelf.userModel.linkMicUserId]) {
            [weakSelf setMicButtonNormalImageWithVolume:onlineUser.currentVolume];
        }
    };

    [self updateControlShowStatus];
}

#pragma mark - [ Private Methods ]
- (UIImage *)getImageWithName:(NSString *)imageName{
    // LW 场景使用通用的图片资源方法
    return [PLVLWUtils imageForWatchResource:imageName];
}

- (void)contentBackgroudViewAddView:(UIView *)contentView{
    if (!contentView) {
        return;
    }
    for (UIView *subview in [self.contentBackgroudView.subviews copy]) {
        [subview removeFromSuperview];
    }
    contentView.frame = self.contentBackgroudView.bounds;
    contentView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    [self.contentBackgroudView addSubview:contentView];
}

- (void)setMicButtonNormalImageWithVolume:(CGFloat)micVolume{
    int volumeLevel = ((int)(micVolume * 100 / 10)) * 10;
    NSString * micImageName = [NSString stringWithFormat:@"plvlw_linkmic_mic_volume_%d",volumeLevel];
    [self.micButton setImage:[self getImageWithName:micImageName] forState:UIControlStateNormal];
}

- (void)windowCellCornerShow{
    self.contentBackgroudView.layer.cornerRadius = 8.0;
}

- (void)updateControlShowStatus {
    BOOL showControl = self.showInWindowCell || self.userModel.userType != PLVSocketUserTypeTeacher;
    self.nicknameLabel.hidden = !showControl;
    self.micButton.hidden = !showControl;
    self.shadowLayerLeft.hidden = !self.showInWindowCell;
    self.shadowLayer.hidden = !self.showInWindowCell;
}

#pragma mark UI
- (void)setupUI{
    // 添加 视图
    [self addSubview:self.contentBackgroudView];
    [self.layer addSublayer:self.shadowLayerLeft];
    [self.layer addSublayer:self.shadowLayer];
    [self addSubview:self.micButton];
    [self addSubview:self.nicknameLabel];
}

#pragma mark Getter
- (UIView *)contentBackgroudView{
    if (!_contentBackgroudView) {
        _contentBackgroudView = [[UIView alloc]init];
        _contentBackgroudView.clipsToBounds = YES;
    }
    return _contentBackgroudView;
}

- (CAGradientLayer *)shadowLayerLeft{
    if (!_shadowLayerLeft) {
        _shadowLayerLeft = [CAGradientLayer layer];
        _shadowLayerLeft.startPoint = CGPointMake(0, 0.5);
        _shadowLayerLeft.endPoint = CGPointMake(1, 0.5);
        _shadowLayerLeft.colors = @[(__bridge id)[UIColor colorWithRed:0/255.0 green:0/255.0 blue:0/255.0 alpha:0.1].CGColor, (__bridge id)[UIColor colorWithRed:0/255.0 green:0/255.0 blue:0/255.0 alpha:0.0].CGColor];
        _shadowLayerLeft.locations = @[@(0), @(1.0f)];
    }
    return _shadowLayerLeft;
}

- (CAGradientLayer *)shadowLayer{
    if (!_shadowLayer) {
        _shadowLayer = [CAGradientLayer layer];
        _shadowLayer.startPoint = CGPointMake(0.5, 0);
        _shadowLayer.endPoint = CGPointMake(0.5, 1);
        _shadowLayer.colors = @[(__bridge id)[UIColor colorWithRed:0/255.0 green:0/255.0 blue:0/255.0 alpha:0.0].CGColor, (__bridge id)[UIColor colorWithRed:0/255.0 green:0/255.0 blue:0/255.0 alpha:0.7].CGColor];
        _shadowLayer.locations = @[@(0), @(1.0f)];
    }
    return _shadowLayer;
}

- (UIButton *)micButton{
    if (!_micButton) {
        _micButton = [UIButton buttonWithType:UIButtonTypeCustom];
        [_micButton setImage:[self getImageWithName:@"plvlw_linkmic_window_mic_open"] forState:UIControlStateNormal];
        [_micButton setImage:[self getImageWithName:@"plvlw_linkmic_window_mic_close"] forState:UIControlStateSelected];
    }
    return _micButton;
}

- (UILabel *)nicknameLabel{
    if (!_nicknameLabel) {
        _nicknameLabel = [[UILabel alloc]init];
        _nicknameLabel.text = PLVLocalizedString(@"连麦人昵称");
        _nicknameLabel.textColor = [UIColor whiteColor];
        _nicknameLabel.font = [UIFont fontWithName:@"PingFangSC-Regular" size:12];
        _nicknameLabel.numberOfLines = 1;
        _nicknameLabel.lineBreakMode = NSLineBreakByTruncatingTail;
    }
    return _nicknameLabel;
}

- (BOOL)isOnlyAudio {
    return self.roomData.channelInfo.isOnlyAudio;
}

- (void)setShowInWindowCell:(BOOL)showInWindowCell {
    _showInWindowCell = showInWindowCell;
    [self updateControlShowStatus];
}

@end
