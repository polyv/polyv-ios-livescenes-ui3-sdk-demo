//
//  PLVLWMediaStageViewModel.h
//  PolyvLiveScenesDemo
//
//  Created by Codex on 2026/5/8.
//  Copyright © 2026 PLV. All rights reserved.
//

#import <UIKit/UIKit.h>

#import <PLVLiveScenesSDK/PLVLiveScenesSDK.h>

NS_ASSUME_NONNULL_BEGIN

@interface PLVLWRoomStageContext : NSObject

@property (nonatomic, assign) BOOL fullScreen;
@property (nonatomic, assign) BOOL isPad;
@property (nonatomic, assign) BOOL threeScreenMode;
@property (nonatomic, assign) BOOL inRTCRoom;
@property (nonatomic, assign) BOOL inLinkMic;
@property (nonatomic, assign) NSInteger rtcUserCount;
@property (nonatomic, assign) BOOL channelLiveOrPlayback;
@property (nonatomic, assign) CGFloat safeAreaRight;
@property (nonatomic, assign) BOOL iPhoneXSeries;
@property (nonatomic, assign) BOOL pptOnMain;
@property (nonatomic, strong, nullable) UIView *pptView;

@end

@interface PLVLWMediaStageGeometryDecision : NSObject

/// 连麦区域是否展示
@property (nonatomic, assign) BOOL showLinkMicAreaView;

/// 连麦区域竖屏高度（横屏时为 0）
@property (nonatomic, assign) CGFloat linkMicAreaHeight;

/// 连麦区域横屏宽度（竖屏时为 0）
@property (nonatomic, assign) CGFloat linkMicAreaWidth;

/// 横屏媒体区域右侧占位宽度
@property (nonatomic, assign) CGFloat mediaRightAreaWidth;

/// 当前状态下是否需要刷新连麦窗口
@property (nonatomic, assign) BOOL shouldReloadLinkMicWindows;

@end

@interface PLVLWMediaStageRoutingDecision : NSObject

/// floatView 是否需要展示
@property (nonatomic, assign) BOOL showFloatView;

/// 横屏多人连麦是否应隐藏 floatView
@property (nonatomic, assign) BOOL hideFloatViewInLandscape;

/// 连麦区域额外视图（例如三分屏下的 PPT）
@property (nonatomic, strong, nullable) UIView *extraExternalView;

@end

/// LiveWatch 媒体舞台业务状态计算。
/// @note 只负责三分屏、连麦、小窗之间的业务判断，不直接操作视图层级或播放器。
@interface PLVLWMediaStageViewModel : NSObject

/// 是否为三分屏场景
- (BOOL)isThreeScreenModeWithChannelType:(PLVChannelType)channelType;

/// PPT 是否位于播放器主画面
- (BOOL)pptOnMainSiteWithCurrentContentView:(UIView * _Nullable)currentContentView
                                    pptView:(UIView * _Nullable)pptView;

/// 连麦窗口区域是否需要展示
- (BOOL)shouldShowLinkMicAreaViewWithFullScreen:(BOOL)fullScreen
                              threeScreenMode:(BOOL)threeScreenMode
                                    inRTCRoom:(BOOL)inRTCRoom
                                 rtcUserCount:(NSInteger)rtcUserCount;

/// floatView 是否需要展示
- (BOOL)shouldShowFloatViewWithFullScreen:(BOOL)fullScreen
                          threeScreenMode:(BOOL)threeScreenMode
                                inRTCRoom:(BOOL)inRTCRoom
                                inLinkMic:(BOOL)inLinkMic
                             rtcUserCount:(NSInteger)rtcUserCount
                    channelLiveOrPlayback:(BOOL)channelLiveOrPlayback;

/// 横屏多人连麦时是否应由 windowView 承接副画面，避免 floatView 抢占
- (BOOL)shouldHideFloatViewInLandscapeWithFullScreen:(BOOL)fullScreen
                                     threeScreenMode:(BOOL)threeScreenMode
                                           inRTCRoom:(BOOL)inRTCRoom
                                        rtcUserCount:(NSInteger)rtcUserCount;

/// 连麦区域额外展示视图，三分屏连麦时 PPT 不在主屏才进入 windowView
- (UIView * _Nullable)extraExternalViewForThreeScreenMode:(BOOL)threeScreenMode
                                                inLinkMic:(BOOL)inLinkMic
                                                pptOnMain:(BOOL)pptOnMain
                                                  pptView:(UIView * _Nullable)pptView;

/// 三分屏未连麦时，floatView 应展示当前不在主屏的画面
- (UIView * _Nullable)floatContentViewForThreeScreenWithoutLinkMicWithPPTView:(UIView * _Nullable)pptView
                                                            playerDisplayView:(UIView * _Nullable)playerDisplayView
                                                              currentMainView:(UIView * _Nullable)currentMainView
                                                      viewFromWindowFirstCell:(UIView * _Nullable)viewFromWindowFirstCell;

/// 连麦后，本地用户固定在 floatView 时禁止主副屏交换
- (BOOL)shouldProtectLocalFloatExchangeWithInLinkMic:(BOOL)inLinkMic
                              currentFloatUserIsLocal:(BOOL)currentFloatUserIsLocal;

/// 统一计算连麦区域几何参数
- (PLVLWMediaStageGeometryDecision *)geometryDecisionWithContext:(PLVLWRoomStageContext *)context;

/// 统一计算画面路由策略
- (PLVLWMediaStageRoutingDecision *)routingDecisionWithContext:(PLVLWRoomStageContext *)context;

@end

NS_ASSUME_NONNULL_END
