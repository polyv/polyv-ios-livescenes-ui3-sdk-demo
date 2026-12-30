//
//  PLVLWScrollView.h
//  PolyvLiveScenesDemo
//
//  Created by polyv on 2025/2/7.
//  Copyright © 2025 PLV. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface PLVLWScrollView : UIScrollView

@property (nonatomic, assign) CGRect skipSkinRect;
/// 播放器显示层（用于广告点击事件透传）
@property (nonatomic, weak) UIView *playerDisplayView;
/// 片头广告播放状态
@property (nonatomic, assign) BOOL advertPlaying;
/// 位于 scrollView 下方但需要优先响应触摸的媒体舞台浮层视图
@property (nonatomic, copy) NSArray<UIView *> *overlayPassthroughViews;

@end

NS_ASSUME_NONNULL_END
