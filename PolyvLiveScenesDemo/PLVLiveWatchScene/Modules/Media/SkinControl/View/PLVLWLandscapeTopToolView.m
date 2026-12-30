//
//  PLVLWLandscapeTopToolView.m
//  PolyvLiveScenesDemo
//
//  Created by polyv on 2025/4/23.
//  Copyright © 2025 PLV. All rights reserved.
//

#import "PLVLWLandscapeTopToolView.h"
#import "PLVLWUtils.h"
#import "PLVLWLandscapeWidgetView.h"

@interface PLVLWLandscapeTopToolView ()

@property (nonatomic, strong) UIView *anchorInfoContainer;
@property (nonatomic, strong) UIView *topToolContainer;

@property (nonatomic, strong) UIButton *playRateButton;
@property (nonatomic, strong) UIButton *qualityButton;
@property (nonatomic, strong) UIButton *moreButton;

@property (nonatomic, assign) BOOL isPlaying;
@property (nonatomic, assign) BOOL isDanmuOpen;


@end

@implementation PLVLWLandscapeTopToolView

#pragma mark - [Life Cycle]

- (instancetype)initWithFrame:(CGRect)frame{
    if (self = [super initWithFrame:frame]){
        [self setupModule];
        [self setupUI];
    }
    return self;
}

- (void)layoutSubviews{
    [super layoutSubviews];

    [self updateUI];
}

/// 初始化UI
- (void)setupUI{
    // 主播信息
    [self addSubview:self.anchorInfoContainer];
    // 顶部菜单栏 （邀请榜 分会场 关注）
    [self addSubview:self.topToolContainer];

    // 功能按钮
    [self addSubview:self.moreButton];
    [self addSubview:self.playRateButton];
    [self addSubview:self.qualityButton];

    // 互动栏
    [self addSubview:self.interactWidgetView];
}

/// 更新UI布局
- (void)updateUI{
    CGFloat buttonSize = 36.0;
    CGFloat buttonSpacing = 16.0;
    CGFloat start_x = 60.0;
    CGFloat start_y = 20;

    // 主播信息
    start_x = 60;
    self.anchorInfoContainer.frame = CGRectMake(start_x, 20, 300, 36);

    // 顶部工具
    start_y = CGRectGetMaxY(self.anchorInfoContainer.frame) + 5;
    self.topToolContainer.frame = CGRectMake(start_x, start_y, 200, 20);

    // 更多按钮
    start_y = 20;
    start_x = (self.bounds.size.width - buttonSize - start_x);
    self.moreButton.frame = CGRectMake(start_x,
                                      start_y,
                                      buttonSize,
                                      buttonSize);
    start_x = CGRectGetMinX(self.moreButton.frame) - buttonSize - buttonSpacing;
    self.qualityButton.frame = CGRectMake(start_x,
                                      start_y,
                                      buttonSize,
                                      buttonSize);

    start_x = CGRectGetMinX(self.qualityButton.frame) - buttonSize - buttonSpacing;
    self.playRateButton.frame = CGRectMake(start_x,
                                      start_y,
                                      buttonSize,
                                      buttonSize);

    start_x = CGRectGetMaxX(self.topToolContainer.frame) + 60;
    start_y = self.bounds.size.height - 36;
    self.interactWidgetView.frame = CGRectMake(start_x,
                                              start_y,
                                              220,
                                              36);
}

/// 初始化业务模块
- (void)setupModule{

}

#pragma mark - [Override]

#pragma mark - [Public Method]

- (void)addAnchorInfoView:(UIView *)view{
    [self.anchorInfoContainer addSubview:view];
    view.frame = CGRectMake(0, 0, view.bounds.size.width, view.bounds.size.height);

}

- (void)addTopToolView:(UIView *)view{
    [self.topToolContainer addSubview:view];
    view.frame = CGRectMake(0, 0, view.bounds.size.width, view.bounds.size.height);

}

- (void)updatePlayRateTitle:(NSString *)title {
    if (title.length > 0) {
        [self.playRateButton setTitle:title forState:UIControlStateNormal];
    }
}

