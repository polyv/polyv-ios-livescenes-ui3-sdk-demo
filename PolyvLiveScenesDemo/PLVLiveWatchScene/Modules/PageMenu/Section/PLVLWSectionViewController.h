//
//  PLVLWSectionViewController.h
//  PolyvLiveScenesDemo
//
//  Created by polyv on 2024/12/19.
//  Copyright © 2024 PLV. All rights reserved.
//

#import <UIKit/UIKit.h>
#import <PLVLiveScenesSDK/PLVLivePlaybackSectionModel.h>

NS_ASSUME_NONNULL_BEGIN

@class PLVRoomDataManager;

@protocol PLVLWSectionViewControllerDelegate;

@interface PLVLWSectionViewController : UIViewController

@property (nonatomic, weak) id <PLVLWSectionViewControllerDelegate>delegate;

/// 初始化
- (instancetype)initWithRoomDataManager:(PLVRoomDataManager *)roomDataManager;

- (void)requestData;

@end

@protocol PLVLWSectionViewControllerDelegate <NSObject>

- (NSTimeInterval)plvLWSectionViewGetPlayerCurrentTime:(PLVLWSectionViewController *)PLVLWSectionViewController;

- (void)plvLWSectionView:(PLVLWSectionViewController *)PLVLWSectionViewController seekTime:(NSTimeInterval)time;

@end

NS_ASSUME_NONNULL_END
