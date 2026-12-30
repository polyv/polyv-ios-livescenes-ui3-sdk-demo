//
//  PLVLWBulletinTopView.h
//  PolyvLiveScenesDemo
//
//  Created by Dhan on 2025/5/22.
//  Copyright © 2025 PLV. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface PLVLWBulletinTopView : UIView

/// 点击公告内容区域（非关闭按钮）的回调
@property (nonatomic, copy) void(^didTapBulletinContentBlock)(NSString *content);

/// 点击关闭按钮的回调
@property (nonatomic, copy) void(^didTapCloseButtonBlock)(void);

- (void)showBulletinWithContent:(NSString *)content;

/// 根据给定的宽度计算公告 View 的实际高度
/// @param width 公告 View 的宽度
/// @return 实际需要的高度
- (CGFloat)calculateHeightForWidth:(CGFloat)width;

@end

NS_ASSUME_NONNULL_END
