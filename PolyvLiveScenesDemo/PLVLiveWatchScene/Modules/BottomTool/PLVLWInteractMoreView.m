//
//  PLVLWInteractMoreView.m
//  PolyvLiveScenesDemo
//
//  Created by Dhan on 2025/4/7.
//  Copyright © 2025 PLV. All rights reserved.
//

#import "PLVLWInteractMoreView.h"
#import "PLVLWCardPushWidgetView.h"
#import "PLVLWRedPacketWidgetView.h"
#import "PLVLWLotteryWidgetView.h"
#import "PLVLWWelfareLotteryWidgetView.h"
#import "PLVLWUtils.h"

#import "PLVMultiLanguageManager.h"

NSString *PLVLWInteractMoreViewUpdateIarEntranceCallbackNotification = @"PLVInteractUpdateIarEntranceCallbackNotification";

@interface PLVLWInteractMoreView () <
PLVLWCardPushWidgetViewDelegate,
PLVLWRedPacketWidgetViewDelegate,
PLVLWLotteryWidgetViewDelegate,
PLVLWWelfareLotteryWidgetViewDelegate
>

@property (nonatomic, strong) UILabel *titleLabel;

@property (nonatomic, strong) UIButton *closeButton;

@property (nonatomic, strong) PLVLWCardPushWidgetView *cardPushButtonView; // 卡片推送挂件
@property (nonatomic, strong) UILabel *cardPushButtonTitleLabel;
@property (nonatomic, strong) PLVLWRedPacketWidgetView *redPacketButtonView; // 红包挂件
@property (nonatomic, strong) UILabel *redPacketButtonTitleLabel;
@property (nonatomic, strong) PLVLWLotteryWidgetView *lotteryButtonView; // 抽奖挂件
@property (nonatomic, strong) UILabel *lotteryButtonTitleLabel;
@property (nonatomic, strong) PLVLWWelfareLotteryWidgetView *welfareLotteryButtonView; // 福利抽奖挂件
@property (nonatomic, strong) UILabel *welfareLotteryButtonTitleLabel;
@property (nonatomic, strong) PLVLWBaseWidgetView *questionnaireButtonView; // 问卷挂件
@property (nonatomic, strong) UILabel *questionnaireButtonTitleLabel;

@property (nonatomic, copy) NSString *questionnaireEventName;

@property (nonatomic, strong) NSMutableArray *buttonViews;

@property (nonatomic, strong) NSMutableArray *buttonTitleLabels;

@end

@implementation PLVLWInteractMoreView

#pragma mark - Life Cycle

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

- (instancetype)initWithSheetHeight:(CGFloat)sheetHeight sheetLandscapeWidth:(CGFloat)sheetLandscapeWidth {
    self = [super initWithSheetHeight:sheetHeight sheetLandscapeWidth:sheetLandscapeWidth];
    if (self) {
        _buttonViews = [NSMutableArray array];
        _buttonTitleLabels = [NSMutableArray array];
        [self initUI];
        [[NSNotificationCenter defaultCenter] addObserver:self
                                                 selector:@selector(interactUpdateIarEntranceCallback:) name:PLVLWInteractMoreViewUpdateIarEntranceCallbackNotification
                                                   object:nil];
    }
    return self;
}

#pragma mark - [ Override ]

- (void)layoutSubviews {
    [super layoutSubviews];
    self.titleLabel.frame = CGRectMake(52, 15, self.contentView.bounds.size.width - 104, 22);
    self.closeButton.frame = CGRectMake(CGRectGetMaxX(self.titleLabel.frame), CGRectGetMidY(self.titleLabel.frame) - 12, 24, 24);

    CGFloat buttonWidth = self.contentView.bounds.size.width / 8;
    CGFloat padding = buttonWidth * 0.3;
    CGFloat originX = padding;
    CGFloat originY = CGRectGetMaxY(self.titleLabel.frame) + 27;
    CGFloat tileLabelWidth = buttonWidth + padding;
    for (int i = 0; i < self.buttonViews.count; i++) {
        int column = i % 5;
        if (i != 0 && column == 0) {
            originX = padding;
            originY += (46 + buttonWidth);
        }
        UIView *view = self.buttonViews[i];
        UILabel *titleLabel = self.buttonTitleLabels[i];
        view.frame = CGRectMake(originX, originY + 12, buttonWidth, buttonWidth);
        titleLabel.frame = CGRectMake(CGRectGetMidX(view.frame) - 0.5 * tileLabelWidth, CGRectGetMaxY(view.frame) + 5, tileLabelWidth, 17);
        originX += (buttonWidth + padding * 2);
    }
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
    [self updateButtonView:self.redPacketButtonView titleLabel:self.redPacketButtonTitleLabel display:YES];
}

