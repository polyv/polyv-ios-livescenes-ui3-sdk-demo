//
//  PLVLWLandscapeWidgetView.m
//  PolyvLiveScenesDemo
//
//  Created by polyv on 2025/4/23.
//  Copyright © 2025 PLV. All rights reserved.
//

#import "PLVLWLandscapeWidgetView.h"
#import "PLVLWCardPushWidgetView.h"
#import "PLVLWRedPacketWidgetView.h"
#import "PLVLWLotteryWidgetView.h"
#import "PLVLWWelfareLotteryWidgetView.h"
#import "PLVLWBaseWidgetView.h"
#import "PLVLWUtils.h"

#import "PLVMultiLanguageManager.h"
#import <PLVLiveScenesSDK/PLVLiveScenesSDK.h>

NSString *PLVLWLandscapeInteractUpdateIarEntranceCallbackNotification = @"PLVInteractUpdateIarEntranceCallbackNotification";

@interface PLVLWLandscapeWidgetView () <
PLVLWCardPushWidgetViewDelegate,
PLVLWRedPacketWidgetViewDelegate,
PLVLWLotteryWidgetViewDelegate,
PLVLWWelfareLotteryWidgetViewDelegate
>

/// UI
@property (nonatomic, strong) UIScrollView *contentView;
@property (nonatomic, strong) PLVLWCardPushWidgetView *cardPushButtonView; // 卡片推送挂件
@property (nonatomic, strong) PLVLWRedPacketWidgetView *redPacketButtonView; // 红包挂件
@property (nonatomic, strong) PLVLWLotteryWidgetView *lotteryButtonView; // 抽奖挂件
@property (nonatomic, strong) PLVLWWelfareLotteryWidgetView *welfareLotteryButtonView; // 福利抽奖挂件
@property (nonatomic, strong) PLVLWBaseWidgetView *questionnaireButtonView; // 问卷挂件

@property (nonatomic, strong) NSMutableArray *buttonViews;
@property (nonatomic, copy) NSString *questionnaireEventName;

@end

@implementation PLVLWLandscapeWidgetView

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
                                                 selector:@selector(interactUpdateIarEntranceCallback:) name:PLVLWLandscapeInteractUpdateIarEntranceCallbackNotification
                                                   object:nil];
    }
    return self;
}

- (void)layoutSubviews {
    self.contentView.frame = CGRectMake(0, 0, self.bounds.size.width, 40);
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
    [self addSubview:self.contentView];
}

- (void)updateButtonViews {
    CGFloat width = self.bounds.size.height;
    CGFloat height = self.bounds.size.height;
    CGFloat padding = 10;
    CGRect buttonOriginRect = CGRectMake(0, 0, width, height);
    CGFloat contentWidth = 0;
    for (UIView *view in self.buttonViews) {
        view.frame = buttonOriginRect;

        buttonOriginRect.origin.x += buttonOriginRect.size.width + padding;
    }
    contentWidth = CGRectGetMaxX(buttonOriginRect) + padding;
    self.contentView.contentSize = CGSizeMake(contentWidth, height);
}

- (void)updateButtonView:(UIView *)view display:(BOOL)display {
    if (display) {
        if (![self.contentView.subviews containsObject:view]) {
            [self.contentView addSubview:view];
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

- (UIScrollView *)contentView{
    if (!_contentView){
        _contentView = [[UIScrollView alloc] init];
        _contentView.showsVerticalScrollIndicator = NO;
        _contentView.showsHorizontalScrollIndicator = NO;
    }
    return _contentView;
}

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
        _questionnaireButtonView = [[PLVLWBaseWidgetView alloc] initWithImage: [PLVLWUtils imageForWatchResource:@"plvlw_widget_btn_questionnaire"] text:PLVLocalizedString(@"问卷") badge:0];
        __weak typeof(self) weakSelf = self;
        _questionnaireButtonView.tapAction = ^{
            if (weakSelf.delegate && [weakSelf.delegate respondsToSelector:@selector(plvLWLandscapeWidgetView:didTapQuestionnaireWithEventName:)]) {
                [weakSelf.delegate plvLWLandscapeWidgetView:weakSelf didTapQuestionnaireWithEventName:weakSelf.questionnaireEventName];
            }
        };
    }
    return _questionnaireButtonView;
}

#pragma mark - Action

- (void)moreButtonAction:(UIButton *)sender {
    if (self.delegate && [self.delegate respondsToSelector:@selector(plvLWLandscapeWidgetViewDidTapMore:)]) {
        [self.delegate plvLWLandscapeWidgetViewDidTapMore:self];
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
                          selector(plvLWLandscapeWidgetView:didTapCardPushWithInteractInfo:)]) {
        [self.delegate plvLWLandscapeWidgetView:self didTapCardPushWithInteractInfo:dict];
    }
    if (self.onTapCardPushBlock) {
        self.onTapCardPushBlock(self, dict);
    }
}

- (void)PLVLWCardPushWidgetView:(PLVLWCardPushWidgetView *)widgetView showStatusChanged:(BOOL)show {
    [self updateButtonView:self.cardPushButtonView display:show];
}

- (void)PLVLWCardPushWidgetView:(PLVLWCardPushWidgetView *)widgetView needShowTip:(NSString *)tip {

}

#pragma mark - PLVLWRedPacketWidgetViewDelegate

- (void)PLVLWRedPacketWidgetViewDidTap:(PLVLWRedPacketWidgetView *)widgetView {
    if (self.delegate && [self.delegate respondsToSelector:@selector(plvLWLandscapeWidgetViewDidTapRedPacket:)]) {
        [self.delegate plvLWLandscapeWidgetViewDidTapRedPacket:self];
    }
    if (self.onTapRedPacketBlock) {
        self.onTapRedPacketBlock(self);
    }
}

#pragma mark - PLVLWLotteryWidgetViewDelegate

- (void)PLVLWLotteryWidgetViewDidClickAction:(PLVLWLotteryWidgetView *)widgetView eventName:(NSString *)eventName {
    if (self.delegate &&[self.delegate respondsToSelector:@selector(plvLWLandscapeWidgetView:didTapLotteryWithEventName:)]) {
        [self.delegate plvLWLandscapeWidgetView:self didTapLotteryWithEventName:eventName];
    }
    if (self.onTapLotteryBlock) {
        self.onTapLotteryBlock(self, eventName);
    }
}

- (void)PLVLWLotteryWidgetView:(PLVLWLotteryWidgetView *)widgetView showStatusChanged:(BOOL)show {
    [self updateButtonView:self.lotteryButtonView display:show];
}

#pragma mark - PLVLWWelfareLotteryWidgetViewDelegate

- (void)PLVLWWelfareLotteryWidgetViewDidClickAction:(PLVLWWelfareLotteryWidgetView *)widgetView {
    if (self.delegate && [self.delegate respondsToSelector:@selector(plvLWLandscapeWidgetViewDidTapWelfareLottery:)]) {
        [self.delegate plvLWLandscapeWidgetViewDidTapWelfareLottery:self];
    }
    if (self.onTapWelfareLotteryBlock) {
        self.onTapWelfareLotteryBlock(self);
    }
}

- (void)PLVLWWelfareLotteryWidgetView:(PLVLWWelfareLotteryWidgetView *)widgetView showStatusChanged:(BOOL)show {
    [self updateButtonView:self.welfareLotteryButtonView display:show];
}

@end
