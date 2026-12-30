//
//  PLVLWLandscapeWidgetView.h
//  PolyvLiveScenesDemo
//
//  Created by polyv on 2025/4/23.
//  Copyright © 2025 PLV. All rights reserved.
//

#import <UIKit/UIKit.h>
#import <PLVLiveScenesSDK/PLVLiveScenesSDK.h>

NS_ASSUME_NONNULL_BEGIN

@class PLVLWLandscapeWidgetView;

@protocol PLVLWLandscapeWidgetViewDelegate <NSObject>

/// 点击卡片推送触发
- (void)plvLWLandscapeWidgetView:(PLVLWLandscapeWidgetView *)widgetView didTapCardPushWithInteractInfo:(NSDictionary *)info;

/// 点击红包挂件触发
- (void)plvLWLandscapeWidgetViewDidTapRedPacket:(PLVLWLandscapeWidgetView *)widgetView;

/// 点击抽奖挂件触发
- (void)plvLWLandscapeWidgetView:(PLVLWLandscapeWidgetView *)widgetView didTapLotteryWithEventName:(NSString *)eventName;

/// 点击福利抽奖挂件触发
- (void)plvLWLandscapeWidgetViewDidTapWelfareLottery:(PLVLWLandscapeWidgetView *)widgetView;

/// 点击问卷抽奖挂件触发
- (void)plvLWLandscapeWidgetView:(PLVLWLandscapeWidgetView *)widgetView didTapQuestionnaireWithEventName:(NSString *)eventName;

/// 点击更多按钮触发
- (void)plvLWLandscapeWidgetViewDidTapMore:(PLVLWLandscapeWidgetView *)widgetView;


@end

@interface PLVLWLandscapeWidgetView : UIView

/// Delegate 回调方式
@property (nonatomic, weak) id<PLVLWLandscapeWidgetViewDelegate> delegate;

/// 点击卡片推送回调
@property (nonatomic, copy) void (^onTapCardPushBlock)(PLVLWLandscapeWidgetView *widgetView, NSDictionary *info);

/// 点击红包挂件回调
@property (nonatomic, copy) void (^onTapRedPacketBlock)(PLVLWLandscapeWidgetView *widgetView);

/// 点击抽奖挂件回调
@property (nonatomic, copy) void (^onTapLotteryBlock)(PLVLWLandscapeWidgetView *widgetView, NSString *eventName);

/// 点击福利抽奖挂件回调
@property (nonatomic, copy) void (^onTapWelfareLotteryBlock)(PLVLWLandscapeWidgetView *widgetView);

/// 点击问卷抽奖挂件回调
@property (nonatomic, copy) void (^onTapQuestionnaireBlock)(PLVLWLandscapeWidgetView *widgetView, NSString *eventName);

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