- (void)hideRedPacket {
    [self updateButtonView:self.redPacketButtonView titleLabel:self.redPacketButtonTitleLabel display:NO];
}

- (void)updateLotteryWidgetInfo:(NSDictionary *)dict {
    [self.lotteryButtonView updateLotteryWidgetInfo:dict];
}

- (void)hideLotteryWidget {
    [self.lotteryButtonView stopCountdownTimer];
    [self updateButtonView:self.lotteryButtonView titleLabel:self.lotteryButtonTitleLabel display:NO];
}

- (void)updateWelfareLotteryWidgetInfo:(NSDictionary *)dict {
    [self.welfareLotteryButtonView updateWelfareLotteryWidgetInfo:dict];
}

- (void)hideWelfareLotteryWidget {
    [self.welfareLotteryButtonView stopCountdownTimer];
    [self updateButtonView:self.welfareLotteryButtonView titleLabel:self.welfareLotteryButtonTitleLabel display:NO];
}

#pragma mark - [ Private Method ]

- (void)initUI {
    [self.contentView addSubview:self.titleLabel];
    [self.contentView addSubview:self.closeButton];
}

- (void)updateButtonView:(UIView *)view titleLabel:(UILabel *)titleLabel display:(BOOL)display {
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

        if (![self.contentView.subviews containsObject:titleLabel]) {
            [self.contentView addSubview:titleLabel];
        }

        if (![self.buttonTitleLabels containsObject:titleLabel]) {
            [self.buttonTitleLabels insertObject:titleLabel atIndex:0];
        } else if (view != self.redPacketButtonView){ // 倒计时红包不再调整位置
            [self.buttonTitleLabels removeObject:titleLabel];
            [self.buttonTitleLabels insertObject:titleLabel atIndex:0];
        }
    } else {
        if (view.superview) {
            [view removeFromSuperview];
        }

        if ([self.buttonViews containsObject:view]) {
            [self.buttonViews removeObject:view];
        }

        if (titleLabel.superview) {
            [titleLabel removeFromSuperview];
        }

        if ([self.buttonTitleLabels containsObject:titleLabel]) {
            [self.buttonTitleLabels removeObject:titleLabel];
        }
    }

    [self setNeedsLayout];
    [self layoutIfNeeded];
}

- (void)updateIarEntranceButtonDataArray:(NSArray *)dataArray {
    if (![PLVFdUtil checkArrayUseable:dataArray]) {
        [self updateButtonView:self.questionnaireButtonView  titleLabel:self.questionnaireButtonTitleLabel display:NO];
    }
    for (NSInteger index = 0; index < dataArray.count; index++) {
        NSDictionary *dict = dataArray[index];
        if ([PLVFdUtil checkDictionaryUseable:dict]) {
            BOOL isShow = PLV_SafeBoolForDictKey(dict, @"isShow");
            NSString *title = PLV_SafeStringForDictKey(dict, @"title");
            if ([PLVFdUtil checkStringUseable:title] && [title isEqualToString:PLVLocalizedString(@"问卷")]) {
                self.questionnaireEventName = PLV_SafeStringForDictKey(dict, @"event");
                [self updateButtonView:self.questionnaireButtonView titleLabel:self.questionnaireButtonTitleLabel display:isShow];
            }
        }
    }
}

#pragma mark - Getter & Setter

- (UILabel *)titleLabel {
    if (!_titleLabel) {
        _titleLabel = [[UILabel alloc] init];
        _titleLabel.text = PLVLocalizedString(@"互动功能");
        _titleLabel.textColor = [PLVColorUtil colorFromHexString:@"#000000" alpha:0.8];
        _titleLabel.font = [UIFont fontWithName:@"PingFangSC-Medium" size:16];
        _titleLabel.textAlignment = NSTextAlignmentCenter;
    }
    return _titleLabel;
}

