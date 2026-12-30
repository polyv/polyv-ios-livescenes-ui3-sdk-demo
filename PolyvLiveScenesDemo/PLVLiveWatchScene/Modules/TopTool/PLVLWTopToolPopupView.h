//
//  PLVLWTopToolPopupView.h
//  PolyvLiveScenesDemo
//
//  Created by polyv on 2025/1/8.
//  Copyright © 2025 PLV. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "PLVLWDescTopView.h"

NS_ASSUME_NONNULL_BEGIN

@class PLVRoomData;
@interface PLVLWTopToolPopupView : UIView

/// 初始化
- (instancetype)initWithRoomData:(PLVRoomData *)roomData;
- (instancetype)initWithRoomData:(PLVRoomData *)roomData isPortraitMode:(BOOL)isPortraitMode;

/// 显示弹窗
- (void)showViewWithContentType:(NSInteger )contentType;

/// 同步直播状态
- (void)updateLiveStatus:(PLVLWLiveStatus)liveStatus;

@end

NS_ASSUME_NONNULL_END
