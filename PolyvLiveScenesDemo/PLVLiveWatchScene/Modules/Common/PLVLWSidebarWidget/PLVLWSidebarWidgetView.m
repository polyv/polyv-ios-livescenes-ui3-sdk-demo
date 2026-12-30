//
//  PLVLWSidebarWidgetView.m
//  PolyvLiveScenesDemo
//
//  Created by Dhan on 2025/2/20.
//  Copyright © 2025 PLV. All rights reserved.
//

#import "PLVLWSidebarWidgetView.h"
#import "PLVLWCardPushWidgetView.h"
#import "PLVLWRedPacketWidgetView.h"
#import "PLVLWLotteryWidgetView.h"
#import "PLVLWWelfareLotteryWidgetView.h"
#import "PLVLWBaseWidgetView.h"
#import "PLVLWUtils.h"

#import "PLVMultiLanguageManager.h"
#import <PLVLiveScenesSDK/PLVLiveScenesSDK.h>

NSString *PLVLWInteractUpdateIarEntranceCallbackNotification = @"PLVInteractUpdateIarEntranceCallbackNotification";

@interface PLVLWSidebarWidgetView () <
PLVLWCardPushWidgetViewDelegate,
PLVLWRedPacketWidgetViewDelegate,
PLVLWLotteryWidgetViewDelegate,
PLVLWWelfareLotteryWidgetViewDelegate
>

/// UI
@property (nonatomic, strong) PLVLWCardPushWidgetView *cardPushButtonView; // 卡片推送挂件
@property (nonatomic, strong) PLVLWRedPacketWidgetView *redPacketButtonView; // 红包挂件
@property (nonatomic, strong) PLVLWLotteryWidgetView *lotteryButtonView; // 抽奖挂件
@property (nonatomic, strong) PLVLWWelfareLotteryWidgetView *welfareLotteryButtonView; // 福利抽奖挂件
@property (nonatomic, strong) PLVLWBaseWidgetView *questionnaireButtonView; // 问卷挂件
@property (nonatomic, strong) UIButton *moreButton; // 更多按钮

@property (nonatomic, strong) NSMutableArray *buttonViews;
@property (nonatomic, copy) NSString *questionnaireEventName;


// TODO: 更多按钮，其他buttonView 显示的button数组 点击更多显示弹窗View

@end

@implementation PLVLWSidebarWidgetView

#pragma mark - [ Life Cycle ]

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        _buttonViews = [NSMutableArray array];
        [self setupUI];
        [[NSNotificationCenter defaultCenter] addObserver:self
                                                 selector:@selector(interactUpdateIarEntranceCallback:) name:PLVLWInteractUpdateIarEntranceCallbackNotification
                                                   object:nil];
    }
    return self;
}

- (void)layoutSubviews {
    self.moreButton.frame = CGRectMake(0, 0, self.bounds.size.width, 16);
    [self updateButtonViews];
}

#pragma mark - [ Public Method ]

- (void)startCardPush:(BOOL)start cardPushInfo:(NSDictionary *)dict {
    [self.cardPushButtonView startCardPush:start cardPushInfo:dict];
}

- (void)leaveLiveRoom {
    [self.cardPushButtonView leaveLiveRoom];
}

- (void)showWithRedpackMessageType:(PLVRedpackMessageType)redpackMessageType delayTime:(NSInteger)delayTime {
    [self.redPacketButtonView showWithRedpackMessageType:redpackMessageType delayTime:delayTime];
    [self updateButtonView:self.redPacketButtonView display:YES];
}

- (void)hideRedPacket {
    [self updateButtonView:self.redPacketButtonView display:NO];
}

- (void)updateLotteryWidgetInfo:(NSDictionary *)dict {
    [self.lotteryButtonView updateLotteryWidgetInfo:dict];
}

- (void)hideLotteryWidget {
    [self.lotteryButtonView stopCountdownTimer];
    [self updateButtonView:self.lotteryButtonView display:NO];
}

- (void)updateWelfareLotteryWidgetInfo:(NSDictionary *)dict {
    [self.welfareLotteryButtonView updateWelfareLotteryWidgetInfo:dict];
}

- (void)hideWelfareLotteryWidget {
    [self.welfareLotteryButtonView stopCountdownTimer];
    [self updateButtonView:self.welfareLotteryButtonView display:NO];
}

#pragma mark - [ Private Method ]

