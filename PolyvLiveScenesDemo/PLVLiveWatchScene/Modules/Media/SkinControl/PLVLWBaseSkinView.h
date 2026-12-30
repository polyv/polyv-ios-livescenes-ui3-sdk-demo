//
//  PLVLWBaseSkinView.h
//  PolyvLiveScenesDemo
//
//  Created by polyv on 2025/2/6.
//  Copyright © 2025 PLV. All rights reserved.
//

#import <UIKit/UIKit.h>
#import <PLVLiveScenesSDK/PLVLiveScenesSDK.h>
#import "PLVProgressSlider.h"
#import "PLVRoomData.h"

NS_ASSUME_NONNULL_BEGIN

@class PLVLWDocumentPageTool;

typedef NS_ENUM(NSInteger, PLVLWBaseSkinViewType) {
    PLVLWBaseSkinViewTypeLive = 0, // 直播
    PLVLWBaseSkinViewTypePlayback = 1, // 回放
};

@protocol PLVLWBaseSkinViewDelegate;

@interface PLVLWBaseSkinView : UIView

@property (nonatomic, weak) id <PLVLWBaseSkinViewDelegate> baseDelegate;
@property (nonatomic, assign) BOOL skinShow;
@property (nonatomic, assign, readonly) PLVLWBaseSkinViewType skinViewType;
/// 当前播放的视频是否为竖屏视频（9:16）；由外部在布局时赋值，赋值后自动触发重新布局
@property (nonatomic, assign) BOOL isVerticalVideo;
/// 是否允许亮度/音量手势调节；由外部按场景模板和视频方向控制
@property (nonatomic, assign) BOOL mediaAdjustGestureEnabled;

#pragma mark -- 数据
@property (nonatomic, weak, readonly) PLVRoomData *roomData; // 直播间数据

#pragma mark -- 上方工具栏
@property (nonatomic, strong) CAGradientLayer * topShadowLayer; // 顶部阴影背景 (负责展示 阴影背景)

#pragma mark -- 下方工具栏
@property (nonatomic, strong) CAGradientLayer * bottomShadowLayer; // 底部阴影背景 (负责展示 阴影背景)
@property (nonatomic, strong) UIButton * playButton;
@property (nonatomic, strong) UIButton * danmuButton;
@property (nonatomic, strong) UIButton * fullScreenButton;

@property (nonatomic, strong) UIButton * refreshButton;   // 仅直播
@property (nonatomic, strong) UILabel * currentTimeLabel; // 仅直播回放
@property (nonatomic, strong) UILabel * durationLabel;    // 仅直播回放
@property (nonatomic, strong) PLVProgressSlider * progressSlider; // 仅直播回放
@property (nonatomic, strong) PLVLWDocumentPageTool *documentPageTool; // 三分屏 PPT 翻页工具

#pragma mark -- 点击事件
@property (nonatomic, strong) UITapGestureRecognizer * tapGR;
@property (nonatomic, strong) UIPanGestureRecognizer * panGR;
@property (nonatomic, strong) UITapGestureRecognizer * doubleTapGR;

#pragma mark -- 方法
- (instancetype)initWithRoomData:(PLVRoomData *)roomData;

/// 更新回放进度（仅回放类型皮肤有效）
- (void)updatePlaybackProgress:(CGFloat)downloadProgress
                playedProgress:(CGFloat)playedProgress
                      duration:(NSTimeInterval)duration
                currentTimeStr:(NSString *)currentTimeStr
                   durationStr:(NSString *)durationStr;

/// 工具方法 (与 PLVLWBaseSkinView 类本身没有逻辑关联，仅业务上相关)
+ (BOOL)checkView:(UIView *)otherView canBeHandlerForTouchPoint:(CGPoint)point onSkinView:(nonnull PLVLWBaseSkinView *)skinView;

/// 更新 PPT 页码状态
- (void)setupDocumentPageNumber:(NSUInteger)pageNumber totalPage:(NSUInteger)totalPage maxNextNumber:(NSUInteger)maxNextNumber;

/// 设置 PPT 是否在主屏
- (void)setupMainSpeakerPPTOnMain:(BOOL)mainSpeakerPPTOnMain;

/// 清理播放器亮度/音量调节提示及延迟隐藏任务
- (void)cleanMediaAdjustHUD;

@end

@protocol PLVLWBaseSkinViewDelegate <NSObject>

/// 播放按钮点击
- (void)plvLWBaseSkinViewPlayButtonClicked:(PLVLWBaseSkinView *)skinView wannaPlay:(BOOL)wannaPlay;

/// 进度条拖拽
- (void)plvLWBaseSkinViewProgressViewPaned:(PLVLWBaseSkinView *)skinView scrubTime:(NSTimeInterval)scrubTime;

/// 刷新按钮点击
- (void)plvLWBaseSkinViewRefreshButtonClicked:(PLVLWBaseSkinView *)skinView;

/// 全屏打开按钮点击
- (void)plvLWBaseSkinViewFullScreenOpenButtonClicked:(PLVLWBaseSkinView *)skinView;

/// 全屏关闭按钮点击
- (void)plvLWBaseSkinViewFullScreenCloseButtonClicked:(PLVLWBaseSkinView *)skinView;

/// 弹幕按钮点击
- (void)plvLWBaseSkinViewDanmuButtonClicked:(PLVLWBaseSkinView *)skinView wannaShowDanmu:(BOOL)wannaShowDanmu;

/// 询问是否有其他视图处理此次触摸事件
/// 用于点击事件透传 优先响应下方视图
/// @param skinView 媒体播放器皮肤视图
/// @param point 此次触摸事件的 CGPoint (相对于皮肤视图skinView)
///
/// @return BOOL 是否有其他视图处理 (YES:有，则skinView不再处理此触摸事件 NO:没有，则由skinView处理此触摸事件)
- (BOOL)plvLWBaseSkinView:(PLVLWBaseSkinView *)skinView askHandlerForTouchPointOnSkinView:(CGPoint)point;

/// 皮肤视图显示状态改变
- (void)plvLWBaseSkinView:(PLVLWBaseSkinView *)skinView didChangedSkinShowStatus:(BOOL)skinShow;

/// 进度条拖拽结束
- (void)plvLWBaseSkinView:(PLVLWBaseSkinView *)skinView sliderDragEnd:(CGFloat)currentSliderProgress;

@optional
/// 点击 PPT 翻页操作
- (void)plvLWBaseSkinView:(PLVLWBaseSkinView *)skinView didChangePageWithType:(PLVChangePPTPageType)type;

@end

NS_ASSUME_NONNULL_END