- (void)updateQualityTitle:(NSString *)title {
    if (title.length > 0) {
        [self.qualityButton setTitle:title forState:UIControlStateNormal];
    }
}

- (void)setPlayRateButtonHidden:(BOOL)hidden {
    self.playRateButton.hidden = hidden;
}

#pragma mark - [Private Method]

#pragma mark Getter & Setter

- (PLVLWLandscapeWidgetView *)interactWidgetView{
    if (!_interactWidgetView){
        _interactWidgetView = [[PLVLWLandscapeWidgetView alloc] init];
        _interactWidgetView.delegate = self;
    }
    return _interactWidgetView;
}

- (UIView *)anchorInfoContainer{
    if (!_anchorInfoContainer){
        _anchorInfoContainer = [[UIView alloc] init];
    }
    return _anchorInfoContainer;
}

- (UIView *)topToolContainer{
    if (!_topToolContainer){
        _topToolContainer = [[UIView alloc] init];
    }
    return _topToolContainer;
}

- (UIButton *)moreButton {
    if (!_moreButton) {
        _moreButton = [UIButton buttonWithType:UIButtonTypeCustom];
        [_moreButton setImage:[PLVLWUtils imageForWatchResource:@"plvlw_skin_more_icon"] forState:UIControlStateNormal];
        [_moreButton addTarget:self action:@selector(moreButtonAction) forControlEvents:UIControlEventTouchUpInside];
    }
    return _moreButton;
}

- (UIButton *)playRateButton {
    if (!_playRateButton) {
        _playRateButton = [UIButton buttonWithType:UIButtonTypeCustom];
        [_playRateButton setTitle:@"1.0x" forState:UIControlStateNormal];
        [_playRateButton setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
        _playRateButton.titleLabel.font = [UIFont systemFontOfSize:14.0];
        _playRateButton.backgroundColor = [UIColor colorWithWhite:0 alpha:0.5];
        _playRateButton.layer.cornerRadius = 4.0;
        _playRateButton.layer.masksToBounds = YES;
        [_playRateButton addTarget:self
                          action:@selector(playRateButtonAction)
                forControlEvents:UIControlEventTouchUpInside];
    }
    return _playRateButton;
}

- (UIButton *)qualityButton {
    if (!_qualityButton) {
        _qualityButton = [UIButton buttonWithType:UIButtonTypeCustom];
        [_qualityButton setTitle:@"高清" forState:UIControlStateNormal];
        [_qualityButton setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
        _qualityButton.titleLabel.font = [UIFont systemFontOfSize:14.0];
        _qualityButton.backgroundColor = [UIColor colorWithWhite:0 alpha:0.5];
        _qualityButton.layer.cornerRadius = 4.0;
        _qualityButton.layer.masksToBounds = YES;
        [_qualityButton addTarget:self
                         action:@selector(qualityButtonAction)
               forControlEvents:UIControlEventTouchUpInside];
    }
    return _qualityButton;
}

#pragma mark - Action

- (void)backButtonAction {
//    if ([self.delegate respondsToSelector:@selector(landscapeSkinViewBackButtonClicked)]) {
//        [self.delegate landscapeSkinViewBackButtonClicked];
//    }
}

- (void)moreButtonAction {
    if (self.delegate && [self.delegate respondsToSelector:@selector(plvLWLandscapeTopToolView:didTapMoreButton:)]) {
        [self.delegate plvLWLandscapeTopToolView:self didTapMoreButton:self.moreButton];
    }
}

- (void)playRateButtonAction {
    if (self.delegate && [self.delegate respondsToSelector:@selector(plvLWLandscapeTopToolView:didTapPlayRateButton:)]) {
        [self.delegate plvLWLandscapeTopToolView:self didTapPlayRateButton:self.playRateButton];
    }
}

- (void)qualityButtonAction {
    if (self.delegate && [self.delegate respondsToSelector:@selector(plvLWLandscapeTopToolView:didTapQualityButton:)]) {
        [self.delegate plvLWLandscapeTopToolView:self didTapQualityButton:self.qualityButton];
    }
}


#pragma mark - [Event]
#pragma mark Action

#pragma mark - [Delegate]

@end
