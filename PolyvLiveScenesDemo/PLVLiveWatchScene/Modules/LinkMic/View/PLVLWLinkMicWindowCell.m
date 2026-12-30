//
//  PLVLWLinkMicWindowCell.m
//  PolyvLiveScenesDemo
//
//  Created by Dhan on 2025/1/22.
//  Copyright © 2025 PLV. All rights reserved.
//

#import "PLVLWLinkMicWindowCell.h"
#import "PLVRoomData.h"
#import <PLVFoundationSDK/PLVFoundationSDK.h>
#import <PLVLiveScenesSDK/PLVConsoleLogger.h>

@interface PLVLWLinkMicWindowCell ()

#pragma mark 数据
@property (nonatomic, weak) PLVLinkMicOnlineUser * userModel;

#pragma mark UI
@property (nonatomic, strong) UIView * contentBackgroudView;      // 内容背景视图
@property (nonatomic, strong) PLVLWLinkMicWindowCellContentView *rtcContentView; // 负责展示rtc、各种控件的视图

@end

@implementation PLVLWLinkMicWindowCell

#pragma mark - [ Life Period ]
- (void)dealloc{
    PLV_LOG_INFO(PLVConsoleLogModuleTypeLinkMic,@"%s",__FUNCTION__);
}

- (instancetype)initWithFrame:(CGRect)frame{
    if (self = [super initWithFrame:frame]) {
        [self setupUI];
    }
    return self;
}

- (void)layoutSubviews{
    [super layoutSubviews];

    self.contentBackgroudView.frame = self.contentView.bounds;
    self.contentBackgroudView.layer.cornerRadius = 8.0;
    self.contentBackgroudView.layer.masksToBounds = YES;
    // 无论当前是 rtcContentView 还是外部视图（如 PPT），都需在 layout 时更新 frame，
    // 否则首次 cellForItem 时 bounds 为 (0,0,0,0) 会导致外部视图看不见
    for (UIView *subview in self.contentBackgroudView.subviews) {
        subview.frame = self.contentBackgroudView.bounds;
    }
}

#pragma mark - [ Public Methods ]
- (void)setModel:(PLVLinkMicOnlineUser *)userModel roomData:(nonnull PLVRoomData *)roomData{
    /// 设置 数据模型
    self.userModel = userModel;
    [self.rtcContentView setModel:userModel roomData:roomData];
}

- (void)switchToShowDefaultRtcContentView {
    for (UIView *subview in [self.contentBackgroudView.subviews copy]) {
        [subview removeFromSuperview];
    }
    [self.contentBackgroudView addSubview:self.rtcContentView];
    self.rtcContentView.frame = self.contentBackgroudView.bounds;
    self.rtcContentView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    self.rtcContentView.showInWindowCell = YES;
}

- (void)switchToShowExternalContentView:(UIView *)externalContentView {
    if (!externalContentView) {
        return;
    }
    for (UIView *subview in [self.contentBackgroudView.subviews copy]) {
        [subview removeFromSuperview];
    }
    [self.contentBackgroudView addSubview:externalContentView];
    externalContentView.frame = self.contentBackgroudView.bounds;
    externalContentView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    [externalContentView setNeedsLayout];
    [externalContentView layoutIfNeeded];
    self.rtcContentView.showInWindowCell = NO;
    // 若 externalContentView 本身是一个 PLVLWLinkMicWindowCellContentView（例如主讲画面被交换到 windowView 时），
    // 需要显式标记为 showInWindowCell=YES，以恢复昵称、麦克风图标等控件的显示，避免仅剩占位图或画面空白。
    if ([externalContentView isKindOfClass:[PLVLWLinkMicWindowCellContentView class]]) {
        PLVLWLinkMicWindowCellContentView *contentView = (PLVLWLinkMicWindowCellContentView *)externalContentView;
        contentView.showInWindowCell = YES;
    }
}

#pragma mark - [ Private Methods ]
#pragma mark UI
- (void)setupUI{
    // 添加 视图
    [self.contentView addSubview:self.contentBackgroudView];
    // 默认rtc视图
    [self.contentBackgroudView addSubview:self.rtcContentView];
}

#pragma mark Getter
- (PLVLWLinkMicWindowCellContentView *)rtcContentView{
    if (!_rtcContentView) {
        _rtcContentView = [[PLVLWLinkMicWindowCellContentView alloc] init];
        _rtcContentView.clipsToBounds = YES;
        _rtcContentView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
        _rtcContentView.showInWindowCell = YES;
    }
    return _rtcContentView;
}

- (UIView *)contentBackgroudView{
    if (!_contentBackgroudView) {
        _contentBackgroudView = [[UIView alloc]init];
        _contentBackgroudView.clipsToBounds = YES;
    }
    return _contentBackgroudView;
}

@end
