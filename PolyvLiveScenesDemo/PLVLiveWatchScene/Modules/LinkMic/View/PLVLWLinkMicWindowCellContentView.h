//
//  PLVLWLinkMicWindowCellContentView.h
//  PolyvLiveScenesDemo
//
//  Created by Dhan on 2025/1/22.
//  Copyright © 2025 PLV. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "PLVLinkMicOnlineUser.h"

@class PLVRoomData;

NS_ASSUME_NONNULL_BEGIN

@interface PLVLWLinkMicWindowCellContentView : UIView

/// 当前视图是否在 PLVLWLinkMicWindowCell 中显示，默认YES 修改状态会决定部分控件是否显示
@property (nonatomic, assign) BOOL showInWindowCell;

/// 当前绑定的连麦用户 ID
@property (nonatomic, copy, readonly, nullable) NSString *linkMicUserId;

#pragma mark 方法
- (void)setModel:(PLVLinkMicOnlineUser *)userModel roomData:(PLVRoomData *)roomData;

@end

NS_ASSUME_NONNULL_END
