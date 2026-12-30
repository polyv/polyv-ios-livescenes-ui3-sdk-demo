//
//  PLVLWPlaybackSheetView.h
//  PolyvLiveScenesDemo
//
//  Created by polyv on 2025/5/9.
//  Copyright © 2025 PLV. All rights reserved.
//

#import "PLVLWBottomSheet.h"

NS_ASSUME_NONNULL_BEGIN

@class PLVRoomDataManager;

@interface PLVLWPlaybackSheetView : PLVLWBottomSheet

- (instancetype)initWithSheetHeight:(CGFloat)sheetHeight roomDataManager:(PLVRoomDataManager *)roomDataManager;

@end

NS_ASSUME_NONNULL_END