- (UIButton *)closeButton {
    if (!_closeButton) {
        _closeButton = [UIButton buttonWithType:UIButtonTypeCustom];
        [_closeButton setImage:[PLVLWUtils imageForWatchResource:@"plvlw_interact_more_close_button"] forState:UIControlStateNormal];
        [_closeButton addTarget:self action:@selector(closeButtonAction) forControlEvents:UIControlEventTouchUpInside];
    }
    return _closeButton;
}

- (PLVLWCardPushWidgetView *)cardPushButtonView {
    if (!_cardPushButtonView) {
        _cardPushButtonView = [[PLVLWCardPushWidgetView alloc] init];
        _cardPushButtonView.delegate = self;
    }
    return _cardPushButtonView;
}

- (UILabel *)cardPushButtonTitleLabel {
    if (!_cardPushButtonTitleLabel) {
        _cardPushButtonTitleLabel = [[UILabel alloc] init];
        _cardPushButtonTitleLabel.text = PLVLocalizedString(@"卡片推送");
        _cardPushButtonTitleLabel.textColor = [PLVColorUtil colorFromHexString:@"#000000" alpha:0.6];
        _cardPushButtonTitleLabel.font = [UIFont fontWithName:@"PingFangSC-Regular" size:12];
        _cardPushButtonTitleLabel.textAlignment = NSTextAlignmentCenter;
    }
    return _cardPushButtonTitleLabel;
}

- (PLVLWRedPacketWidgetView *)redPacketButtonView {
    if (!_redPacketButtonView) {
        _redPacketButtonView = [[PLVLWRedPacketWidgetView alloc] init];
        _redPacketButtonView.delegate = self;
    }
    return _redPacketButtonView;
}

- (UILabel *)redPacketButtonTitleLabel {
    if (!_redPacketButtonTitleLabel) {
        _redPacketButtonTitleLabel = [[UILabel alloc] init];
        _redPacketButtonTitleLabel.text = PLVLocalizedString(@"红包");
        _redPacketButtonTitleLabel.textColor = [PLVColorUtil colorFromHexString:@"#000000" alpha:0.6];
        _redPacketButtonTitleLabel.font = [UIFont fontWithName:@"PingFangSC-Regular" size:12];
        _redPacketButtonTitleLabel.textAlignment = NSTextAlignmentCenter;
    }
    return _redPacketButtonTitleLabel;
}

- (PLVLWLotteryWidgetView *)lotteryButtonView {
    if (!_lotteryButtonView) {
        _lotteryButtonView = [[PLVLWLotteryWidgetView alloc] init];
        _lotteryButtonView.delegate = self;
    }
    return _lotteryButtonView;
}

- (UILabel *)lotteryButtonTitleLabel {
    if (!_lotteryButtonTitleLabel) {
        _lotteryButtonTitleLabel = [[UILabel alloc] init];
        _lotteryButtonTitleLabel.text = PLVLocalizedString(@"抽奖");
        _lotteryButtonTitleLabel.textColor = [PLVColorUtil colorFromHexString:@"#000000" alpha:0.6];
        _lotteryButtonTitleLabel.font = [UIFont fontWithName:@"PingFangSC-Regular" size:12];
        _lotteryButtonTitleLabel.textAlignment = NSTextAlignmentCenter;
    }
    return _lotteryButtonTitleLabel;
}

- (PLVLWBaseWidgetView *)welfareLotteryButtonView {
    if (!_welfareLotteryButtonView) {
        _welfareLotteryButtonView = [[PLVLWWelfareLotteryWidgetView alloc] init];
        _welfareLotteryButtonView.delegate = self;
    }
    return _welfareLotteryButtonView;
}

- (UILabel *)welfareLotteryButtonTitleLabel {
    if (!_welfareLotteryButtonTitleLabel) {
        _welfareLotteryButtonTitleLabel = [[UILabel alloc] init];
        _welfareLotteryButtonTitleLabel.text = PLVLocalizedString(@"抽奖");
        _welfareLotteryButtonTitleLabel.textColor = [PLVColorUtil colorFromHexString:@"#000000" alpha:0.6];
        _welfareLotteryButtonTitleLabel.font = [UIFont fontWithName:@"PingFangSC-Regular" size:12];
        _welfareLotteryButtonTitleLabel.textAlignment = NSTextAlignmentCenter;
    }
    return _welfareLotteryButtonTitleLabel;
}

