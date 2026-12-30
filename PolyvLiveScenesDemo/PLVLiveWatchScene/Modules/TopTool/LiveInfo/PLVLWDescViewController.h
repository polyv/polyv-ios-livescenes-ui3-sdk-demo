//
//  PLVLWDescViewController.h
//  PolyvLiveScenesDemo
//
//  Created by polyv on 2024/12/18.
//  Copyright © 2024 PLV. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "PLVLWDescTopView.h"

@class PLVLiveVideoChannelMenuInfo;

NS_ASSUME_NONNULL_BEGIN

@interface PLVLWDescViewController : UIViewController

- (instancetype)initWithChannelInfo:(PLVLiveVideoChannelMenuInfo *)channelInfo content:(NSString *)content;
- (instancetype)initWithChannelInfo:(PLVLiveVideoChannelMenuInfo *)channelInfo content:(NSString *)content isPortraitMode:(BOOL)isPortraitMode;

/// 直播状态改变时调用
- (void)updateLiveStatus:(PLVLWLiveStatus)liveStatus;

@end

NS_ASSUME_NONNULL_END
