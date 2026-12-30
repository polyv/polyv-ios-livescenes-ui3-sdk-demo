//
//  PLVLWWelfareLotteryWidgetView.h
//  PolyvLiveScenesDemo
//
//  Created by Dhan on 2025/2/20.
//  Copyright © 2025 PLV. All rights reserved.
//

#import "PLVLWBaseWidgetView.h"

NS_ASSUME_NONNULL_BEGIN

@class PLVLWWelfareLotteryWidgetView;

@protocol PLVLWWelfareLotteryWidgetViewDelegate <NSObject>

/// 点击抽奖挂件的回调
/// @param widgetView 抽奖挂件
- (void)PLVLWWelfareLotteryWidgetViewDidClickAction:(PLVLWWelfareLotteryWidgetView *)widgetView;

/// 抽奖挂件显示状态改变的的回调
/// @param widgetView 抽奖挂件
/// @param show 当前的显示状态
- (void)PLVLWWelfareLotteryWidgetView:(PLVLWWelfareLotteryWidgetView *)widgetView showStatusChanged:(BOOL)show;

@end

@interface PLVLWWelfareLotteryWidgetView : PLVLWBaseWidgetView

@property (nonatomic, weak) id<PLVLWWelfareLotteryWidgetViewDelegate> delegate;

/// 更新抽奖挂件数据
///  @param dict 抽奖数据
- (void)updateWelfareLotteryWidgetInfo:(NSDictionary *)dict;

- (void)stopCountdownTimer;

@end

NS_ASSUME_NONNULL_END