- (PLVLWBaseWidgetView *)questionnaireButtonView {
    if (!_questionnaireButtonView) {
        _questionnaireButtonView = [[PLVLWBaseWidgetView alloc] initWithImage: [PLVLWUtils imageForWatchResource:@"plvlw_widget_btn_questionnaire"] text:PLVLocalizedString(@"问卷") badge:0];
        __weak typeof(self) weakSelf = self;
        _questionnaireButtonView.tapAction = ^{
            if (weakSelf.delegate && [weakSelf.delegate respondsToSelector:@selector(PLVLWInteractMoreViewDidTapQuestionnaire:eventName:)]) {
                [weakSelf.delegate PLVLWInteractMoreViewDidTapQuestionnaire:weakSelf eventName:weakSelf.questionnaireEventName];
            }
        };
    }
    return _questionnaireButtonView;
}

- (UILabel *)questionnaireButtonTitleLabel {
    if (!_questionnaireButtonTitleLabel) {
        _questionnaireButtonTitleLabel = [[UILabel alloc] init];
        _questionnaireButtonTitleLabel.text = PLVLocalizedString(@"问卷");
        _questionnaireButtonTitleLabel.textColor = [PLVColorUtil colorFromHexString:@"#000000" alpha:0.6];
        _questionnaireButtonTitleLabel.font = [UIFont fontWithName:@"PingFangSC-Regular" size:12];
        _questionnaireButtonTitleLabel.textAlignment = NSTextAlignmentCenter;
    }
    return _questionnaireButtonTitleLabel;
}

#pragma mark - Action

- (void)closeButtonAction {
    [self dismiss];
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
    [self dismiss];
    if (self.delegate && [self.delegate respondsToSelector:@
                          selector(PLVLWInteractMoreViewDidTapCardPush:needOpenInteract:)]) {
        [self.delegate PLVLWInteractMoreViewDidTapCardPush:self needOpenInteract:dict];
    }
}

- (void)PLVLWCardPushWidgetView:(PLVLWCardPushWidgetView *)widgetView showStatusChanged:(BOOL)show {
    [self updateButtonView:self.cardPushButtonView titleLabel:self.cardPushButtonTitleLabel display:show];
}

- (void)PLVLWCardPushWidgetView:(PLVLWCardPushWidgetView *)widgetView needShowTip:(NSString *)tip {

}

#pragma mark - PLVLWRedPacketWidgetViewDelegate

- (void)PLVLWRedPacketWidgetViewDidTap:(PLVLWRedPacketWidgetView *)widgetView {
    [self dismiss];
    if (self.delegate && [self.delegate respondsToSelector:@selector(PLVLWInteractMoreViewDidTapRedPacket:)]) {
        [self.delegate PLVLWInteractMoreViewDidTapRedPacket:self];
    }
}

#pragma mark - PLVLWLotteryWidgetViewDelegate

- (void)PLVLWLotteryWidgetViewDidClickAction:(PLVLWLotteryWidgetView *)widgetView eventName:(NSString *)eventName {
    [self dismiss];
    if (self.delegate &&[self.delegate respondsToSelector:@selector(PLVLWInteractMoreViewDidTapLottery:eventName:)]) {
        [self.delegate PLVLWInteractMoreViewDidTapLottery:self eventName:eventName];
    }
}

- (void)PLVLWLotteryWidgetView:(PLVLWLotteryWidgetView *)widgetView showStatusChanged:(BOOL)show {
    [self updateButtonView:self.lotteryButtonView titleLabel:self.lotteryButtonTitleLabel display:show];
}

#pragma mark - PLVLWWelfareLotteryWidgetViewDelegate

- (void)PLVLWWelfareLotteryWidgetViewDidClickAction:(PLVLWWelfareLotteryWidgetView *)widgetView {
    [self dismiss];
    if (self.delegate && [self.delegate respondsToSelector:@selector(PLVLWInteractMoreViewDidTapWelfareLottery:)]) {
        [self.delegate PLVLWInteractMoreViewDidTapWelfareLottery:self];
    }
}

- (void)PLVLWWelfareLotteryWidgetView:(PLVLWWelfareLotteryWidgetView *)widgetView showStatusChanged:(BOOL)show {
    [self updateButtonView:self.welfareLotteryButtonView titleLabel:self.welfareLotteryButtonTitleLabel display:show];
}


@end
