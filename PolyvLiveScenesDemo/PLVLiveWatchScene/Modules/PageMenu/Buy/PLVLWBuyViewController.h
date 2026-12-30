//
//  PLVLWBuyViewController.h
//  PolyvLiveScenesDemo
//
//  Created by polyv on 2024/12/19.
//  Copyright © 2024 PLV. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@class PLVLWBuyViewController, PLVCommodityModel;
@class PLVRoomData;

@protocol PLVLWBuyViewControllerDelegate <NSObject>

/// 点击商品库中商品的回调
/// @param viewController 商品库页面控制器
/// @param commodity 商品详情模型
- (void)plvLWClickProductInViewController:(PLVLWBuyViewController *)viewController commodityModel:(PLVCommodityModel *)commodity;

/// 点击商品库中商品讲解的回调
/// @param viewController 商品库页面控制器
/// @param commodity 商品模型
- (void)plvLWClickProductExplainedInViewController:(PLVLWBuyViewController *)viewController commodityModel:(PLVCommodityModel *)commodity;

/// 点击职位详情的回调
/// @param viewController 商品库页面控制器
/// @param data 商品详情数据
- (void)plvLWBuyViewController:(PLVLWBuyViewController *)viewController didShowJobDetail:(NSDictionary *)data;

/// 点击商品详情的回调
/// @param viewController 商品库页面控制器
/// @param data 商品详情数据
- (void)plvLWBuyViewController:(PLVLWBuyViewController *)viewController didShowProductDetail:(NSDictionary *)data;

/// 关闭商品库弹窗页面的回调
- (void)plvLWCloseProductViewInViewController:(PLVLWBuyViewController *)viewController;

@end

/// 边看边买 商品列表 页面
@interface PLVLWBuyViewController : UIViewController

@property (nonatomic, strong, readonly) UIView *contentBackgroudView;

@property (nonatomic, weak) id<PLVLWBuyViewControllerDelegate> delegate;

/// 初始化
- (instancetype)initWithRoomData:(PLVRoomData *)roomData;

/// 更新用户信息
/// 在用户的信息改变后进行通知
- (void)updateUserInfo;

@end

NS_ASSUME_NONNULL_END
