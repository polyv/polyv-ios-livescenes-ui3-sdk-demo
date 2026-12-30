//
//  PLVLWOnlineListViewController.h
//  PolyvLiveScenesDemo
//
//  Created by polyv on 2024/12/19.
//  Copyright © 2024 PLV. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "PLVChatUser.h"

NS_ASSUME_NONNULL_BEGIN

@class PLVRoomData;

@protocol PLVLWOnlineListViewControllerDelegate;

@interface PLVLWOnlineListViewController : UIViewController

@property (nonatomic, weak) id <PLVLWOnlineListViewControllerDelegate>delegate;

/// 初始化
- (instancetype)initWithRoomData:(PLVRoomData *)roomData;

- (void)updateOnlineList:(NSArray <PLVChatUser *>*)onlineList;

@end

@protocol PLVLWOnlineListViewControllerDelegate <NSObject>

- (void)plvLWOnlineListViewControllerWannaShowRule:(PLVLWOnlineListViewController *)viewController;

- (void)plvLWOnlineListViewControllerNeedUpdateOnlineList:(PLVLWOnlineListViewController *)viewController;

@end

NS_ASSUME_NONNULL_END
