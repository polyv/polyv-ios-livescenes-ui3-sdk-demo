//
//  PLVLWSidebarWidgetView.h
//  PolyvLiveScenesDemo
//
//  Created by Dhan on 2025/2/20.
//  Copyright © 2025 PLV. All rights reserved.
//

#import <UIKit/UIKit.h>
#import <PLVLiveScenesSDK/PLVLiveScenesSDK.h>

NS_ASSUME_NONNULL_BEGIN

@class PLVLWSidebarWidgetView;

@protocol PLVLWSidebarWidgetViewDelegate <NSObject>

/// 点击卡片推送触发
- (void)PLVLWSidebarWidgetViewDidTapCardPush:(PLVLWSidebarWidgetView *)widgetView needOpenInteract:(NSDictionary *)dict;

/// 点击红包挂件触发
- (void)PLVLWSidebarWidgetViewDidTapRedPacket:(PLVLWSidebarWidgetView *)widgetView;

/// 点击抽奖挂件触发
- (void)PLVLWSidebarWidgetViewDidTapLottery:(PLVLWSidebarWidgetView *)widgetView eventName:(NSString *)eventName;

/// 点击福利抽奖挂件触发
- (void)PLVLWSidebarWidgetViewDidTapWelfareLottery:(PLVLWSidebarWidgetView *)widgetView;

/// 点击问卷抽奖挂件触发
- (void)PLVLWSidebarWidgetViewDidTapQuestionnaire:(PLVLWSidebarWidgetView *)widgetView eventName:(NSString *)eventName;

/// 点击更多按钮触发
- (void)PLVLWSidebarWidgetViewDidTapMore:(PLVLWSidebarWidgetView *)widgetView;

@end

@interface PLVLWSidebarWidgetView : UIView

@property (nonatomic, weak) id<PLVLWSidebarWidgetViewDelegate> delegate;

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
