//
//  PLVLWPlaybackListViewController.h
//  PolyvLiveScenesDemo
//
//  Created by polyv on 2024/12/19.
//  Copyright © 2024 PLV. All rights reserved.
//

#import <UIKit/UIKit.h>
#import <PLVLiveScenesSDK/PLVPlaybackListModel.h>

NS_ASSUME_NONNULL_BEGIN

@class PLVRoomDataManager;

@interface PLVLWPlaybackListViewController : UIViewController

///  初始化
- (instancetype)initWithRoomDataManager:(PLVRoomDataManager *)roomDataManager;

@end

NS_ASSUME_NONNULL_END
