//
//  PLVLWLotteryWidgetView.h
//  PolyvLiveScenesDemo
//
//  Created by Dhan on 2025/2/20.
//  Copyright © 2025 PLV. All rights reserved.
//

#import "PLVLWBaseWidgetView.h"

NS_ASSUME_NONNULL_BEGIN

@class PLVLWLotteryWidgetView;

@protocol PLVLWLotteryWidgetViewDelegate <NSObject>

/// 点击抽奖挂件的回调
/// @param widgetView 抽奖挂件
/// @param eventName 抽奖挂件事件名
- (void)PLVLWLotteryWidgetViewDidClickAction:(PLVLWLotteryWidgetView *)widgetView eventName:(NSString *)eventName;

/// 抽奖挂件显示状态改变的的回调
/// @param widgetView 抽奖挂件
/// @param show 当前的显示状态
- (void)PLVLWLotteryWidgetView:(PLVLWLotteryWidgetView *)widgetView showStatusChanged:(BOOL)show;

@end

@interface PLVLWLotteryWidgetView : PLVLWBaseWidgetView

@property (nonatomic, weak) id<PLVLWLotteryWidgetViewDelegate> delegate;

/// 更新抽奖挂件数据
/// @param dict 抽奖数据
- (void)updateLotteryWidgetInfo:(NSDictionary *)dict;

- (void)stopCountdownTimer;

@end

NS_ASSUME_NONNULL_END
