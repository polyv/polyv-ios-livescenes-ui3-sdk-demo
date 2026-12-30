//
//  PLVLWCommodityPushView.h
//  PolyvLiveScenesDemo
//
//  Created by Dhan on 2025/2/13.
//  Copyright © 2025 PLV. All rights reserved.
//

#import <UIKit/UIKit.h>
#import <PLVLiveScenesSDK/PLVCommodityModel.h>

NS_ASSUME_NONNULL_BEGIN

@class PLVRoomData;

@protocol PLVLWCommodityPushViewDelegate <NSObject>

/// 点击商品的回调
/// @param commodity 商品详情模型
- (void)PLVLWCommodityPushViewDidClickCommodityDetail:(PLVCommodityModel *)commodity;

/// 点击职位详情的回调
/// @param data 商品详情数据
- (void)PLVLWCommodityPushViewDidShowJobDetail:(NSDictionary *)data;

/// 商品库小卡片显示隐藏回调
- (void)PLVLWCommodityPushViewDidShow:(BOOL)show;

/// 点击商品讲解
- (void)PLVLWCommodityPushViewDidClickExplained:(PLVCommodityModel *)commodity;

@end

@interface PLVLWCommodityPushView : UIView

@property (nonatomic, strong) PLVCommodityModel *model;

@property (nonatomic, weak) id<PLVLWCommodityPushViewDelegate> delegate;

@property (nonatomic, assign) CGFloat visibleMinY;

- (instancetype)initWithRoomData:(PLVRoomData *)roomData;

- (void)showOnView:(UIView *)superView initialFrame:(CGRect)initialFrame;

- (void)hide;

// 上报日志
- (void)reportTrackEvent;

/// 更新商品点击的次数
- (void)updateProductClickTimes:(NSDictionary *)dict;

/// 发送商品点击事件
- (void)sendProductClickedEvent:(PLVCommodityModel *)model;

@end

NS_ASSUME_NONNULL_END
