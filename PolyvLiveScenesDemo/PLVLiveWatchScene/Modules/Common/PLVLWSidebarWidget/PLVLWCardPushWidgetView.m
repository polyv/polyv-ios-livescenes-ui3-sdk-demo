//
//  PLVLWCardPushWidgetView.m
//  PolyvLiveScenesDemo
//
//  Created by Dhan on 2025/2/20.
//  Copyright © 2025 PLV. All rights reserved.
//

#import "PLVLWCardPushWidgetView.h"
#import "PLVLWUtils.h"
#import "PLVMultiLanguageManager.h"
#import <PLVLiveScenesSDK/PLVLiveScenesSDK.h>

@interface PLVLWCardPushWidgetView ()

/// 数据
@property (nonatomic, copy) NSString *channelId;
@property (nonatomic, copy) NSString *cardId;
@property (nonatomic, copy, readonly) NSString *localWatchTimeKey; //本地保存观看时长的 key
@property (nonatomic, strong) dispatch_source_t countdownTimer; // 观看时长计时器
@property (nonatomic, strong) NSDictionary *cardDict; // 卡片推送的socket消息
@property (nonatomic, assign) NSInteger conditionTime; // 达到奖励的时间限制
@property (nonatomic, assign) NSInteger watchTime; // 已经观看直播的时间（包含本地已经保存的时长）
@property (nonatomic, assign) BOOL enterEnabled; // 是否隐藏卡片入口
@property (nonatomic, assign) BOOL canOpenCard; // 是否能开启卡片弹窗(在倒计时结束前不能打开)
@property (nonatomic, copy) NSString *countdownMessage;

@end

@implementation PLVLWCardPushWidgetView

#pragma mark - Life Cycle

- (instancetype)init {
    self = [super initWithImage:[PLVLWUtils imageForWatchResource:@"plvlw_widget_btn_card_push"] text:PLVLocalizedString(@"领取")];
    typeof(self) __weak weakSelf = self;
    self.tapAction = ^{
        if (weakSelf.canOpenCard) {
            [weakSelf callbackForNeedOpenInteract];
        } else {
            [weakSelf callbackForNeedShowTip];
        }
    };
    return self;
}

#pragma mark - [ Public Method ]

- (void)startCardPush:(BOOL)start cardPushInfo:(NSDictionary *)dict {
    if (start) { //开始推送卡片
        if (![PLVFdUtil checkDictionaryUseable:dict]) {
            return;
        }

        self.cardDict = dict;
        self.channelId = PLV_SafeStringForDictKey(dict, @"roomId");
        self.cardId = PLV_SafeStringForDictKey(dict, @"id");
        __weak typeof(self) weakSelf = self;
        [self loadCardPushWithRoomId:self.channelId cardId:self.cardId completion:^(NSDictionary *cardDict) {
            if ([PLVFdUtil checkDictionaryUseable:cardDict]) {
                [weakSelf setCardPushButtonViewWithCardInfo:cardDict];
            }
        }];
    } else { // 取消卡片推送
        [self callbackForShowStatusChanged:NO];
        [self saveLocalWatchTime];
        [self cancelDispatchTimer];
    }
}

- (void)leaveLiveRoom {
    [self saveLocalWatchTime];
    [self cancelDispatchTimer];
}

#pragma mark - [ Private Method ]

- (void)loadCardPushWithRoomId:(NSString *)roomId cardId:(NSString *)cardId completion:(void (^)(NSDictionary *cardDict))completion {
    [PLVLiveVideoAPI requestCardPushInfoWithChannelId:roomId cardPushId:cardId completion:completion failure:^(NSError * _Nonnull error) {}];
}

- (void)setCardPushButtonViewWithCardInfo:(NSDictionary *)cardDict {
    self.canOpenCard = YES;
    self.textLabel.text = PLVLocalizedString(@"领取");;
    // 是否隐藏挂件
    self.enterEnabled = PLV_SafeBoolForDictKey(cardDict, @"enterEnabled");
    BOOL needHidden = !self.enterEnabled;

    // 设置 button 图片
    NSString *imageType = PLV_SafeStringForDictKey(cardDict, @"imageType");
    if ([imageType isEqualToString:@"redpack"] || [imageType isEqualToString:@"giftbox"]) {
        NSString *imageName = [imageType isEqualToString:@"redpack"] ? PLVLocalizedString(@"plvlw_widget_btn_red_packet") : PLVLocalizedString(@"plvlw_widget_btn_lottery");
        UIImage *image = [PLVLWUtils imageForWatchResource:imageName];
        [self.imageView setImage:image];
    } else if ([imageType isEqualToString:@"custom"]) {
        NSString *imageURLString = PLV_SafeStringForDictKey(cardDict, @"enterImage");
        if ([PLVFdUtil checkStringUseable:imageURLString]) {
            NSURL *imageURL = [NSURL URLWithString:imageURLString];
            if (imageURL && !imageURL.scheme) {
                imageURL = [NSURL URLWithString:[@"https:" stringByAppendingString:imageURL.absoluteString]];
            }
            [PLVLWUtils setImageView:self.imageView url:imageURL placeholderImage:[PLVLWUtils imageForWatchResource:@"plvlw_widget_btn_card_push"]];
        }
    }

    // 观看条件
    NSString *showCondition = PLV_SafeStringForDictKey(cardDict, @"showCondition");
    if ([showCondition isEqualToString:@"WATCH"]) { // 需要观看
        // 观看时长(ms)
        NSInteger watchConditionTime = PLV_SafeIntegerForDictKey(cardDict, @"conditionValue")/1000;
        self.conditionTime = watchConditionTime;

        // 开始观看倒计时
        NSInteger localWatchTime = self.localWatchTime;
        if (watchConditionTime > 0 && watchConditionTime > localWatchTime) {
            needHidden = NO;
            self.canOpenCard = NO;
            __weak typeof(self) weakSelf = self;
            [self startCountdownWithLocalWatchTime:localWatchTime endCallback:^{
                [weakSelf countdownEndCallback];
            }];
        } else if (watchConditionTime == 0 && localWatchTime == 0){
            // 设置观看时间，记录本地观看记录
            self.watchTime = 1;
            [self saveLocalWatchTime];
            [self callbackForNeedOpenInteract];
        }

        // 提示弹窗
        self.countdownMessage = PLV_SafeStringForDictKey(cardDict, @"countdownMsg");
        [self callbackForNeedShowTip];
        [self setNeedsLayout];
    }
    [self callbackForShowStatusChanged:!needHidden];
}

