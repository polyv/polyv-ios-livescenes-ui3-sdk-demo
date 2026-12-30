//
//  PLVLWMoreView.m
//  PolyvLiveScenesDemo
//
//  Created by polyv on 2025/2/18.
//  Copyright © 2025 PLV. All rights reserved.
//

#import "PLVLWMoreView.h"
#import "PLVLWMoreMenuView.h"
#import "PLVLWMoreMenuSwitchView.h"
#import "PLVLWUtils.h"
#import "PLVMultiLanguageManager.h"

@interface PLVLWMoreView () <PLVLWMoreMenuViewDelegate,
PLVLWMoreMenuSwitchViewDelegate>

/// 更多选项菜单
@property (nonatomic, strong) PLVLWMoreMenuView *menuView;
/// 清晰度选项
@property (nonatomic, strong) PLVLWMoreMenuSwitchView *qualitySwitchView;
/// 线路选项
@property (nonatomic, strong) PLVLWMoreMenuSwitchView *lineSwitchView;
/// 倍速选项
@property (nonatomic, strong) PLVLWMoreMenuSwitchView *playRateSwitchView;
/// 语言切换
@property (nonatomic, strong) PLVLWMoreMenuSwitchView *languageSwitchView;

@property (nonatomic, strong) UIView *gestureView;

@end

@implementation PLVLWMoreView

#pragma mark - Private

- (CGRect)plvlw_switchViewFrameWithPortraitHeight:(CGFloat)portraitHeight {
    BOOL fullScreen = [UIScreen mainScreen].bounds.size.width > [UIScreen mainScreen].bounds.size.height;
    CGFloat width = fullScreen ? self.bounds.size.height : self.bounds.size.width;
    CGFloat height = fullScreen ? self.bounds.size.height : portraitHeight;
    CGFloat start_x = fullScreen ? self.bounds.size.width - width : 0;
    CGFloat start_y = fullScreen ? 0 : self.bounds.size.height - height;
    return CGRectMake(start_x, start_y, width, height);
}

- (void)plvlw_updateSwitchViewLayout:(PLVLWMoreMenuSwitchView *)switchView portraitHeight:(CGFloat)portraitHeight {
    if (!switchView) {
        return;
    }
    switchView.frame = [self plvlw_switchViewFrameWithPortraitHeight:portraitHeight];
}

- (void)syncQualitySelectedIndex {
    NSArray<NSString *> *options = self.moreModel.codeRatesOptions;
    NSString *selectedCodeRate = self.moreModel.selectedCodeRate;
    if (options.count == 0 || selectedCodeRate.length == 0) {
        return;
    }

    NSUInteger selectedIndex = [options indexOfObject:selectedCodeRate];
    if (selectedIndex != NSNotFound) {
        self.qualitySwitchView.selectedIndex = selectedIndex;
    }
}

- (BOOL)plvlw_isLandscape {
    CGSize size = [UIScreen mainScreen].bounds.size;
    return size.width > size.height;
}

- (void)plvlw_addPlayRateItemToItems:(NSMutableArray<PLVLWMoreMenuItem *> *)items {
    PLVLWMoreMenuItem *playRateItem = [[PLVLWMoreMenuItem alloc] init];
    playRateItem.title = @"播放速度";
    playRateItem.iconImageName = @"plvlw_more_quality";
    [items addObject:playRateItem];
}

- (void)plvlw_addPIPItemsToItems:(NSMutableArray<PLVLWMoreMenuItem *> *)items {
    if (!self.moreModel.advertPlaying) {
        PLVLWMoreMenuItem *pipItem = [[PLVLWMoreMenuItem alloc] init];
        pipItem.title = @"小窗播放";
        pipItem.iconImageName = @"plvlw_more_pip";
        [items addObject:pipItem];
    }

    PLVLWMoreMenuItem *pipSetItem = [[PLVLWMoreMenuItem alloc] init];
    pipSetItem.title = @"播放设置";
    pipSetItem.iconImageName = @"plvlw_keyboard_btn_pipset";
    [items addObject:pipSetItem];
}

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        // Custom initialization
        [self addSubview:self.gestureView];

        self.menuView = [[PLVLWMoreMenuView alloc] init];
        self.menuView.delegate = self;
        [self addSubview:self.menuView];

        [self.menuView reloadData];
    }
    return self;
}

