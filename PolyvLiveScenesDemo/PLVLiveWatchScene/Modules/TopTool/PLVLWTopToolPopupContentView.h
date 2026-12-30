//
//  PLVLWTopToolPopupContentView.h
//  PolyvLiveScenesDemo
//
//  Created by polyv on 2025/1/8.
//  Copyright © 2025 PLV. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "PLVLWDescTopView.h"

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(NSInteger, PLVLWTopToolPopupType) {
    PLVLWTopToolPopupTypeNone = 1,
    PLVLWTopToolPopupTypeMeetings = 2,
    PLVLWTopToolPopupTypeLiveInfo = 3
};

@class PLVRoomData;

@interface PLVLWTopToolPopupContentView : UIView


@property (nonatomic, strong) UIButton *closeButton;
@property (nonatomic, strong) UILabel *titleLabel;

/// 初始化
- (instancetype)initWithRoomData:(PLVRoomData *)roomData isPortraitMode:(BOOL)isPortraitMode;
- (void)showWithType:(PLVLWTopToolPopupType )type;

/// 同步直播状态
- (void)updateLiveStatus:(PLVLWLiveStatus)liveStatus;

@end

NS_ASSUME_NONNULL_END
