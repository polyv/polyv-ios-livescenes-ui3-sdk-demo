//
//  PLVLWRedPacketWidgetView.h
//  PolyvLiveScenesDemo
//
//  Created by Dhan on 2025/2/20.
//  Copyright © 2025 PLV. All rights reserved.
//

#import "PLVLWBaseWidgetView.h"
#import <PLVLiveScenesSDK/PLVLiveScenesSDK.h>

NS_ASSUME_NONNULL_BEGIN

@class PLVLWRedPacketWidgetView;

@protocol PLVLWRedPacketWidgetViewDelegate <NSObject>

/// 点击红包挂件触发
- (void)PLVLWRedPacketWidgetViewDidTap:(PLVLWRedPacketWidgetView *)widgetView;

@end

@interface PLVLWRedPacketWidgetView : PLVLWBaseWidgetView

@property (nonatomic, weak) id<PLVLWRedPacketWidgetViewDelegate> delegate;

/// 显示
/// @param redpackMessageType 红包类型
/// @param delayTime 倒计时时间
- (void)showWithRedpackMessageType:(PLVRedpackMessageType)redpackMessageType delayTime:(NSInteger)delayTime;

@end

NS_ASSUME_NONNULL_END