- (void)layoutSubviews {
    [super layoutSubviews];

    BOOL fullScreen = [UIScreen mainScreen].bounds.size.width > [UIScreen mainScreen].bounds.size.height;
    self.gestureView.frame = self.bounds;

    if (fullScreen){
        CGFloat width = self.bounds.size.height;
        CGFloat height = self.bounds.size.height;
        CGFloat start_x = self.bounds.size.width - width;
        self.menuView.frame = CGRectMake(start_x, 0, width, height);
    }
    else{
        CGFloat MoreMenuH = 300;
        self.menuView.frame = CGRectMake(0, self.bounds.size.height - MoreMenuH, self.bounds.size.width, MoreMenuH);
        [self.menuView layoutIfNeeded];
    }
}

#pragma mark - Getters & Setters

- (UIView *)gestureView{
    if (!_gestureView){
        // 添加手势单击
        _gestureView = [[UIView alloc] init];
        UITapGestureRecognizer *tapGesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(handleTapGesture:)];
        [self.gestureView addGestureRecognizer:tapGesture];
    }

    return _gestureView;
}

- (PLVLWMoreMenuSwitchView *)qualitySwitchView {
    if (!_qualitySwitchView) {
        _qualitySwitchView = [[PLVLWMoreMenuSwitchView alloc] initWithFrame:CGRectZero];
        _qualitySwitchView.delegate = self;
        _qualitySwitchView.title = @"清晰度";
    }
    [self plvlw_updateSwitchViewLayout:_qualitySwitchView portraitHeight:(52 + 66 * 4)];
    return _qualitySwitchView;
}

- (PLVLWMoreMenuSwitchView *)lineSwitchView {
    if (!_lineSwitchView) {
        _lineSwitchView = [[PLVLWMoreMenuSwitchView alloc] initWithFrame:CGRectZero];
        _lineSwitchView.delegate = self;
        _lineSwitchView.title = @"线路";
    }
    [self plvlw_updateSwitchViewLayout:_lineSwitchView portraitHeight:(52 + 66 * 3)];
    return _lineSwitchView;
}

- (PLVLWMoreMenuSwitchView *)languageSwitchView {
    if (!_languageSwitchView) {
        _languageSwitchView = [[PLVLWMoreMenuSwitchView alloc] initWithFrame:CGRectZero];
        _languageSwitchView.delegate = self;
        _languageSwitchView.title = @"语言";
    }
    [self plvlw_updateSwitchViewLayout:_languageSwitchView portraitHeight:(52 + 66 * 3)];
    return _languageSwitchView;
}

- (PLVLWMoreMenuSwitchView *)playRateSwitchView {
    if (!_playRateSwitchView) {
        _playRateSwitchView = [[PLVLWMoreMenuSwitchView alloc] initWithFrame:CGRectZero];
        _playRateSwitchView.delegate = self;
        _playRateSwitchView.title = @"倍速";
    }
    [self plvlw_updateSwitchViewLayout:_playRateSwitchView portraitHeight:(52 + 66 * 5)];
    return _playRateSwitchView;
}

#pragma mark - PLVLWMoreMenuViewDelegate

