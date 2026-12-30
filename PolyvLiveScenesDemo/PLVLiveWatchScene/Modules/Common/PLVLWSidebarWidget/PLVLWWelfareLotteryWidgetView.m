//
//  PLVLWWelfareLotteryWidgetView.m
//  PolyvLiveScenesDemo
//
//  Created by Dhan on 2025/2/20.
//  Copyright © 2025 PLV. All rights reserved.
//

#import "PLVLWWelfareLotteryWidgetView.h"
#import "PLVLWUtils.h"
#import "PLVMultiLanguageManager.h"
#import <PLVLiveScenesSDK/PLVLiveScenesSDK.h>

@interface PLVLWWelfareLotteryWidgetView ()

/// 数据
@property (nonatomic, strong) NSTimer *countdownTimer;
@property (nonatomic, assign) NSTimeInterval countdownInterval;

@end

@implementation PLVLWWelfareLotteryWidgetView

#pragma mark - [ Life Cycle ]

- (void)dealloc {
    [self stopCountdownTimer];
}

- (instancetype)init {
    self = [super initWithImage:[PLVLWUtils imageForWatchResource:@"plvlw_widget_btn_lottery"] text:PLVLocalizedString(@"福利抽奖")];
    if (self) {
        typeof(self) __weak weakSelf = self;
        self.tapAction = ^{
            if (weakSelf.delegate && [weakSelf.delegate respondsToSelector:@selector(PLVLWWelfareLotteryWidgetViewDidClickAction:)]) {
                [weakSelf.delegate PLVLWWelfareLotteryWidgetViewDidClickAction:weakSelf];
            }
        };
    }
    return self;
}

#pragma mark - [ Public Methods ]

- (void)updateWelfareLotteryWidgetInfo:(NSDictionary *)dict {
    BOOL isShow = PLV_SafeBoolForDictKey(dict, @"hasPendant");
    if (self.delegate && [self.delegate respondsToSelector:@selector(PLVLWWelfareLotteryWidgetView:showStatusChanged:)]) {
        [self.delegate PLVLWWelfareLotteryWidgetView:self showStatusChanged:isShow];
    }
    if (!isShow) {
        [self stopCountdownTimer];
        return;
    }

    NSString *iconUrl = PLV_SafeStringForDictKey(dict, @"iconUrl");
    self.textLabel.text = PLV_SafeStringForDictKey(dict, @"content");

    if ([PLVFdUtil checkStringUseable:iconUrl]) {
        [self.imageView sd_setImageWithURL:[NSURL URLWithString:iconUrl]];
    } else {
        UIImage *image = [PLVLWUtils imageForWatchResource:PLVLocalizedString(@"plvlw_widget_btn_lottery")];
        [self.imageView setImage:image];
    }

    self.countdownInterval = PLV_SafeIntegerForDictKey(dict, @"countdownTime");
    if (self.countdownInterval > 0) {
        self.textLabel.text = [PLVFdUtil secondsToString2:self.countdownInterval];
        if (!_countdownTimer) {
            [self startCountdownTimer];
        }
    } else {
        [self stopCountdownTimer];
        self.countdownInterval = 0;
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
//        [self showWidgetPopupViewWithTitle:PLVLocalizedString(@"福利抽奖即将开始")];
    }
    self.textLabel.text = [PLVFdUtil secondsToString2:self.countdownInterval];
}

@end
