//
//  PLVLWLinkMicWindowCell.h
//  PolyvLiveScenesDemo
//
//  Created by Dhan on 2025/1/22.
//  Copyright © 2025 PLV. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "PLVLinkMicOnlineUser.h"
#import "PLVLWLinkMicWindowCellContentView.h"

@class PLVRoomData;

NS_ASSUME_NONNULL_BEGIN

/// 连麦窗口Cell
@interface PLVLWLinkMicWindowCell : UICollectionViewCell

/// 连麦窗口展示视图(包含rtc画面和其它控件)
@property (nonatomic, strong, readonly) PLVLWLinkMicWindowCellContentView *rtcContentView;

#pragma mark 方法
- (void)setModel:(PLVLinkMicOnlineUser *)userModel roomData:(PLVRoomData *)roomData;

/// 切换至 显示默认内容视图 (RTC 画面)
- (void)switchToShowDefaultRtcContentView;

/// 切换至 显示外部内容视图
- (void)switchToShowExternalContentView:(UIView *)externalContentView;

@end

NS_ASSUME_NONNULL_END
