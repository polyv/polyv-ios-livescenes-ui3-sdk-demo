//
//  PLVLWInteractMoreView.h
//  PolyvLiveScenesDemo
//
//  Created by Dhan on 2025/4/7.
//  Copyright © 2025 PLV. All rights reserved.
//

#import "PLVLWBottomSheet.h"
#import <PLVLiveScenesSDK/PLVLiveScenesSDK.h>

NS_ASSUME_NONNULL_BEGIN

@class PLVLWInteractMoreView;

@protocol PLVLWInteractMoreViewDelegate <NSObject>

/// 点击卡片推送触发
- (void)PLVLWInteractMoreViewDidTapCardPush:(PLVLWInteractMoreView *)moreView needOpenInteract:(NSDictionary *)dict;

/// 点击红包挂件触发
- (void)PLVLWInteractMoreViewDidTapRedPacket:(PLVLWInteractMoreView *)widgmoreViewetView;

/// 点击抽奖挂件触发
- (void)PLVLWInteractMoreViewDidTapLottery:(PLVLWInteractMoreView *)moreView eventName:(NSString *)eventName;

/// 点击福利抽奖挂件触发
- (void)PLVLWInteractMoreViewDidTapWelfareLottery:(PLVLWInteractMoreView *)moreView;

/// 点击问卷抽奖挂件触发
- (void)PLVLWInteractMoreViewDidTapQuestionnaire:(PLVLWInteractMoreView *)moreView eventName:(NSString *)eventName;

@end

@interface PLVLWInteractMoreView : PLVLWBottomSheet

@property (nonatomic, weak) id<PLVLWInteractMoreViewDelegate> delegate;

/// 开启卡片推送
/// @param start 是否是开启推送 YES开启 NO取消
/// @param dict 卡片推送信息
- (void)startCardPush:(BOOL)start cardPushInfo:(NSDictionary *)dict;

/// 离开直播房间
- (void)leaveLiveRoom;

/// 显示
/// @param redpackMessageType 红包类型
/// @param delayTime 倒计时时间
- (void)showWithRedpackMessageType:(PLVRedpackMessageType)redpackMessageType delayTime:(NSInteger)delayTime;

/// 隐藏红包挂件
- (void)hideRedPacket;

/// 更新抽奖挂件数据
/// @param dict 抽奖数据
- (void)updateLotteryWidgetInfo:(NSDictionary *)dict;

- (void)hideLotteryWidget;

- (void)updateWelfareLotteryWidgetInfo:(NSDictionary *)dict;

- (void)hideWelfareLotteryWidget;

@end

NS_ASSUME_NONNULL_END