- (NSArray<PLVLWMoreMenuItem *> *)dataSourceOfMoreMenuView:(PLVLWMoreMenuView *)moreMenuView {
    NSMutableArray *items = [NSMutableArray array];

    // 只看主持人
    PLVLWMoreMenuItem *onlyTeacherItem = [[PLVLWMoreMenuItem alloc] init];
    onlyTeacherItem.title = @"只看主持人";
    onlyTeacherItem.iconImageName = @"plvlw_more_onlyteacher";
    onlyTeacherItem.selectedIconImageName = @"plvlw_more_onlyteacher_selected";
    onlyTeacherItem.selected = self.moreModel.onlyTeacher;
    [items addObject:onlyTeacherItem];

    if (!self.moreModel.isPlayback) {
        // 公告
        PLVLWMoreMenuItem *bulletinItem = [[PLVLWMoreMenuItem alloc] init];
        bulletinItem.title = @"公告";
        bulletinItem.iconImageName = @"plvlw_more_bulletin";
        [items addObject:bulletinItem];
    }

    if (self.moreModel.isLive) {
        // 清晰度（直播中）- 横屏隐藏
        if (![self plvlw_isLandscape]) {
            PLVLWMoreMenuItem *qualityItem = [[PLVLWMoreMenuItem alloc] init];
            qualityItem.title = @"清晰度";
            qualityItem.iconImageName = @"plvlw_more_quality";
            [items addObject:qualityItem];
        }

        [self plvlw_addPIPItemsToItems:items];

        // 线路切换（直播中）
        PLVLWMoreMenuItem *lineItem = [[PLVLWMoreMenuItem alloc] init];
        lineItem.title = @"线路切换";
        lineItem.iconImageName = @"plvlw_more_line";
        [items addObject:lineItem];

        // 音频播放 (直播中)
        PLVLWMoreMenuItem *audioPlayItem = [[PLVLWMoreMenuItem alloc] init];
        audioPlayItem.title = @"音频播放";
        audioPlayItem.iconImageName = @"plvlw_more_audioplay";
        [items addObject:audioPlayItem];
    }

    if (self.moreModel.isPlayback) {
        [self plvlw_addPlayRateItemToItems:items];
        [self plvlw_addPIPItemsToItems:items];
    }

    // 语言切换
    PLVLWMoreMenuItem *languageItem = [[PLVLWMoreMenuItem alloc] init];
    languageItem.title = @"语言切换";
    languageItem.iconImageName = @"plvlw_more_language";
    [items addObject:languageItem];


    return items;
}

- (void)moreMenuView:(PLVLWMoreMenuView *)moreMenuView didSelectItem:(PLVLWMoreMenuItem *)item {
    self.hidden = YES;
    if ([item.title isEqualToString:@"只看主持人"]) {
        if (self.delegate && [self.delegate respondsToSelector:@selector(moreViewDidTapOnlyTeacher:didSelectItem:)]) {
            [self.delegate moreViewDidTapOnlyTeacher:self didSelectItem:item];
        }
    } else if ([item.title isEqualToString:@"公告"]) {
        if (self.delegate && [self.delegate respondsToSelector:@selector(moreViewDidTapBulletin:)]) {
            [self.delegate moreViewDidTapBulletin:self];
        }
    } else if ([item.title isEqualToString:@"分享"]) {
        if (self.delegate && [self.delegate respondsToSelector:@selector(moreViewDidTapShare:)]) {
            [self.delegate moreViewDidTapShare:self];
        }
    } else if ([item.title isEqualToString:@"提现"]) {
        if (self.delegate && [self.delegate respondsToSelector:@selector(moreViewDidTapWithdraw:)]) {
            [self.delegate moreViewDidTapWithdraw:self];
        }
    } else if ([item.title isEqualToString:@"清晰度"]) {
        if ([self plvlw_isLandscape]) {
            return;
        }
        self.hidden = NO;
        [self syncQualitySelectedIndex];
        [self addSubview:self.qualitySwitchView];
        self.qualitySwitchView.hidden = NO;
        [self.qualitySwitchView reloadData];

    } else if ([item.title isEqualToString:@"小窗播放"]) {
        if (self.delegate && [self.delegate respondsToSelector:@selector(moreViewDidTapPIP:)]) {
            [self.delegate moreViewDidTapPIP:self];
        }
    } else if ([item.title isEqualToString:@"播放设置"]) {
        if (self.delegate && [self.delegate respondsToSelector:@selector(moreViewDidTapPipSetting:)]) {
            [self.delegate moreViewDidTapPipSetting:self];
        }
    } else if ([item.title isEqualToString:@"积分记录"]) {
        if (self.delegate && [self.delegate respondsToSelector:@selector(moreViewDidTapPoints:)]) {
            [self.delegate moreViewDidTapPoints:self];
        }
    } else if ([item.title isEqualToString:@"线路切换"]) {
        self.hidden = NO;
        [self addSubview:self.lineSwitchView];
        self.lineSwitchView.hidden = NO;
        [self.lineSwitchView reloadData];

    } else if ([item.title isEqualToString:@"播放速度"]) {
        self.hidden = NO;
        [self addSubview:self.playRateSwitchView];
        self.playRateSwitchView.hidden = NO;
        [self.playRateSwitchView reloadData];

    } else if ([item.title isEqualToString:@"语言切换"]) {
        self.hidden = NO;

        [self addSubview:self.languageSwitchView];
        self.languageSwitchView.hidden = NO;
        [self.languageSwitchView reloadData];

    } else if ([item.title isEqualToString:@"举报"]) {
        if (self.delegate && [self.delegate respondsToSelector:@selector(moreViewDidTapReport:)]) {
            [self.delegate moreViewDidTapReport:self];
        }
    } else if ([item.title isEqualToString:@"音频播放"]) {
        if (self.delegate && [self.delegate respondsToSelector:@selector(moreViewDidTapAudioPlay:)]) {
            [self.delegate moreViewDidTapAudioPlay:self];
        }
    }

    // 隐藏
    moreMenuView.hidden = YES;
}