- (void)startCountdownWithLocalWatchTime:(NSInteger)watchTime endCallback:(void (^)(void))callback {
    self.watchTime = watchTime;
    dispatch_queue_t quene = dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0);
    self.countdownTimer = dispatch_source_create(DISPATCH_SOURCE_TYPE_TIMER, 0, 0, quene);
    dispatch_source_set_timer(self.countdownTimer, DISPATCH_TIME_NOW, 1.0 * NSEC_PER_SEC, 0);
    __weak typeof(self) weakSelf = self;
    dispatch_source_set_event_handler(self.countdownTimer, ^{
        dispatch_async(dispatch_get_main_queue(), ^{
            if (weakSelf.watchTime >= weakSelf.conditionTime) {
                callback ? callback() : nil;
            } else {
                NSInteger remainingTime = weakSelf.conditionTime - weakSelf.watchTime;
                NSString *watchTimeText = [NSString stringWithFormat:@"%02ld:%02ld:%02ld",lround(floor(remainingTime / 60 / 60)), lround(floor(remainingTime / 60)) % 60, lround(floor(remainingTime)) % 60];
                self.textLabel.text = [NSString stringWithFormat:@"%@", watchTimeText];
                weakSelf.watchTime ++;
            }
        });
    });
    dispatch_resume(self.countdownTimer);
}

- (void)countdownEndCallback {
    self.textLabel.text = PLVLocalizedString(@"领取");
    self.canOpenCard = YES;
    [self setNeedsLayout];

    [self saveLocalWatchTime];
    [self cancelDispatchTimer];
    [self callbackForNeedOpenInteract];
    [self callbackForShowStatusChanged:self.enterEnabled];
}

- (void)saveLocalWatchTime {
    if (self.countdownTimer && self.watchTime > self.localWatchTime) {
        [[NSUserDefaults standardUserDefaults] setInteger:self.watchTime forKey:self.localWatchTimeKey];
        [[NSUserDefaults standardUserDefaults] synchronize];
    }
}

- (void)cancelDispatchTimer {
    if (self.countdownTimer) {
        dispatch_cancel(self.countdownTimer);
        self.countdownTimer = nil;
    }
}

#pragma mark - Getter & Setter

- (NSString *)localWatchTimeKey {
    return [NSString stringWithFormat:@"PLVLWLiveWatchTimeKey%@-%@", self.channelId, self.cardId];
}

- (NSInteger)localWatchTime {
    NSInteger localWatchTime = [[NSUserDefaults standardUserDefaults] integerForKey:self.localWatchTimeKey];
    return localWatchTime;
}

#pragma mark - Callback

- (void)callbackForNeedOpenInteract {
    plv_dispatch_main_async_safe(^{
        if (self.delegate && [self.delegate respondsToSelector:@selector(PLVLWCardPushWidgetView:needOpenInteract:)]) {
            [self.delegate PLVLWCardPushWidgetView:self needOpenInteract:self.cardDict];
        }
    })
}

- (void)callbackForShowStatusChanged:(BOOL)showStatus {
    if (self.delegate && [self.delegate respondsToSelector:@selector(PLVLWCardPushWidgetView:showStatusChanged:)]) {
        [self.delegate PLVLWCardPushWidgetView:self showStatusChanged:showStatus];
    }
}

- (void)callbackForNeedShowTip {
    NSString *tip = [PLVFdUtil checkStringUseable:self.countdownMessage] ? self.countdownMessage : PLVLocalizedString(@"连续观看有奖励哦");
    if (self.delegate && [self.delegate respondsToSelector:@selector(PLVLWCardPushWidgetView:needShowTip:)]) {
        [self.delegate PLVLWCardPushWidgetView:self needShowTip:tip];
    }
}

@end