- (void)setupUI {
    [self addSubview:self.moreButton];
}

- (void)updateButtonViews {
    CGFloat width = self.bounds.size.width;
    CGFloat height = self.bounds.size.height;
    CGFloat padding = 12;
    CGRect buttonOriginRect = CGRectMake(0, height - width, width, width);
    for (UIView *view in self.buttonViews) {
        view.hidden = buttonOriginRect.origin.y < 0;
        view.frame = buttonOriginRect;
        buttonOriginRect.origin.y -= width + padding;
    }
    self.moreButton.hidden = buttonOriginRect.origin.y > 0;
}

- (void)updateButtonView:(UIView *)view display:(BOOL)display {
    if (display) {
        if (![self.subviews containsObject:view]) {
            [self addSubview:view];
        }

        if (![self.buttonViews containsObject:view]) {
            [self.buttonViews insertObject:view atIndex:0];
        } else if (view != self.redPacketButtonView){ // 倒计时红包不再调整位置
            [self.buttonViews removeObject:view];
            [self.buttonViews insertObject:view atIndex:0];
        }
    } else {
        if (view.superview) {
            [view removeFromSuperview];
        }

        if ([self.buttonViews containsObject:view]) {
            [self.buttonViews removeObject:view];
        }
    }

    [self setNeedsLayout];
    [self layoutIfNeeded];
}

- (void)updateIarEntranceButtonDataArray:(NSArray *)dataArray {
    if (![PLVFdUtil checkArrayUseable:dataArray]) {
        [self updateButtonView:self.questionnaireButtonView display:NO];
    }
    for (NSInteger index = 0; index < dataArray.count; index++) {
        NSDictionary *dict = dataArray[index];
        if ([PLVFdUtil checkDictionaryUseable:dict]) {
            BOOL isShow = PLV_SafeBoolForDictKey(dict, @"isShow");
            NSString *title = PLV_SafeStringForDictKey(dict, @"title");
            if ([PLVFdUtil checkStringUseable:title] && [title isEqualToString:PLVLocalizedString(@"问卷")]) {
                self.questionnaireEventName = PLV_SafeStringForDictKey(dict, @"event");
                [self updateButtonView:self.questionnaireButtonView display:isShow];
            }
        }
    }
}

#pragma mark - Getter & Setter

- (PLVLWCardPushWidgetView *)cardPushButtonView {
    if (!_cardPushButtonView) {
        _cardPushButtonView = [[PLVLWCardPushWidgetView alloc] init];
        _cardPushButtonView.delegate = self;
    }
    return _cardPushButtonView;
}

- (PLVLWRedPacketWidgetView *)redPacketButtonView {
    if (!_redPacketButtonView) {
        _redPacketButtonView = [[PLVLWRedPacketWidgetView alloc] init];
        _redPacketButtonView.delegate = self;
    }
    return _redPacketButtonView;
}

- (PLVLWLotteryWidgetView *)lotteryButtonView {
    if (!_lotteryButtonView) {
        _lotteryButtonView = [[PLVLWLotteryWidgetView alloc] init];
        _lotteryButtonView.delegate = self;
    }
    return _lotteryButtonView;
}

- (PLVLWBaseWidgetView *)welfareLotteryButtonView {
    if (!_welfareLotteryButtonView) {
        _welfareLotteryButtonView = [[PLVLWWelfareLotteryWidgetView alloc] init];
        _welfareLotteryButtonView.delegate = self;
    }
    return _welfareLotteryButtonView;
}

- (PLVLWBaseWidgetView *)questionnaireButtonView {
    if (!_questionnaireButtonView) {
        _questionnaireButtonView = [[PLVLWBaseWidgetView alloc] initWithImage: [PLVLWUtils imageForWatchResource:@"plvlw_widget_btn_questionnaire"] text:PLVLocalizedString(@"填问卷") badge:0];
        __weak typeof(self) weakSelf = self;
        _questionnaireButtonView.tapAction = ^{
            if (weakSelf.delegate && [weakSelf.delegate respondsToSelector:@selector(PLVLWSidebarWidgetViewDidTapQuestionnaire:eventName:)]) {
                [weakSelf.delegate PLVLWSidebarWidgetViewDidTapQuestionnaire:weakSelf eventName:weakSelf.questionnaireEventName];
            }
        };
    }
    return _questionnaireButtonView;
}

