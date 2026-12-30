//
//  PLVLWLotteryWidgetView.m
//  PolyvLiveScenesDemo
//
//  Created by Dhan on 2025/2/20.
//  Copyright © 2025 PLV. All rights reserved.
//

#import "PLVLWLotteryWidgetView.h"
#import "PLVLWUtils.h"
#import "PLVMultiLanguageManager.h"
#import <PLVLiveScenesSDK/PLVLiveScenesSDK.h>

@interface PLVLWLotteryWidgetView ()

/// 数据
@property (nonatomic, strong) NSTimer *countdownTimer;
@property (nonatomic, assign) NSTimeInterval countdownInterval;
@property (nonatomic, copy) NSString *eventName;

@end

@implementation PLVLWLotteryWidgetView

#pragma mark - [ Life Cycle ]

- (void)dealloc {
    [self stopCountdownTimer];
}

- (instancetype)init {
    self = [super initWithImage:[PLVLWUtils imageForWatchResource:@"plvlw_widget_btn_lottery"] text:PLVLocalizedString(@"抽奖")];
    if (self) {
        typeof(self) __weak weakSelf = self;
        self.tapAction = ^{
            if (weakSelf.delegate && [weakSelf.delegate respondsToSelector:@selector(PLVLWLotteryWidgetViewDidClickAction:eventName:)]) {
                [weakSelf.delegate PLVLWLotteryWidgetViewDidClickAction:weakSelf eventName:weakSelf.eventName];
            }
        };
    }
    return self;
}

#pragma mark - [ Public Methods ]
- (void)updateLotteryWidgetInfo:(NSDictionary *)dict {
    NSString *eventName = PLV_SafeStringForDictKey(dict, @"event");
    self.eventName = eventName;
    if ([eventName isEqualToString:@"CLICK_LOTTERY_PENDANT"]) {
        BOOL isShow = PLV_SafeBoolForDictKey(dict, @"isShow");
        if (!isShow) {
            [self hideWidgetView];
            return;
        }

        if (self.delegate && [self.delegate respondsToSelector:@selector(PLVLWLotteryWidgetView:showStatusChanged:)]) {
            [self.delegate PLVLWLotteryWidgetView:self showStatusChanged:isShow];
        }

        NSString *iconUrl = PLV_SafeStringForDictKey(dict, @"iconUrl");
        NSString *status = PLV_SafeStringForDictKey(dict, @"status");
        if ([PLVFdUtil checkStringUseable:iconUrl]) {
            [self.imageView sd_setImageWithURL:[NSURL URLWithString:iconUrl]];
        } else {
            UIImage *image = [PLVLWUtils imageForWatchResource:PLVLocalizedString(@"plvlw_widget_btn_lottery")];
            [self.imageView setImage:image];
        }
        if ([status isEqualToString:@"delayTime"]) {
            // delayTime:倒计时状态（需要显示倒计时时间）
            self.countdownInterval = PLV_SafeIntegerForDictKey(dict, @"delayTime");
            self.textLabel.text = [PLVFdUtil secondsToString2:self.countdownInterval];
            if (!_countdownTimer) {
                [self startCountdownTimer];
            }
        } else {
            [self stopCountdownTimer];
            self.countdownInterval = 0;
            if ([status isEqualToString:@"running"]) {
                self.textLabel.text = PLVLocalizedString(@"开奖中");
            } else if ([status isEqualToString:@"over"]) {
                self.textLabel.text = PLVLocalizedString(@"已开奖");
            }
        }
    }
}

- (void)hideWidgetView {
    [self stopCountdownTimer];
    if (self.delegate && [self.delegate respondsToSelector:@selector(PLVLWLotteryWidgetView:showStatusChanged:)]) {
        [self.delegate PLVLWLotteryWidgetView:self showStatusChanged:NO];
    }
}

#pragma mark - [ Private Method ]
- (void)startCountdownTimer {
    if (_countdownTimer) { [self stopCountdownTimer]; }
    _countdownTimer = [NSTimer scheduledTimerWithTimeInterval:1.0 target:[PLVFWeakProxy proxyWithTarget:self] selector:@selector(countdownTimerEvent:) userInfo:nil repeats:YES];
    [[NSRunLoop currentRunLoop] addTimer:_countdownTimer forMode:NSRunLoopCommonModes];
}

- (void)stopCountdownTimer{
    if (_countdownTimer) {
        [_countdownTimer invalidate];
        _countdownTimer = nil;
    }
}

#pragma mark - [ Event ]

#pragma mark Timer
- (void)countdownTimerEvent:(NSTimer *)timer {
    self.countdownInterval -= 1;
    if (self.countdownInterval < 0) {
        [self stopCountdownTimer];
        return;
    }
    if (self.countdownInterval <= 3) {
//        [self showWidgetPopupViewWithTitle:PLVLocalizedString(@"抽奖即将开始")];
    }
    self.textLabel.text = [PLVFdUtil secondsToString2:self.countdownInterval];
}

#pragma mark Action
- (void)widgetTapAction {
    if (self.countdownInterval > 3) {
//        [self showWidgetPopupViewWithTitle:PLVLocalizedString(@"抽奖暂未开始")];
    }
    if (self.delegate && [self.delegate respondsToSelector:@selector(PLVLWLotteryWidgetViewDidClickAction:eventName:)]) {
        [self.delegate PLVLWLotteryWidgetViewDidClickAction:self eventName:self.eventName];
    }
}

@end
