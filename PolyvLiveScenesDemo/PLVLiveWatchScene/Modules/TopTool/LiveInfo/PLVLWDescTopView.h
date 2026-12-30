//
//  PLVLWDescTopView.h
//  PolyvLiveScenesDemo
//
//  Created by polyv on 2024/12/18.
//  Copyright © 2024 PLV. All rights reserved.
//

#import <UIKit/UIKit.h>

@class PLVLiveVideoChannelMenuInfo;

typedef NS_ENUM(NSInteger, PLVLWLiveStatus) {
    PLVLWLiveStatusNone = 0,   // 暂无直播
    PLVLWLiveStatusWaiting,    // 等待直播
    PLVLWLiveStatusUnStart,    // 未开始
    PLVLWLiveStatusLiving,     // 直播中
    PLVLWLiveStatusEnd,        // 直播已结束
    PLVLWLiveStatusStop,       // 直播暂停
    PLVLWLiveStatusPlayback,    // 回放中
    PLVLWLiveStatusCached       // 已缓存
};

NS_ASSUME_NONNULL_BEGIN

@interface PLVLWDescTopView : UIView

@property (nonatomic, copy) PLVLiveVideoChannelMenuInfo *channelInfo;

@property (nonatomic, assign) BOOL isPortraitMode;

/// 直播状态
@property (nonatomic, assign) PLVLWLiveStatus status;

/// 根据内容，控件宽度获取高度
+ (CGFloat)getViewHeight:(CGFloat)width channelInfo:(PLVLiveVideoChannelMenuInfo *)channelInfo;

@end

NS_ASSUME_NONNULL_END