#pragma mark - PLVLWMoreMenuSwitchViewDelegate

- (NSArray<NSString *> *)dataSourceOfSwitchView:(PLVLWMoreMenuSwitchView *)switchView {
    if ([switchView.title isEqualToString:@"清晰度"]) {
        return self.moreModel.codeRatesOptions;

    } else if ([switchView.title isEqualToString:@"线路"]) {
        NSMutableArray *mArr = [NSMutableArray array];
        for (int i = 1; i <= self.moreModel.routesCount; i ++) {
            [mArr addObject:[NSString stringWithFormat:PLVLocalizedString(@"线路%d"),i]];
        }
        return [mArr copy];
    } else if ([switchView.title isEqualToString:@"语言"]) {
        return @[@"中文", @"英文"];
    } else if ([switchView.title isEqualToString:@"倍速"]){
        return @[@"0.5x", @"1.0x", @"1.25x", @"1.5x", @"2.0x"];
    } else if ([switchView.title isEqualToString:@"延迟"]){
        return @[PLVLocalizedString(@"无延迟"), PLVLocalizedString(@"正常延迟")];
    }
    return @[];
}

- (void)moreMenuSwitchView:(PLVLWMoreMenuSwitchView *)switchView
            didSelectedIndex:(NSUInteger)selectedIndex
              selectedItem:(NSString *)selectedItem {

    if ([switchView.title isEqualToString:@"清晰度"]) {
        if (self.delegate && [self.delegate respondsToSelector:@selector(moreView:didSelectRate:index:)]) {
            [self.delegate moreView:self didSelectRate:selectedItem index:selectedIndex];
        }
    } else if ([switchView.title isEqualToString:@"线路"]) {
        if (self.delegate && [self.delegate respondsToSelector:@selector(moreView:didSelectRoute:index:)]) {
            [self.delegate moreView:self didSelectRoute:selectedItem index:selectedIndex];
        }
    } else if ([switchView.title isEqualToString:@"语言"]) {
        if (self.delegate && [self.delegate respondsToSelector:@selector(moreView:didSelectLanguage:)]) {
            [self.delegate moreView:self didSelectLanguage:selectedItem];
        }
    } else if ([switchView.title isEqualToString:@"倍速"]) {
        if (self.delegate && [self.delegate respondsToSelector:@selector(moreView:didSelectPlayRate:)]) {
            [self.delegate moreView:self didSelectPlayRate:selectedItem];
        }
    }

    self.hidden = YES;
}

#pragma mark -- public
- (void)show{
    self.hidden = NO;
    self.menuView.hidden = NO;
    [self.menuView reloadData];
}

- (void)showQualityView{
    self.hidden = NO;
    self.menuView.hidden = YES;
    [self syncQualitySelectedIndex];
    [self addSubview:self.qualitySwitchView];
    self.qualitySwitchView.hidden = NO;
    [self.qualitySwitchView reloadData];
}

- (void)showLineView{
    self.hidden = NO;
    self.menuView.hidden = YES;

    [self addSubview:self.lineSwitchView];
    self.lineSwitchView.hidden = NO;
    [self.lineSwitchView reloadData];
}

- (void)showPlayRateView{
    self.hidden = NO;
    self.menuView.hidden = YES;

    [self addSubview:self.playRateSwitchView];
    self.playRateSwitchView.hidden = NO;
    [self.playRateSwitchView reloadData];
}

#pragma mark - Gesture Handler
- (void)handleTapGesture:(UITapGestureRecognizer *)gesture {
    self.hidden = YES;
    self.menuView.hidden = YES;
    self.qualitySwitchView.hidden = YES;
    self.lineSwitchView.hidden = YES;
    self.playRateSwitchView.hidden = YES;
    self.languageSwitchView.hidden = YES;
}

@end
