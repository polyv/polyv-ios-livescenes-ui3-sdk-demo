//
//  PLVLWCardPushWidgetView.h
//  PolyvLiveScenesDemo
//
//  Created by Dhan on 2025/2/20.
//  Copyright © 2025 PLV. All rights reserved.
//

#import "PLVLWBaseWidgetView.h"

NS_ASSUME_NONNULL_BEGIN

@class PLVLWCardPushWidgetView;

@protocol PLVLWCardPushWidgetViewDelegate <NSObject>

/// 在点击卡片领取按钮或者观看领奖倒计时结束后会执行此回调，需要互动视图打开领取入口
/// @param widgetView 卡片推送领取按钮挂件
/// @param dict 打开视图需要的参数

- (void)PLVLWCardPushWidgetView:(PLVLWCardPushWidgetView *)widgetView needOpenInteract:(NSDictionary *)dict;

/// 卡片推送挂件的显示状态改变的的回调
/// @param widgetView 卡片推送挂件
/// @param show 当前的显示状态
- (void)PLVLWCardPushWidgetView:(PLVLWCardPushWidgetView *)widgetView showStatusChanged:(BOOL)show;

/// 卡片推送挂件显示提示的回调
/// @param widgetView 卡片推送挂件
/// @param tip 当前的提示
- (void)PLVLWCardPushWidgetView:(PLVLWCardPushWidgetView *)widgetView needShowTip:(NSString *)tip;

@end

@interface PLVLWCardPushWidgetView : PLVLWBaseWidgetView

@property (nonatomic, weak) id<PLVLWCardPushWidgetViewDelegate> delegate;

/// 开启卡片推送
/// @param start 是否是开启推送 YES开启 NO取消
/// @param dict 卡片推送信息
- (void)startCardPush:(BOOL)start cardPushInfo:(NSDictionary *)dict;

/// 离开直播房间
- (void)leaveLiveRoom;

@end

NS_ASSUME_NONNULL_END
