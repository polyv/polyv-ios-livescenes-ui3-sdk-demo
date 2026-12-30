//
//  PLVRewardDisplayView.h
//  PolyvLiveScenesDemo
//
//  Created by Lincal on 2019/12/5.
//  Copyright © 2019 polyv. All rights reserved.
//

#import <UIKit/UIKit.h>
#import <PLVLiveScenesSDK/PLVUserLevel.h>

#import "PLVGiveRewardGoodsButton.h"

/// 打赏展示视图 宽度
static const CGFloat PLVDisplayViewWidth = 290;
/// 新版观看场景打赏展示视图 高度
static const CGFloat PLVLWDisplayViewHeight = 36;

NS_ASSUME_NONNULL_BEGIN

/// 打赏展示视图 即将从父视图中移除的回调定义
typedef void (^PLVRewardDisplayViewWillRemovedBlock)(void);

/// 打赏展示视图
@interface PLVRewardDisplayView : UIView

/// 所展示的礼物模型
@property (nonatomic, strong, readonly) PLVRewardGoodsModel * model;

/// 打赏展示视图 即将从父视图中移除回调
@property (nonatomic, strong) PLVRewardDisplayViewWillRemovedBlock willRemoveBlock;

/// 创建打赏展示视图
+ (instancetype)displayViewWithModel:(PLVRewardGoodsModel *)model
                            goodsNum:(NSInteger)goodsNum
                          personName:(NSString *)personName
                        personAvatar:(NSString * _Nullable)personAvatar;

- (void)updateUserLevels:(NSArray<PLVUserLevel *> *)userLevels personName:(NSString *)personName;

/// 展示数量放大动画
- (void)showNumAnimation;

@end

NS_ASSUME_NONNULL_END
