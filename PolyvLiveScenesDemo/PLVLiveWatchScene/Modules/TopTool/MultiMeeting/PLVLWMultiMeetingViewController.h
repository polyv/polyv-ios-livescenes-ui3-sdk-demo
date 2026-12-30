//
//  PLVLWMultiMeetingViewController.h
//  PolyvLiveScenesDemo
//
//  Created by polyv on 2024/12/19.
//  Copyright © 2024 PLV. All rights reserved.
//

#import <UIKit/UIKit.h>

@class PLVRoomData;

NS_ASSUME_NONNULL_BEGIN

@interface PLVLWMultiMeetingViewController : UIViewController

/// 初始化
- (instancetype)initWithRoomData:(PLVRoomData *)roomData;

@end

NS_ASSUME_NONNULL_END
