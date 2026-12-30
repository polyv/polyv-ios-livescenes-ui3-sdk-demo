//
//  PLVSAFinishStreamerSheet.h
//  PLVLiveScenesDemo
//
//  Created by MissYasiky on 2021/6/11.
//  Copyright © 2021 PLV. All rights reserved.
//

#import "PLVSABottomSheet.h"

NS_ASSUME_NONNULL_BEGIN

@class PLVRoomData;

@interface PLVSAFinishStreamerSheet : PLVSABottomSheet

/// 初始化
- (instancetype)initWithRoomData:(PLVRoomData *)roomData;

/// 显示
- (void)showInView:(UIView *)parentView finishAction:(void (^)(void))finishHandler;

@end

NS_ASSUME_NONNULL_END