- (UIButton *)moreButton {
    if (!_moreButton) {
        _moreButton = [[UIButton alloc] init];
        _moreButton.titleLabel.font = [UIFont fontWithName:@"PingFangSC-Medium" size:8];
        [_moreButton setTitle:PLVLocalizedString(@"更多") forState:UIControlStateNormal];
        [_moreButton setTitleColor:[PLVColorUtil colorFromHexString:@"#FFFFFF"] forState:UIControlStateNormal];
        _moreButton.titleLabel.textAlignment = NSTextAlignmentCenter;
        _moreButton.layer.borderColor = [PLVColorUtil colorFromHexString:@"#FFFFFF" alpha:0.1].CGColor;
        _moreButton.layer.borderWidth = 1;
        _moreButton.layer.cornerRadius = 8;
        _moreButton.layer.masksToBounds = YES;
        [_moreButton addTarget:self action:@selector(moreButtonAction:) forControlEvents:UIControlEventTouchUpInside];
    }
    return _moreButton;
}

#pragma mark - Action

- (void)moreButtonAction:(UIButton *)sender {
    if (self.delegate && [self.delegate respondsToSelector:@selector(PLVLWSidebarWidgetViewDidTapMore:)]) {
        [self.delegate PLVLWSidebarWidgetViewDidTapMore:self];
    }
}

#pragma mark - NSNotification

- (void)interactUpdateIarEntranceCallback:(NSNotification *)notification {
    NSDictionary *dict = notification.userInfo;;
    NSArray *buttonDataArray = PLV_SafeArraryForDictKey(dict, @"dataArray");
    [self updateIarEntranceButtonDataArray:buttonDataArray];
}

#pragma mark - Delegate

#pragma mark - PLVLWCardPushWidgetViewDelegate

- (void)PLVLWCardPushWidgetView:(PLVLWCardPushWidgetView *)widgetView needOpenInteract:(NSDictionary *)dict {
    if (self.delegate && [self.delegate respondsToSelector:@
                          selector(PLVLWSidebarWidgetViewDidTapCardPush:needOpenInteract:)]) {
        [self.delegate PLVLWSidebarWidgetViewDidTapCardPush:self needOpenInteract:dict];
    }
}

- (void)PLVLWCardPushWidgetView:(PLVLWCardPushWidgetView *)widgetView showStatusChanged:(BOOL)show {
    [self updateButtonView:self.cardPushButtonView display:show];
}

- (void)PLVLWCardPushWidgetView:(PLVLWCardPushWidgetView *)widgetView needShowTip:(NSString *)tip {

}

#pragma mark - PLVLWRedPacketWidgetViewDelegate

- (void)PLVLWRedPacketWidgetViewDidTap:(PLVLWRedPacketWidgetView *)widgetView {
    if (self.delegate && [self.delegate respondsToSelector:@selector(PLVLWSidebarWidgetViewDidTapRedPacket:)]) {
        [self.delegate PLVLWSidebarWidgetViewDidTapRedPacket:self];
    }
}

#pragma mark - PLVLWLotteryWidgetViewDelegate

- (void)PLVLWLotteryWidgetViewDidClickAction:(PLVLWLotteryWidgetView *)widgetView eventName:(NSString *)eventName {
    if (self.delegate &&[self.delegate respondsToSelector:@selector(PLVLWSidebarWidgetViewDidTapLottery:eventName:)]) {
        [self.delegate PLVLWSidebarWidgetViewDidTapLottery:self eventName:eventName];
    }
}

- (void)PLVLWLotteryWidgetView:(PLVLWLotteryWidgetView *)widgetView showStatusChanged:(BOOL)show {
    [self updateButtonView:self.lotteryButtonView display:show];
}

#pragma mark - PLVLWWelfareLotteryWidgetViewDelegate

- (void)PLVLWWelfareLotteryWidgetViewDidClickAction:(PLVLWWelfareLotteryWidgetView *)widgetView {
    if (self.delegate && [self.delegate respondsToSelector:@selector(PLVLWSidebarWidgetViewDidTapWelfareLottery:)]) {
        [self.delegate PLVLWSidebarWidgetViewDidTapWelfareLottery:self];
    }
}

- (void)PLVLWWelfareLotteryWidgetView:(PLVLWWelfareLotteryWidgetView *)widgetView showStatusChanged:(BOOL)show {
    [self updateButtonView:self.welfareLotteryButtonView display:show];
}

@end
