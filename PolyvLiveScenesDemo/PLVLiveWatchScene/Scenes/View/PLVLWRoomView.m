//
//  PLVLWRoomView.m
//  PolyvLiveScenesDemo
//
//  Created by polyv on 2024/12/19.
//  Copyright © 2024 PLV. All rights reserved.
//

#import "PLVLWRoomView.h"
#import "PLVLivePictureInPictureRestoreManager.h"

#pragma mark -- UI
#import "PLVLWScrollView.h"
#import "PLVLWMediaStageView.h"
#import "PLVLWMediaStageViewModel.h"
#import "PLVLWHomeView.h"
#import "PLVLWMediaView.h"
#import "PLVLWMoreView.h"
#import "PLVLWLinkMicAreaView.h"
#import "PLVLWLinkMicBottomControlView.h"
#import "PLVLWMediaFloatView.h"
#import "PLVLWPlayerViewController.h"
#import "PLVLWDescTopView.h"
#import "PLVLWLinkMicWindowCellContentView.h"
#import "PLVLWLinkMicCanvasView.h"
#import "PLVLinkMicOnlineUser+LW.h"
#import "PLVLWUtils.h"
#import <PLVFoundationSDK/PLVFdUtil.h>

#pragma mark -- Module
#import "PLVRoomDataEngine.h"
#import "PLVLWChatroomViewModel.h"
#import "PLVLWMoreModel.h"
#import "PLVMultiLanguageManager.h"
#import "PLVRoomLoginClient.h"
#import "PLVLinkMicPresenter.h"
#import "PLVDocumentView.h"
#import "PLVRoomData.h"

#import <PLVLiveScenesSDK/PLVLiveScenesSDK.h>

static NSInteger const kPLVLWRoomView_TryPlayPPTViewMaxNum = 5;

static PLVLWLiveStatus PLVLWLiveStatusFromChannelLiveStreamState(PLVChannelLiveStreamState state) {
    if (state == PLVChannelLiveStreamState_Live) {
        return PLVLWLiveStatusLiving;
    }
    if (state == PLVChannelLiveStreamState_Stop) {
        return PLVLWLiveStatusStop;
    }
    return PLVLWLiveStatusEnd;
}

/// view hierarchy
///
/// @note 没有显示在视图层级中的视图，则可能是隐藏或不存在
///       布局依据 以本地layoutType 为依据
///
/// [竖屏半屏 / 竖屏全屏 / 横屏全屏]
/// (UIView) self
/// ├── (UIView) backgroundAlphaView         // 背景遮罩层，带有透明度
/// ├── (PLVLWMediaStageView) mediaStageView // 媒体舞台层，统一承载播放器、文档、连麦、小窗等画面
/// │   ├── (PLVLWMediaView) mediaView       // 播放器层，负责视频及弹幕展示
/// │   ├── (PLVDocumentView) pptView        // 三分屏文档画面，按业务状态动态进入舞台层或小窗
/// │   ├── (PLVLWLinkMicAreaView) linkMicAreaView // 连麦窗口层，承载 RTC 用户及 extraExternalView
/// ├── (PLVLWScrollView) scrollView         // 滑动视图，主要用于清屏功能
/// │   └── (PLVLWHomeView) homeView         // 主功能视图，承载主要交互内容
/// └── (PLVLWMoreView) moreView （仅在需要时显示） // 更多功能弹窗，仅在调用相关方法时添加到根视图
/// └── (PLVLWMediaFloatView) floatView      // 副屏小窗，挂在根视图最前层，避免被其它组件遮挡
///

@interface PLVLWRoomView ()<
UIScrollViewDelegate,
PLVLWMoreViewDelegate,
PLVLWHomeViewDelegate,
PLVRoomDataManagerProtocol,
PLVLWLinkMicAreaViewDelegate,
PLVLWLinkMicBottomControlViewDelegate,
PLVLWMediaFloatViewDelegate,
PLVDocumentViewDelegate,
PLVLWPlayerViewControllerProtocol
>

#pragma mark UI
@property (nonatomic, assign) PLVLWRoomViewShowMode showMode;

@property (nonatomic, strong) UIView *backgroundAlphaView;
/// 媒体舞台层，统一承载播放器、连麦窗口、小窗等画面类视图
@property (nonatomic, strong) PLVLWMediaStageView *mediaStageView;
/// 媒体舞台业务状态
@property (nonatomic, strong) PLVLWMediaStageViewModel *mediaStageViewModel;
/// 滑动组件， 用于清屏
@property (nonatomic, strong) PLVLWScrollView *scrollView;
/// 媒体层
@property (nonatomic, strong) PLVLWMediaView *mediaView;
/// 主页层
@property (nonatomic, strong) PLVLWHomeView *homeView;
/// 更多功能模块
@property (nonatomic, strong) PLVLWMoreView *moreView;
/// 连麦区域视图
@property (nonatomic, strong) PLVLWLinkMicAreaView *linkMicAreaView;
/// 底部连麦控制视图（已连麦时点击连麦按钮弹出）
@property (nonatomic, strong) PLVLWLinkMicBottomControlView *linkMicBottomControlView;
/// 连麦本地用户悬浮小窗视图
@property (nonatomic, strong) PLVLWMediaFloatView *floatView;

/// 根视图的VC  用于页面导航
@property (nonatomic, weak) UIViewController *liveRoomVC;

#pragma mark Module
@property (nonatomic, weak) PLVRoomDataManager *roomDataManager;
@property (nonatomic, weak) PLVLWChatroomViewModel *chatroomViewModel;

#pragma mark Data
@property (nonatomic, copy) NSString *channelId;
/// 当前清晰度文案（用于更多面板默认选中态）
@property (nonatomic, copy) NSString *currentCodeRate;

/// 当前竖屏下连麦区域的高度，用于 HomeView 与 Player 内部布局联动
@property (nonatomic, assign) CGFloat currentLinkMicAreaHeight;

/// 当前小窗展示的连麦用户（本地或远端），nil 表示当前小窗非连麦画面
@property (nonatomic, strong, nullable) PLVLinkMicOnlineUser *currentFloatLinkMicUser;

#pragma mark 三分屏 (channelType == PLVChannelTypePPT)
@property (nonatomic, strong) PLVDocumentView *pptView;
@property (nonatomic, assign) NSInteger tryPlayPPTViewNum;
@property (nonatomic, assign) BOOL playPPTViewDidSetup; // 回放时是否已调用过 playPPTView
@property (nonatomic, assign) BOOL playbackWatchLayoutApplied; // 回放时是否已按 watchLayout 做过一次主/副交换

/// 是否已在「本次连麦会话」内执行过「首次进入连麦且 2 画面时强制本地上 floatView」；断开连麦时重置，保证下次进入连麦仍视为首次
@property (nonatomic, assign) BOOL didApplyFirstTimeLocalOnFloatForLinkMic;

@property (nonatomic, assign) BOOL pendingExitAfterPipStart;
/// 退出直播间时开启小窗，关闭小窗后再执行直播间资源清理
@property (nonatomic, assign) BOOL logoutWhenStopPictureInPicture;
@property (nonatomic, assign) BOOL liveRoomResourcesCleaned;
@property (nonatomic, copy) void(^needExitViewController)(void);
@end



@implementation PLVLWRoomView

#pragma mark Life Cycle

- (void)dealloc{
    [[NSNotificationCenter defaultCenter] removeObserver:self];
    [self exitClean];
}

- (instancetype)initWithChannelId:(NSString *)channelId
                         liveRoom:(nonnull UIViewController *)liveRoomVC
                         showMode:(PLVLWRoomViewShowMode)showMode{
    if (self = [super init]){
        self.channelId = channelId;
        self.liveRoomVC = liveRoomVC;
        self.showMode = showMode;

        [self setupModule];
        [self setupUI];
    }

    return self;
}

- (void)layoutSubviews{
    [super layoutSubviews];

    [self updateUI];
}

#pragma mark setup
- (void)setupModule{
    self.roomDataManager = [[PLVRoomDataEngine shareInstance] roomManagerWithChannelId:self.channelId];
    [self.roomDataManager addDelegate:self delegateQueue:dispatch_get_main_queue()];
    [self.roomDataManager.roomData requestChannelFunctionSwitch];

    // 三分屏频道需要尽早创建 pptView，使其尽快注册 Socket 并接收 LOGIN/onSlice* 等事件。
    if (self.roomDataManager.roomData.channelType == PLVChannelTypePPT) {
        (void)self.pptView;
    }
}

- (void)setupUI{
    self.backgroundColor = PLV_UIColorFromRGB(@"#3F76FC");

    [self addSubview:self.backgroundAlphaView];
    // 媒体舞台层
    [self addSubview:self.mediaStageView];
    [self.mediaStageView installInitialSubviews];

    // 滚动视图，主要应用于清屏
    [self addSubview:self.scrollView];

    // 主功能视图
    [self.scrollView addSubview:self.homeView];
    self.scrollView.playerDisplayView = self.mediaView.player.displayView;
    [self updateScrollViewOverlayPassthroughViews];
}

- (void)updateUI{
    PLVLWRoomStageContext *context = [self buildStageContext];
    self.backgroundAlphaView.frame = self.bounds;
    self.mediaStageView.frame = self.bounds;

    // 横屏→竖屏时，在清空 extraExternalView 前需将 windowView 第一个 cell 的内容交给 floatView
    UIView *viewFromWindowFirstCell = nil;
    if (!context.fullScreen) {
        viewFromWindowFirstCell = [self.mediaStageView takeLinkMicExtraExternalView];
    }

    PLVLWMediaStageGeometryDecision *geometryDecision = [self.mediaStageViewModel geometryDecisionWithContext:context];
    [self applyLinkMicAreaGeometryDecision:geometryDecision context:context];

    // 记录当前竖屏下的连麦区域高度，供 HomeView 和 Player 使用
    CGFloat oldLinkMicAreaHeight = self.currentLinkMicAreaHeight;
    self.currentLinkMicAreaHeight = context.fullScreen ? 0 : geometryDecision.linkMicAreaHeight;

    // 将连麦高度同步给播放器，用于内部 PLVLWPlayerBackgroundView 下移
    self.mediaView.player.linkMicAreaHeight = self.currentLinkMicAreaHeight;
    self.mediaView.player.inLinkMic = context.inLinkMic;

    // 如果连麦高度发生变化，触发 HomeView 重新布局
    if (oldLinkMicAreaHeight != self.currentLinkMicAreaHeight && !context.fullScreen) {
        [self.homeView setNeedsLayout];
        [self.homeView layoutIfNeeded];
    }

    if (context.fullScreen) {
        self.mediaView.frame = CGRectMake(0, 0, CGRectGetWidth(self.bounds) - geometryDecision.mediaRightAreaWidth, CGRectGetHeight(self.bounds));
    } else {
        self.mediaView.frame = self.bounds;
    }

    self.scrollView.frame = self.bounds;

    if (context.fullScreen){
        // 横屏全屏
        self.scrollView.scrollEnabled = NO;
    } else{
        if (self.showMode == PLVLWRoomViewShowModePortrait){
            // 竖屏模版 需要清屏
            self.scrollView.contentSize = CGSizeMake(self.bounds.size.width *2 , self.bounds.size.height);
            self.scrollView.scrollEnabled = YES;
        } else{
            // 横屏模版
            self.scrollView.contentSize = CGSizeMake(self.bounds.size.width, self.bounds.size.height);
            self.scrollView.scrollEnabled = NO;
        }
    }

    self.homeView.frame = self.scrollView.bounds;

    self.linkMicAreaView.hidden = !geometryDecision.showLinkMicAreaView;

    // 确保连麦区域始终悬浮在媒体舞台其它视图之上
    [self.mediaStageView bringSubviewToFront:self.linkMicAreaView];

    // 小窗 floatView：
    //  - 三分屏无连麦：只要在“直播/回放”中，横竖屏都需要小窗展示 PPT（主屏 + floatView）
    //  - 已连麦：直播/回放中才展示；当总画面数 <=2 时，横竖屏都使用主屏 + floatView；当总画面数 >2 时，仅竖屏保留小窗，横屏由主屏 + windowView 承接
    //  - 纯视频：逻辑类似，但不包含 PPT 这一条画面
    PLVLWMediaStageRoutingDecision *routingDecision = [self.mediaStageViewModel routingDecisionWithContext:context];
    if (routingDecision.showFloatView) {
        (void)self.floatView;
    }
    if (self.mediaStageView.floatViewCreated) {
        if (!routingDecision.showFloatView) {
            [self.mediaStageView setFloatViewVisible:NO animated:NO];
        } else if (routingDecision.hideFloatViewInLandscape) {
            [self.mediaStageView setFloatViewVisible:NO animated:NO];
        } else {
            if (context.threeScreenMode && !context.inLinkMic) {
                // 三分屏无连麦：小窗展示「当前不在主屏」的那一路，避免交换后横竖屏时把主屏上的 PPT 挪到小窗导致主屏黑屏
                (void)self.pptView;
                UIView *onMain = [self.mediaStageView currentMainContentView];
                UIView *contentForFloat = [self.mediaStageViewModel floatContentViewForThreeScreenWithoutLinkMicWithPPTView:self.pptView
                                                                                                          playerDisplayView:[self.mediaStageView playerDisplayView]
                                                                                                            currentMainView:onMain
                                                                                                    viewFromWindowFirstCell:viewFromWindowFirstCell];
                if ([self.mediaStageView isPPTView:contentForFloat]) {
                    [self.mediaStageView setPPTUserInteractionEnabled:NO];
                }
                [self.mediaStageView displayContentViewOnFloat:contentForFloat];
                self.currentFloatLinkMicUser = nil;
                [self configFloatViewWithLinkMicUser:nil];
                // 回放时按 watchLayout 决定默认谁在主屏
                if (self.roomData.videoType == PLVChannelVideoType_Playback && !self.playbackWatchLayoutApplied &&
                    self.roomData.menuInfo.watchThemeModel) {
                    NSString *pptWatchLayout = PLV_SafeStringForDictKey(self.roomData.menuInfo.watchThemeModel, @"watchLayout");
                    if ([PLVFdUtil checkStringUseable:pptWatchLayout] && ![pptWatchLayout isEqualToString:@"followTeacher"] && [pptWatchLayout isEqualToString:@"ppt"]) {
                        if (!self.pptOnMainSite) {
                            [self.floatView triggerViewExchangeEvent];
                        }
                    }
                    self.playbackWatchLayoutApplied = YES;
                }
            } else {
                if ([self displayLocalLinkMicUserOnFloatIfNeeded]) {
                    // 三分屏连麦后 floatView 只承载本地嘉宾画面，不接收 windowView/PPT 交接内容。
                } else
                // 竖屏连麦：若横→竖刚交回 windowView 第一格内容，优先展示该内容，否则再按 PPT/第一路用户设置小窗
                if (viewFromWindowFirstCell) {
                    [self.mediaStageView displayContentViewOnFloat:viewFromWindowFirstCell];
                    if ([self.mediaStageView isPPTView:viewFromWindowFirstCell]) {
                        [self.mediaStageView setPPTUserInteractionEnabled:NO];
                        self.currentFloatLinkMicUser = nil;
                        [self configFloatViewWithLinkMicUser:nil];
                    } else {
                        PLVLinkMicOnlineUser *userForCanvas = [self linkMicUserForCanvasView:viewFromWindowFirstCell];
                        self.currentFloatLinkMicUser = userForCanvas;
                        [self configFloatViewWithLinkMicUser:userForCanvas];
                    }
                } else {
                    [self trySetupFloatViewWithLinkMicAreaView:self.linkMicAreaView];
                }
            }
            [self installFloatViewOnRootFrontIfNeeded];
            [self updateScrollViewOverlayPassthroughViews];
            self.floatView.draggableBounds = self.bounds;
            CGFloat side = 100.0;
            if (CGRectIsEmpty(self.floatView.frame)) {
                CGFloat originX = CGRectGetWidth(self.bounds) - side - 16.0;
                CGFloat bottomSafe = P_SafeAreaBottomEdgeInsets();
                CGFloat bottomToolApproxHeight = 60.0;
                CGFloat originY = CGRectGetHeight(self.bounds) - bottomSafe - bottomToolApproxHeight - side - 16.0;
                if (originY < 16.0) { originY = 16.0; }
                self.floatView.frame = CGRectMake(originX, originY, side, side);
            } else {
                CGRect frame = self.floatView.frame;
                if (frame.size.width != side || frame.size.height != side) {
                    frame.size.width = frame.size.height = side;
                    frame.origin.x += (CGRectGetWidth(self.floatView.frame) - side) / 2.0;
                    frame.origin.y += (CGRectGetHeight(self.floatView.frame) - side) / 2.0;
                    self.floatView.frame = frame;
                }
                // 横竖屏或容器尺寸变化时，将小窗约束在可见范围内，避免拖拽后旋转导致移出画面（借鉴 LC 的 layout 重置思路，LW 用约束保留用户拖拽）
                [self.floatView constrainFrameToDraggableBounds];
            }
            [self.mediaStageView setFloatViewVisible:YES animated:NO];
        }
    }

    // 横竖屏切换与首次布局时，都按播放器真实状态刷新皮肤按钮
    [self.homeView updatePlayerPlayingState:self.mediaView.player.playing];
    [self syncDocumentToolViewMainStatus];
    [self updateScrollViewSkipSkinRectIfNeeded];
}

- (PLVLWRoomStageContext *)buildStageContext {
    PLVLWRoomStageContext *context = [[PLVLWRoomStageContext alloc] init];
    context.fullScreen = [UIScreen mainScreen].bounds.size.width > [UIScreen mainScreen].bounds.size.height;
    context.isPad = ([[UIDevice currentDevice] userInterfaceIdiom] == UIUserInterfaceIdiomPad);
    context.threeScreenMode = self.isThreeScreenMode;
    context.inRTCRoom = self.linkMicAreaView.inRTCRoom;
    context.inLinkMic = self.linkMicAreaView.inLinkMic;
    context.rtcUserCount = self.linkMicAreaView.currentRTCRoomUserCount;
    context.channelLiveOrPlayback = [self channelLiveOrPlayback];
    if (@available(iOS 11.0, *)) {
        context.safeAreaRight = self.safeAreaInsets.right;
    } else {
        context.safeAreaRight = 0;
    }
    context.iPhoneXSeries = [PLVFdUtil isiPhoneXSeries];
    context.pptOnMain = self.pptOnMainSite;
    context.pptView = self.pptView;
    return context;
}

- (BOOL)channelLiveOrPlayback {
    return self.roomData.videoType == PLVChannelVideoType_Playback || self.mediaView.player.channelInLive;
}

- (void)applyLinkMicAreaGeometryDecision:(PLVLWMediaStageGeometryDecision *)decision
                                 context:(PLVLWRoomStageContext *)context {
    if (decision.showLinkMicAreaView) {
        if (context.fullScreen) {
            self.linkMicAreaView.frame = CGRectMake(CGRectGetWidth(self.bounds) - decision.linkMicAreaWidth,
                                                    0,
                                                    decision.linkMicAreaWidth,
                                                    CGRectGetHeight(self.bounds));
            if (context.isPad) {
                [self.linkMicAreaView setNeedsLayout];
                [self.linkMicAreaView layoutIfNeeded];
            }
        } else {
            CGFloat baseOriginY = P_SafeAreaTopEdgeInsets() + 44 + 20 + 11;
            self.linkMicAreaView.frame = CGRectMake(0, baseOriginY, CGRectGetWidth(self.bounds), decision.linkMicAreaHeight);
        }
        [self syncLinkMicExtraExternalView];
    } else {
        self.linkMicAreaView.frame = CGRectZero;
        [self.mediaStageView applyLinkMicExtraExternalView:nil];
    }

    if (decision.shouldReloadLinkMicWindows) {
        [self.linkMicAreaView reloadLinkMicWindows];
    }
}

#pragma mark - Private (Media Stage)

- (void)updateScrollViewOverlayPassthroughViews {
    NSMutableArray<UIView *> *overlayViews = [NSMutableArray array];
    UIView *playerTipBannerView = self.mediaView.player.playerTipBannerView;
    if (playerTipBannerView) {
        [overlayViews addObject:playerTipBannerView];
    }
    if (self.mediaStageView.linkMicAreaViewCreated) {
        [overlayViews addObject:self.linkMicAreaView];
    }
    self.scrollView.overlayPassthroughViews = overlayViews.copy;
}

- (void)installFloatViewOnRootFrontIfNeeded {
    if (!self.mediaStageView.floatViewCreated) {
        return;
    }
    if (self.floatView.superview != self) {
        [self.floatView removeFromSuperview];
        [self addSubview:self.floatView];
    }
    [self bringSubviewToFront:self.floatView];
}

#pragma mark getter

- (UIView *)backgroundAlphaView{
    if (!_backgroundAlphaView){
        _backgroundAlphaView = [[UIView alloc] init];
        _backgroundAlphaView.backgroundColor = PLV_UIColorFromRGB(@"#000000");
        _backgroundAlphaView.alpha = 0.7;
    }
    return _backgroundAlphaView;
}

- (PLVLWMediaStageView *)mediaStageView {
    if (!_mediaStageView) {
        _mediaStageView = [[PLVLWMediaStageView alloc] initWithRoomData:self.roomDataManager.roomData
                                                           chatViewModel:self.chatroomViewModel
                                                              isPortrait:[self isPortrait]];
        __weak typeof(self) weakSelf = self;
        _mediaStageView.updateSkinRect = ^(CGRect rect) {
            [weakSelf updateScrollViewSkipSkinRectIfNeeded];
        };
        _mediaStageView.updateDisplayContentRect = ^(CGRect rect) {
            [weakSelf.homeView updateDisplayContentRect:rect];
        };
        _mediaStageView.videoSizeChanged = ^(CGSize videoSize) {
            [weakSelf.homeView updateVideoSize:videoSize];
        };
        _mediaStageView.pptViewDidRequestPlaybackStart = ^{
            [weakSelf playPPTView];
        };
        [_mediaStageView setupWithPlayerDelegate:(id<PLVLWPlayerViewControllerProtocol>)self
                         linkMicAreaViewDelegate:self
                               floatViewDelegate:self
                            documentViewDelegate:self];
        BOOL can = self.roomDataManager.roomData.canAutoStartPictureInPicture;
        _mediaStageView.mediaView.player.updateCanAutoStartPictureInPicture = can;
        [PLVLivePictureInPictureManager sharedInstance].canAutoStartPictureInPicture = can;
    }
    return _mediaStageView;
}

- (PLVLWMediaStageViewModel *)mediaStageViewModel {
    if (!_mediaStageViewModel) {
        _mediaStageViewModel = [[PLVLWMediaStageViewModel alloc] init];
    }
    return _mediaStageViewModel;
}

- (PLVLWScrollView *)scrollView{
    if (!_scrollView){
        _scrollView = [[PLVLWScrollView alloc] init];
        _scrollView.backgroundColor = [UIColor clearColor];
        _scrollView.pagingEnabled = YES;
        _scrollView.delegate = self;
    }
    return _scrollView;
}

- (PLVLWHomeView *)homeView{
    if (!_homeView){
        _homeView = [[PLVLWHomeView alloc] initWithLiveRoom:self.liveRoomVC
                                            roomDataManager:self.roomDataManager
                                            chatRoomManager:self.chatroomViewModel
                                           isPortraitMode:[self isPortrait]];
        _homeView.delegate = self;
    }
    return _homeView;
}

- (PLVLWMediaView *)mediaView{
    return self.mediaStageView.mediaView;
}

- (PLVLWChatroomViewModel *)chatroomViewModel{
    if (!_chatroomViewModel){
        _chatroomViewModel = [PLVLWChatroomViewModel sharedViewModel];
    }
    return _chatroomViewModel;
}

- (BOOL)isPortrait{
    if (self.showMode == PLVLWRoomViewShowModePortrait){
        return YES;
    }

    return NO;
}

- (PLVLWMoreView *)moreView {
    if (!_moreView) {
        _moreView = [[PLVLWMoreView alloc] init];
        _moreView.delegate = self;
    }
    return _moreView;
}

- (PLVLWLinkMicAreaView *)linkMicAreaView {
    return self.mediaStageView.linkMicAreaView;
}

- (PLVRoomData *)roomData {
    return self.roomDataManager.roomData;
}

- (BOOL)isThreeScreenMode {
    return [self.mediaStageViewModel isThreeScreenModeWithChannelType:self.roomData.channelType];
}

- (BOOL)pptOnMainSite {
    UIView *current = [self.mediaStageView currentMainContentView];
    return [self.mediaStageViewModel pptOnMainSiteWithCurrentContentView:current pptView:self.pptView];
}

- (void)syncDocumentToolViewMainStatus {
    [self.homeView setupMainSpeakerPPTOnMain:self.pptOnMainSite];
}

- (PLVDocumentView *)pptView {
    return self.mediaStageView.pptView;
}

- (void)playPPTView {
    if (self.roomData.channelType == PLVChannelTypeAlone || !self.mediaStageView.pptViewCreated) {
        return;
    }
    NSString *channelId = self.roomData.channelId;
    NSString *videoId = self.mediaView.player.videoId;
    NSString *fileId = self.mediaView.player.fileId;
    if ([PLVFdUtil checkStringUseable:channelId] &&
        ([PLVFdUtil checkStringUseable:videoId] || [PLVFdUtil checkStringUseable:fileId])) {
        PLVPlaybackVideoInfoModel *videoInfo = self.roomData.playbackVideoInfo;
        if ([videoInfo isKindOfClass:[PLVPlaybackLocalVideoInfoModel class]] && self.roomData.noNetWorkOfflineIntroductionEnabled) {
            PLVPlaybackLocalVideoInfoModel *localPlaybackVideoInfo = (PLVPlaybackLocalVideoInfoModel *)videoInfo;
            NSString *localHtmlPath = localPlaybackVideoInfo.localHtmlPath;
            NSString *accessPath = localPlaybackVideoInfo.fileIdPath;
            [self.pptView loadRequestWithLocalHtml:localHtmlPath allowingReadAccessToURL:accessPath];
            [self.pptView pptSetOfflinePath:localPlaybackVideoInfo.pptPath];
            if ([localPlaybackVideoInfo.listType isEqualToString:@"record"]) {
                if ([PLVFdUtil checkStringUseable:fileId] && [localPlaybackVideoInfo.fileId isEqualToString:fileId]) {
                    [self.pptView pptLocalStartWithVideoId:localPlaybackVideoInfo.fileId vid:localPlaybackVideoInfo.fileId];
                    return;
                }
            } else {
                NSString *vid = self.roomData.vid;
                if ([PLVFdUtil checkStringUseable:vid] && [localPlaybackVideoInfo.vid isEqualToString:vid]) {
                    [self.pptView pptLocalStartWithVideoId:localPlaybackVideoInfo.videoId vid:localPlaybackVideoInfo.videoPoolId];
                    return;
                }
            }
        }
        if (self.roomData.recordEnable || self.roomData.menuInfo.materialLibraryEnabled) {
            [self.pptView pptStartWithFileId:fileId channelId:channelId];
        } else {
            [self.pptView pptStartWithVideoId:videoId channelId:channelId];
        }
        self.playPPTViewDidSetup = YES;
    } else {
        if (self.tryPlayPPTViewNum < kPLVLWRoomView_TryPlayPPTViewMaxNum) {
            __weak typeof(self) weakSelf = self;
            CGFloat afterTime = (self.tryPlayPPTViewNum * 2 + 1) * 0.5;
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)((afterTime * NSEC_PER_SEC))), dispatch_get_main_queue(), ^{
                weakSelf.tryPlayPPTViewNum += 1;
                [weakSelf playPPTView];
            });
        } else {
            [PLVLWUtils showHUDWithTitle:PLVLocalizedString(@"加载PPT出错，请重新登录") detail:@"" view:[PLVFdUtil getCurrentViewController].view];
        }
    }
}

- (PLVLWMoreModel *)createMoreModel{
    PLVLWMoreModel *model = [[PLVLWMoreModel alloc] init];

    model.routesCount = self.mediaView.player.routesCount;
    model.codeRatesOptions = self.mediaView.player.codeRateItems;
    NSString *selectedCodeRate = self.currentCodeRate;
    if (![PLVFdUtil checkStringUseable:selectedCodeRate] &&
        model.codeRatesOptions.count > 0) {
        selectedCodeRate = model.codeRatesOptions.firstObject;
    }
    model.selectedCodeRate = selectedCodeRate;
    model.isLive = self.mediaView.player.channelInLive;
    model.isPlayback = (self.roomData.videoType == PLVChannelVideoType_Playback);
    model.advertPlaying = self.mediaView.player.advertPlaying;
    model.onlyTeacher = self.chatroomViewModel.onlyTeacher;

    return model;
}

- (PLVLinkMicOnlineUser *)localLinkMicUser {
    PLVLinkMicPresenter *presenter = self.linkMicAreaView.presenter;
    if (![presenter isKindOfClass:[PLVLinkMicPresenter class]] ||
        ![presenter.onlineUserArray isKindOfClass:NSArray.class]) {
        return nil;
    }
    for (PLVLinkMicOnlineUser *user in presenter.onlineUserArray) {
        if (user.localUser) {
            return user;
        }
    }
    return nil;
}

- (UIView *)canvasViewForLinkMicUser:(PLVLinkMicOnlineUser *)user {
    if (!user || !user.rtcView) {
        return nil;
    }
    if (!user.canvasView) {
        PLVLWLinkMicCanvasView *canvasView = [[PLVLWLinkMicCanvasView alloc] initWithRoomData:self.roomDataManager.roomData];
        [canvasView addRTCView:user.rtcView];
        user.canvasView = canvasView;
    }
    return user.canvasView;
}

- (BOOL)displayLocalLinkMicUserOnFloatIfNeeded {
    if (!self.isThreeScreenMode || !self.linkMicAreaView.inLinkMic) {
        return NO;
    }
    PLVLinkMicOnlineUser *localUser = [self localLinkMicUser];
    UIView *localCanvasView = [self canvasViewForLinkMicUser:localUser];
    if (!localCanvasView) {
        return NO;
    }
    [self.mediaStageView displayContentViewOnFloat:localCanvasView];
    [self configFloatViewWithLinkMicUser:localUser];
    [self.mediaStageView setFloatViewVisible:YES animated:NO];
    self.currentFloatLinkMicUser = localUser;
    return YES;
}

- (void)syncLinkMicExtraExternalView {
    PLVLWRoomStageContext *context = [self buildStageContext];
    PLVLWMediaStageRoutingDecision *decision = [self.mediaStageViewModel routingDecisionWithContext:context];
    [self.mediaStageView applyLinkMicExtraExternalView:decision.extraExternalView];
}

- (PLVLinkMicOnlineUser *)linkMicUserForCanvasView:(UIView *)canvasView {
    if (!canvasView) {
        return nil;
    }
    PLVLinkMicPresenter *presenter = self.linkMicAreaView.presenter;
    if (![presenter isKindOfClass:[PLVLinkMicPresenter class]] ||
        ![presenter.onlineUserArray isKindOfClass:NSArray.class]) {
        return nil;
    }
    for (PLVLinkMicOnlineUser *user in presenter.onlineUserArray) {
        if (user.canvasView == canvasView) {
            return user;
        }
    }
    return nil;
}

- (UIView *)exchangeMainContentView:(UIView *)targetMainView
               reloadLinkMicWindows:(BOOL)reloadLinkMicWindows {
    UIView *contentOnMain = [self.mediaStageView currentMainContentView];
    if (!targetMainView) {
        [self applyPostMainContentExchangeWithReloadLinkMicWindows:reloadLinkMicWindows];
        return nil;
    }
    if (contentOnMain == targetMainView) {
        [self applyPostMainContentExchangeWithReloadLinkMicWindows:reloadLinkMicWindows];
        return nil;
    }

    [self.mediaStageView displayContentViewOnMain:targetMainView];
    if ([self.mediaStageView isPPTView:targetMainView]) {
        [self.mediaStageView setPPTUserInteractionEnabled:YES];
    }
    if ([self.mediaStageView isPPTView:contentOnMain]) {
        [self.mediaStageView setPPTUserInteractionEnabled:NO];
    }
    [self applyPostMainContentExchangeWithReloadLinkMicWindows:reloadLinkMicWindows];
    return contentOnMain;
}

- (void)applyPostMainContentExchangeWithReloadLinkMicWindows:(BOOL)reloadLinkMicWindows {
    [self syncLinkMicExtraExternalView];
    [self syncDocumentToolViewMainStatus];
    if (reloadLinkMicWindows) {
        [self.linkMicAreaView reloadLinkMicWindows];
    }
}

- (void)requestRoomLayoutRefresh {
    [self setNeedsLayout];
    [self layoutIfNeeded];
}

#pragma mark - Private

- (void)showMoreView {
    [self addSubview:self.moreView];
    self.moreView.frame = self.bounds;
    self.moreView.moreModel = [self createMoreModel];
    [self installFloatViewOnRootFrontIfNeeded];
    [self.moreView show];
}

- (void)showMoreQualityView{
    [self addSubview:self.moreView];
    self.moreView.frame = self.bounds;
    self.moreView.moreModel = [self createMoreModel];
    [self installFloatViewOnRootFrontIfNeeded];
    [self.moreView showQualityView];
}

- (void)showMoreLineView{
    [self addSubview:self.moreView];
    self.moreView.frame = self.bounds;
    self.moreView.moreModel = [self createMoreModel];
    [self installFloatViewOnRootFrontIfNeeded];
    [self.moreView showLineView];
}

- (void)showPlayRateView{
    // 直播场景不支持倍速调整
    if (self.roomData.videoType == PLVChannelVideoType_Live) {
        return;
    }
    [self addSubview:self.moreView];
    self.moreView.frame = self.bounds;
    self.moreView.moreModel = [self createMoreModel];
    [self installFloatViewOnRootFrontIfNeeded];
    [self.moreView showPlayRateView];
}

#pragma mark -- [Delegate]
- (void)scrollViewDidScroll:(UIScrollView *)scrollView{

    if (self.scrollView.contentOffset.x == 0) {
        [self.homeView resetskinContainerView];

    } else if (self.scrollView.contentOffset.x == self.scrollView.bounds.size.width) {

        // 清屏后需要保留播放器皮肤
        [self.homeView.skinContainer removeFromSuperview];
        [self.scrollView addSubview:self.homeView.skinContainer];

        CGRect skinContainerFrame = self.homeView.skinContainer.frame;
        skinContainerFrame.origin.x = scrollView.contentOffset.x;
        self.homeView.skinContainer.frame = skinContainerFrame;
    }
}

#pragma mark - PLVLWHomeViewDelegate

- (void)plvLWHomeView_openMore:(PLVLWHomeView *)homeView {
    [self showMoreView];
}

- (void)plvLWHomeView_openPlayRate:(PLVLWHomeView *)homeView {
    [self showPlayRateView];
}

- (void)plvLWHomeView_openQuality:(PLVLWHomeView *)homeView qualityTitle:(NSString *)qualityTitle {
    NSArray<NSString *> *codeRateItems = self.mediaView.player.codeRateItems;
    if ([PLVFdUtil checkStringUseable:qualityTitle] && [codeRateItems containsObject:qualityTitle]) {
        self.currentCodeRate = qualityTitle;
    } else if (![PLVFdUtil checkStringUseable:self.currentCodeRate] && codeRateItems.count > 0) {
        self.currentCodeRate = codeRateItems.firstObject;
    }
    [self showMoreQualityView];
}

- (void)plvLWHomeView:(PLVLWHomeView *)homeView playButtonClicked:(BOOL)isPlaying {
    if (self.mediaView && self.mediaView.player) {
        if (isPlaying) {
            [self.mediaView.player play];
        } else {
            [self.mediaView.player pause];
        }
    }
}

- (NSTimeInterval)plvLWHomeView_getPlayerCurrentTime:(PLVLWHomeView *)homeView {
    return self.mediaView.player.currentPlaybackTime;
}

- (void)plvLWHomeView:(PLVLWHomeView *)homeView seekToTime:(NSTimeInterval)time {
    [self.mediaView.player seek:time];
    [self.homeView playbackTimeChanged];
}

- (void)plvLWHomeView:(PLVLWHomeView *)homeView switchVideoMode:(BOOL)isVideoMode {
    if (isVideoMode) {
        [self.mediaView.player switchAudioMode:NO];
    } else {
        [self.mediaView.player switchAudioMode:YES];
    }
}

- (void)plvLWHomeView:(PLVLWHomeView *)homeView switchDanmuStatus:(BOOL)showDanmu {
    // 调用媒体视图显示或隐藏弹幕
    [self.mediaView showDanmu:showDanmu];
}

- (void)plvLWHomeView:(PLVLWHomeView *)homeView receivePlaybackDanmu:(NSString *)content {
    [self.mediaView insertDanmu:content];
}

- (void)roomDataManager_didChannelInfoChanged:(PLVChannelInfoModel *)channelInfo {

    [self.homeView updateUserInfo];
}

- (void)roomDataManager_didVidChanged:(NSString *)vid{
    NSString *videoId = self.mediaView.player.videoId;
    NSString *channelId = self.roomDataManager.roomData.channelId;
    [self.mediaView changeVid:vid];
    PLVPlaybackVideoInfoModel *videoInfo = self.roomData.playbackVideoInfo;
    if ([videoInfo isKindOfClass:[PLVPlaybackLocalVideoInfoModel class]] && [PLVFdUtil checkStringUseable:vid] && [videoInfo.vid isEqualToString:vid] && self.roomData.noNetWorkOfflineIntroductionEnabled) {
        // 本地回放视频信息
        PLVPlaybackLocalVideoInfoModel *localPlaybackVideoInfo = (PLVPlaybackLocalVideoInfoModel *)videoInfo;
        NSString *localHtmlPath = localPlaybackVideoInfo.localHtmlPath;
        NSString *accessPath = localPlaybackVideoInfo.fileIdPath;
        [self.pptView loadRequestWithLocalHtml:localHtmlPath allowingReadAccessToURL:accessPath];
        [self.pptView pptSetOfflinePath:localPlaybackVideoInfo.pptPath];
        if ([localPlaybackVideoInfo.listType isEqualToString:@"record"]) {
            [self.pptView pptLocalStartWithVideoId:localPlaybackVideoInfo.fileId vid:localPlaybackVideoInfo.fileId];
        }else {
            [self.pptView pptLocalStartWithVideoId:localPlaybackVideoInfo.videoId vid:localPlaybackVideoInfo.videoPoolId];
        }
        return;
    }
    [self.pptView pptStartWithVideoId:videoId channelId:channelId];
}

- (void)plvLWHomeView:(PLVLWHomeView *)homeView refreshButtonClicked:(UIButton *)refreshButton {
    // 刷新按钮点击，调用播放器刷新方法
    if (self.mediaView && self.mediaView.player) {
        [self.mediaView.player reload];
    }
}

- (void)plvLWHomeView:(PLVLWHomeView *)homeView didChangePageWithType:(PLVChangePPTPageType)type {
    [self.pptView changePPTPageWithType:type];
}

/// HomeView 询问当前连麦区域高度，用于竖屏下皮肤视图与菜单区域整体下移、缩小
- (CGFloat)plvLWHomeView_getLinkMicAreaHeight:(PLVLWHomeView *)homeView {
    return self.currentLinkMicAreaHeight;
}

- (void)plvLWHomeView_didTapBulletin:(PLVLWHomeView *)homeView {
    if (self.roomData.videoType == PLVChannelVideoType_Playback) {
        return;
    }

    [self.homeView.popoverView.interactView openLastBulletin];
}

- (void)plvLWHomeView_willShowInteractView:(PLVLWHomeView *)homeView {
    if (self.moreView && !self.moreView.hidden) {
        self.moreView.hidden = YES;
    }
}

- (void)plvLWHomeView:(PLVLWHomeView *)homeView updateCanAutoStartPictureInPicture:(BOOL)canAutoStart {
    self.mediaView.player.updateCanAutoStartPictureInPicture = canAutoStart;
}

- (void)plvLWHomeView:(PLVLWHomeView *)homeView setPlayerMuted:(BOOL)muted {
    if (!self.mediaView.player) {
        return;
    }
    if (muted) {
        [self.mediaView.player mute];
    } else {
        [self.mediaView.player cancelMute];
    }
}

- (void)plvLWHomeViewStopPictureInPicture:(PLVLWHomeView *)homeView {
    if ([PLVLivePictureInPictureManager sharedInstance].pictureInPictureActive) {
        [self.mediaView.player stopPictureInPicture];
    }
}

#pragma mark - PLVLWMoreViewDelegate

- (void)moreViewDidTapOnlyTeacher:(PLVLWMoreView *)moreView didSelectItem:(PLVLWMoreMenuItem *)item {
    // 切换"只看讲师"模式
    BOOL newOnlyTeacherMode = item.selected;
    [self.chatroomViewModel changeOnlyTeacherMode:newOnlyTeacherMode];
}

- (void)moreViewDidTapBulletin:(PLVLWMoreView *)moreView {
    if (self.roomData.videoType == PLVChannelVideoType_Playback) {
        return;
    }

    [self.homeView.popoverView.interactView openLastBulletin];
}

- (void)moreViewDidTapShare:(PLVLWMoreView *)moreView {
}

- (void)moreViewDidTapWithdraw:(PLVLWMoreView *)moreView {
}

- (void)moreViewDidTapPIP:(PLVLWMoreView *)moreView {
    if (self.mediaView.player.advertPlaying) {
        [PLVLWUtils showHUDWithTitle:PLVLocalizedString(@"片头广告播放中，请稍后再试") detail:@"" view:self];
        return;
    }

    if ([PLVLivePictureInPictureManager sharedInstance].pictureInPictureActive) {
        [self.mediaView.player stopPictureInPicture];
    }else {
        PLVProgressHUD *hud = [PLVProgressHUD showHUDAddedTo:self animated:YES];
        [hud.label setText:PLVLocalizedString(@"正在开启小窗...")];
        [hud hideAnimated:YES afterDelay:3.0];
        [self plv_startPictureInPictureAndExitLiveRoom];
    }
}

- (void)moreViewDidTapPipSetting:(PLVLWMoreView *)moreView {
    [self.homeView openPipSetting];
}

- (void)moreViewDidTapPoints:(PLVLWMoreView *)moreView {
}

- (void)moreViewDidTapReport:(PLVLWMoreView *)moreView {
}

- (void)moreViewDidTapAudioPlay:(PLVLWMoreView *)moreView {
    // 显示音频模式UI
    [self.homeView.skinContainer showAudioModeUI];

    // 切换播放器到音频模式（会重新加载播放器）
    [self.mediaView.player switchAudioMode:YES];
}

- (void)moreView:(PLVLWMoreView *)moreView didSelectRate:(nonnull NSString *)rate index:(NSInteger)index {
    self.currentCodeRate = rate;
    [self.mediaView.player switchPlayCodeRate:rate showHud:NO];
    [self.homeView.skinContainer.landscapeSkinView updateQuality:rate];
}

- (void)moreView:(PLVLWMoreView *)moreView didSelectPlayRate:(NSString *)playRate {
    CGFloat speed = [playRate floatValue];
    speed = MIN(2.0, MAX(0.5, speed));
    [self.mediaView.player speedRate:speed];
    [self.homeView.skinContainer.landscapeSkinView updatePlayRate:speed];
}

- (void)moreView:(PLVLWMoreView *)moreView didSelectRoute:(nonnull NSString *)route index:(NSInteger)index {
    [self.mediaView.player switchPlayLine:index showHud:NO];
}

- (void)moreView:(PLVLWMoreView *)moreView didSelectLanguage:(NSString *)language {
}

#pragma mark - Private (floatView)

- (void)trySetupFloatViewWithLinkMicAreaView:(PLVLWLinkMicAreaView *)linkMicAreaView {
    PLVLWRoomStageContext *context = [self buildStageContext];
    PLVLinkMicPresenter *presenter = linkMicAreaView.presenter;
    if (!linkMicAreaView.inLinkMic || !presenter) {
        return;
    }
    if (context.threeScreenMode && !context.channelLiveOrPlayback) {
        return;
    }

    NSInteger rtcUserCount = linkMicAreaView.currentRTCRoomUserCount;
    context.inRTCRoom = linkMicAreaView.inRTCRoom;
    context.inLinkMic = linkMicAreaView.inLinkMic;
    context.rtcUserCount = rtcUserCount;
    context.pptOnMain = self.pptOnMainSite;
    context.pptView = self.pptView;
    PLVLWMediaStageRoutingDecision *routingDecision = [self.mediaStageViewModel routingDecisionWithContext:context];
    if (routingDecision.hideFloatViewInLandscape) {
        return;
    }

    PLVChannelLinkMicSceneType sceneType = presenter.linkMicSceneType;
    if (sceneType == PLVChannelLinkMicSceneType_PPT_PureRtc) {
        if ([self displayLocalLinkMicUserOnFloatIfNeeded]) {
            return;
        }
        (void)self.pptView;
        [self.mediaStageView setPPTUserInteractionEnabled:NO];
        [self.mediaStageView displayContentViewOnFloat:self.pptView];
        self.currentFloatLinkMicUser = nil;
        [self configFloatViewWithLinkMicUser:nil];
        return;
    }

    NSArray<PLVLinkMicOnlineUser *> *users = presenter.onlineUserArray;

    // 竖屏下，floatView 严格跟随 windowView 的“第一个候选用户”：
    // 1）Alone 场景跳过 dataArray[0]（主画面）；2）在剩余用户中将本地用户排在第一位
    PLVLinkMicOnlineUser *targetUser = nil;
    PLVLinkMicOnlineUser *localUser = nil;
    NSMutableArray<PLVLinkMicOnlineUser *> *remoteCandidates = [NSMutableArray array];
    for (NSInteger i = 0; i < users.count; i++) {
        PLVLinkMicOnlineUser *user = users[i];
        if (!user) { continue; }

        // Alone 场景下 dataArray[0] 作为主画面，不参与窗口 / 小窗候选
        if ((sceneType == PLVChannelLinkMicSceneType_Alone_PartRtc ||
             sceneType == PLVChannelLinkMicSceneType_Alone_PureRtc) &&
            i == 0) {
            continue;
        }

        if (user.localUser) {
            localUser = user;
        } else {
            [remoteCandidates addObject:user];
        }
    }

    // 纯视频「从直播→连麦」状态机：仅在首次进入连麦且 2 画面时强制本地上 floatView，之后不再干预
    BOOL isAlone = (sceneType == PLVChannelLinkMicSceneType_Alone_PartRtc || sceneType == PLVChannelLinkMicSceneType_Alone_PureRtc);
    if (isAlone && rtcUserCount == 2 && !self.didApplyFirstTimeLocalOnFloatForLinkMic && localUser != nil) {
        targetUser = localUser;
    } else if (localUser) {
        targetUser = localUser;
    } else if (remoteCandidates.count > 0) {
        targetUser = remoteCandidates.firstObject;
    }

    if (!targetUser || !targetUser.rtcView) {
        return;
    }

    // 若当前 floatView 已经绑定同一位用户且可见，则无需重复设置
    BOOL floatVisibleNow = (self.mediaStageView.floatViewCreated && !self.floatView.hidden && self.floatView.alpha > 0.0);
    if (floatVisibleNow && self.currentFloatLinkMicUser == targetUser) {
        return;
    }

    if (!targetUser.canvasView) {
        PLVLWLinkMicCanvasView *canvasView = [[PLVLWLinkMicCanvasView alloc] initWithRoomData:self.roomDataManager.roomData];
        [canvasView addRTCView:targetUser.rtcView];
        targetUser.canvasView = canvasView;
    }

    [self.mediaStageView displayContentViewOnFloat:targetUser.canvasView];
    [self configFloatViewWithLinkMicUser:targetUser];
    [self.mediaStageView setFloatViewVisible:YES animated:YES];
    self.currentFloatLinkMicUser = targetUser;
    if (isAlone && rtcUserCount == 2) {
        self.didApplyFirstTimeLocalOnFloatForLinkMic = YES;
    }
    // 首次绑定后需要触发布局以计算正确的初始 frame
    [self setNeedsLayout];
}

#pragma mark - PLVLWLinkMicAreaViewDelegate
- (void)plvLWLinkMicAreaView:(PLVLWLinkMicAreaView *)linkMicAreaView inRTCRoomChanged:(BOOL)inRTCRoom {
    if (inRTCRoom) {
        [self.mediaView.player mute];
    } else {
        [self.mediaView.player cancelMute];
        [self.mediaView.player reload];
        [self.mediaStageView restorePlayerDisplayViewOnMain];
        [self.linkMicAreaView restoreExternalView];
    }
    [self requestRoomLayoutRefresh];
}

- (BOOL)plvLWLinkMicAreaViewShouldShowFirstSiteOnMain:(PLVLWLinkMicAreaView *)linkMicAreaView {
    UIView *currentMain = [self.mediaStageView currentMainContentView];
    // 横竖屏切换时主屏应保持不变；PPT 已在主屏时不覆盖。
    if ([self.mediaStageView isPPTView:currentMain]) {
        return NO;  // 用户已将 PPT 切到主屏，保持
    }
    if ([currentMain isKindOfClass:[PLVLWLinkMicWindowCellContentView class]]) {
        PLVLWLinkMicWindowCellContentView *currentContentView = (PLVLWLinkMicWindowCellContentView *)currentMain;
        PLVLinkMicOnlineUser *mainUser = [linkMicAreaView currentMainUser];
        if ([PLVFdUtil checkStringUseable:mainUser.linkMicUserId] &&
            [currentContentView.linkMicUserId isEqualToString:mainUser.linkMicUserId]) {
            return NO;  // 主屏已是当前主讲，保持
        }
        return YES; // 主屏是远端嘉宾等非主讲画面，允许 reload 时把主讲恢复到主屏
    }
    return YES;  // 主屏为 displayView 等默认内容，可将第一画面上主屏
}

- (void)plvLWLinkMicAreaView:(PLVLWLinkMicAreaView *)linkMicAreaView showFirstSiteCanvasViewOnExternal:(UIView *)canvasView {
    [self exchangeMainContentView:canvasView reloadLinkMicWindows:NO];
}

- (UIView *)plvLWLinkMicAreaView:(PLVLWLinkMicAreaView *)linkMicAreaView wantExchangeWithExternalViewForCanvasView:(UIView *)canvasView {
    return [self exchangeMainContentView:canvasView reloadLinkMicWindows:NO];
}

#pragma mark - PLVLWMediaFloatViewDelegate

- (UIView *)plvLWMediaFloatView:(PLVLWMediaFloatView *)floatView
 wantExchangeWithExternalView:(UIView *)externalView {
    if ([self.mediaStageViewModel shouldProtectLocalFloatExchangeWithInLinkMic:self.linkMicAreaView.inLinkMic
                                                        currentFloatUserIsLocal:self.currentFloatLinkMicUser.localUser]) {
        return nil;
    }
    UIView *contentOnMain = [self exchangeMainContentView:externalView reloadLinkMicWindows:YES];
    UIView *newFloatContentView = contentOnMain ?: [self.mediaStageView currentMainContentView];
    PLVLinkMicOnlineUser *targetUser = [self linkMicUserForCanvasView:newFloatContentView];
    [self configFloatViewWithLinkMicUser:targetUser];
    return contentOnMain;
}

- (void)plvLWLinkMicAreaView:(PLVLWLinkMicAreaView *)linkMicAreaView rollbackExternalView:(UIView *)externalView {
    [self exchangeMainContentView:externalView reloadLinkMicWindows:NO];
}

- (void)plvLWLinkMicAreaView:(PLVLWLinkMicAreaView *)linkMicAreaView currentRTCRoomUserCountChanged:(NSInteger)currentRTCRoomUserCount {
    [self trySetupFloatViewWithLinkMicAreaView:linkMicAreaView];
    [self requestRoomLayoutRefresh];
}

- (void)plvLWLinkMicAreaView:(PLVLWLinkMicAreaView *)linkMicAreaView inLinkMicChanged:(BOOL)inLinkMic {
    [self updateBottomToolLinkMicStatus:linkMicAreaView.presenter.linkMicStatus];

    if (inLinkMic) {
        [self trySetupFloatViewWithLinkMicAreaView:linkMicAreaView];
    } else {
        // 断开连麦时重置「首次进入连麦 2 画面」标记，下次进入连麦仍按首次处理
        self.didApplyFirstTimeLocalOnFloatForLinkMic = NO;
        // 断开连麦：
        //  - 三分屏场景：若仍处于直播中或回放中，floatView 需要恢复为 PPT 小窗
        //  - 纯视频场景：保持旧逻辑，隐藏 floatView
        BOOL channelLiveOrPlayback = (self.roomData.videoType == PLVChannelVideoType_Playback) || self.mediaView.player.channelInLive;
        if (self.isThreeScreenMode && channelLiveOrPlayback) {
            (void)self.floatView;
            (void)self.pptView;
            // 若 PPT 当前在主屏，则先恢复主屏为播放器，再将 PPT 放回小窗（与 updateUI 无连麦三分屏逻辑一致）
            if ([self.mediaStageView isPPTView:[self.mediaStageView currentMainContentView]]) {
                [self.mediaStageView restorePlayerDisplayViewOnMain];
            }
            [self.mediaStageView setPPTUserInteractionEnabled:NO];
            [self.mediaStageView displayContentViewOnFloat:self.pptView];
            [self configFloatViewWithLinkMicUser:nil];
            [self.mediaStageView setFloatViewVisible:YES animated:YES];
        } else {
            if (self.mediaStageView.floatViewCreated) {
                [self.mediaStageView setFloatViewVisible:NO animated:YES];
            }
        }
    }
    [self requestRoomLayoutRefresh];
}

- (void)plvLWLinkMicAreaView:(PLVLWLinkMicAreaView *)linkMicAreaView currentLinkMicStatus:(PLVLinkMicStatus)currentLinkMicStatus {
    // 通知 chatroomView 更新连麦按钮状态
    [self updateBottomToolLinkMicStatus:currentLinkMicStatus];
}

- (void)updateBottomToolLinkMicStatus:(PLVLinkMicStatus)linkMicStatus {
    if (self.homeView && [self.homeView respondsToSelector:@selector(updateLinkMicButtonStatus:)]) {
        [self.homeView updateLinkMicButtonStatus:linkMicStatus];
    }
}

- (BOOL)plvLWLinkMicAreaViewGetChannelInLive:(PLVLWLinkMicAreaView *)linkMicAreaView {
    return self.mediaView.player.channelInLive && !self.mediaView.player.advertPlaying;
}

- (void)plvLWHomeView_requestJoinLinkMic:(PLVLWHomeView *)homeView {
    if (self.linkMicAreaView && self.linkMicAreaView.presenter) {
        [self.linkMicAreaView.presenter requestJoinLinkMic];
    }
}

- (void)plvLWHomeView_cancelRequestJoinLinkMic:(PLVLWHomeView *)homeView {
    if (self.linkMicAreaView && self.linkMicAreaView.presenter) {
        [self.linkMicAreaView.presenter cancelRequestJoinLinkMic];
    }
}

- (void)plvLWHomeView_requestShowLinkMicControlView:(PLVLWHomeView *)homeView {
    if (!self.linkMicAreaView || !self.linkMicAreaView.presenter || !self.linkMicAreaView.inLinkMic) {
        return;
    }
    PLVLinkMicPresenter *presenter = self.linkMicAreaView.presenter;
    PLVLWLinkMicBottomControlView *controlView = self.linkMicBottomControlView;
    controlView.delegate = self;
    [controlView updateStatus:PLVLWLinkMicBottomControlStatus_Joined];
    controlView.controlType = (presenter.linkMicMediaType == PLVChannelLinkMicMediaType_Audio) ? PLVLWLinkMicBottomControlType_Audio : PLVLWLinkMicBottomControlType_Video;
    BOOL cameraOpen = presenter.currentLocalLinkMicUser ? presenter.currentLocalLinkMicUser.currentCameraOpen : presenter.cameraDefaultOpen;
    BOOL micOpen = presenter.currentLocalLinkMicUser ? presenter.currentLocalLinkMicUser.currentMicOpen : presenter.micDefaultOpen;
    [controlView updateCameraButtonState:cameraOpen];
    [controlView updateMicButtonState:micOpen];
    [controlView updateSwitchCameraButtonState:presenter.cameraDefaultFront];
    UIWindow *window = [UIApplication sharedApplication].keyWindow;
    if (window) {
        [controlView showInView:window];
    } else {
        [controlView showInView:self];
    }
}

#pragma mark - PLVLWLinkMicBottomControlViewDelegate

- (void)bottomControlView:(PLVLWLinkMicBottomControlView *)controlView didTapOnOffWithStatus:(PLVLWLinkMicBottomControlStatus)status {
    if (status == PLVLWLinkMicBottomControlStatus_Joined && self.linkMicAreaView.presenter) {
        [self.linkMicAreaView.presenter leaveLinkMic];
    }
}

- (void)bottomControlView:(PLVLWLinkMicBottomControlView *)controlView didTapCameraOpen:(BOOL)wannaOpen completion:(void (^)(BOOL))completion {
    if (self.linkMicAreaView.presenter) {
        [self.linkMicAreaView.presenter cameraOpen:wannaOpen];
        if (completion) completion(YES);
    } else if (completion) {
        completion(NO);
    }
}

- (void)bottomControlView:(PLVLWLinkMicBottomControlView *)controlView didTapSwitchCamera:(BOOL)front {
    if (self.linkMicAreaView.presenter) {
        [self.linkMicAreaView.presenter cameraSwitch:front];
    }
}

- (void)bottomControlView:(PLVLWLinkMicBottomControlView *)controlView didTapMicOpen:(BOOL)open {
    if (self.linkMicAreaView.presenter) {
        [self.linkMicAreaView.presenter micOpen:open];
    }
}

#pragma mark - Getter

- (PLVLWLinkMicBottomControlView *)linkMicBottomControlView {
    if (!_linkMicBottomControlView) {
        _linkMicBottomControlView = [[PLVLWLinkMicBottomControlView alloc] init];
    }
    return _linkMicBottomControlView;
}

- (PLVLWMediaFloatView *)floatView {
    return self.mediaStageView.floatView;
}

#pragma mark - Public Methods

- (void)exitCurrentLiveRoom {
    if (self.roomDataManager.roomData.needStartPictureInPictureWhenExitLiveRoom &&
        self.mediaView.player.playing) {
        if ([PLVLivePictureInPictureManager sharedInstance].pictureInPictureActive) {
            self.logoutWhenStopPictureInPicture = YES;
            [self plv_closeLiveRoomControllerAnimated:YES];
        } else {
            [self plv_startPictureInPictureAndExitLiveRoom];
        }
    } else {
        [self exitClean];
        [self plv_closeLiveRoomControllerAnimated:YES];
    }
}

- (void)exitClean {
    [self.homeView exitClean];

    if ([PLVLivePictureInPictureManager sharedInstance].pictureInPictureActive) {
        self.logoutWhenStopPictureInPicture = YES;
        return;
    }

    [self plv_cleanLiveRoomResources];
}

- (void)plv_cleanLiveRoomResources {
    if (self.liveRoomResourcesCleaned) {
        return;
    }
    self.liveRoomResourcesCleaned = YES;

    // 退出时显式销毁 pptView，避免旧实例残留继续接收 socket 消息
    [self.mediaStageView destroyPPTView];
    if (self.linkMicAreaView) {
        [self.linkMicAreaView leaveLinkMicOnlyEmit];
    }

    if (self.mediaView && self.mediaView.player) {
        [self.mediaView.player cleanPlayer];
    }

    if (self.chatroomViewModel) {
        [self.chatroomViewModel clear];
    }

    [PLVRoomLoginClient logout];

    [[PLVSocketManager sharedManager] logout];

    if (self.roomDataManager) {
        [self.roomDataManager removeDelegate:self];
    }
}

- (void)plv_startPictureInPictureAndExitLiveRoom {
    [self.mediaView.player startPictureInPicture];
    __weak typeof(self) weakSelf = self;
    self.pendingExitAfterPipStart = YES;
    self.needExitViewController = ^{
        __strong typeof(weakSelf) strongSelf = weakSelf;
        if (!strongSelf) { return; }
        strongSelf.logoutWhenStopPictureInPicture = YES;
        [strongSelf plv_closeLiveRoomControllerAnimated:YES];
    };
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        __strong typeof(weakSelf) strongSelf = weakSelf;
        if (!strongSelf || !strongSelf.pendingExitAfterPipStart) { return; }
        BOOL pipActive = [PLVLivePictureInPictureManager sharedInstance].pictureInPictureActive;
        strongSelf.pendingExitAfterPipStart = NO;
        if (!pipActive) {
            [[PLVLivePictureInPictureRestoreManager sharedInstance] cleanRestoreManager];
        }
        if (strongSelf.needExitViewController) {
            strongSelf.needExitViewController();
            strongSelf.needExitViewController = nil;
        }
    });
}

- (void)plv_closeLiveRoomControllerAnimated:(BOOL)animated {
    if (!self.liveRoomVC) {
        return;
    }
    UINavigationController *nav = self.liveRoomVC.navigationController;
    UIViewController *presenting = self.liveRoomVC.presentingViewController;
    UIViewController *navPresenting = nav.presentingViewController;
    if (presenting) {
        [self.liveRoomVC dismissViewControllerAnimated:animated completion:nil];
    } else if (navPresenting) {
        [nav dismissViewControllerAnimated:animated completion:nil];
    } else if (nav) {
        [nav popViewControllerAnimated:animated];
    }
}

#pragma mark - PLVLWPlayerViewControllerProtocol (PIP)

- (void)playerControllerPictureInPictureDidStart:(PLVLWPlayerViewController *)playerController {
    BOOL pendingExitAfterPipStart = self.pendingExitAfterPipStart;
    self.pendingExitAfterPipStart = NO;

    // 无论是“退出触发的小窗”还是手动打开的小窗，这里都需要先配置恢复信息，
    // 否则在返回上一级页面时可能导致小窗链路被错误清理。
    [PLVLivePictureInPictureManager sharedInstance].restoreDelegate = [PLVLivePictureInPictureRestoreManager sharedInstance];
    [PLVLivePictureInPictureRestoreManager sharedInstance].holdingViewController = self.liveRoomVC;
    [PLVLivePictureInPictureRestoreManager sharedInstance].restoreWithPresent = (self.liveRoomVC && !self.liveRoomVC.navigationController);

    if (!pendingExitAfterPipStart) {
        return;
    }

    // 退出场景：开启小窗后再返回上一级页面
    if (self.needExitViewController) {
        self.needExitViewController();
        self.needExitViewController = nil;
    }
}

- (void)playerController:(PLVLWPlayerViewController *)playerController pictureInPictureFailedToStartWithError:(NSError *)error {
    // 保持现有行为：失败时若 pending，则退出并清理
    if (self.pendingExitAfterPipStart) {
        self.pendingExitAfterPipStart = NO;
        [[PLVLivePictureInPictureRestoreManager sharedInstance] cleanRestoreManager];
        [self exitClean];
        if (self.liveRoomVC) {
            if (self.liveRoomVC.navigationController) {
                [self.liveRoomVC.navigationController popViewControllerAnimated:YES];
            } else {
                [self.liveRoomVC dismissViewControllerAnimated:YES completion:nil];
            }
        }
    }
}

- (void)playerControllerPictureInPictureWillStop:(PLVLWPlayerViewController *)playerController {
    BOOL liveRoomVisible = (self.liveRoomVC && self.liveRoomVC.view && self.liveRoomVC.view.window);
    if (self.logoutWhenStopPictureInPicture &&
        !liveRoomVisible &&
        ![PLVLivePictureInPictureManager sharedInstance].restoreDelegate) {
        [self plv_cleanLiveRoomResources];
        self.logoutWhenStopPictureInPicture = NO;
    }
}

- (void)playerControllerPictureInPictureDidStop:(PLVLWPlayerViewController *)playerController {
    // 退出直播间触发的小窗：外部关闭小窗后，需要补一次清理，否则 roomView/pptView 可能被恢复链路持有导致不释放
    BOOL liveRoomVisible = (self.liveRoomVC && self.liveRoomVC.view && self.liveRoomVC.view.window);
    if (liveRoomVisible) {
        return; // 用户仍在直播间内手动开关小窗，不做退出清理
    }

    [[PLVLivePictureInPictureRestoreManager sharedInstance] cleanRestoreManager];
    [self exitClean];
}

#pragma mark - Private (floatView user info)

- (void)configFloatViewWithLinkMicUser:(PLVLinkMicOnlineUser * _Nullable)user {
    self.currentFloatLinkMicUser = user;
    if (!user) {
        // 小窗不展示连麦用户画面，清空昵称与麦克风图标
        [self.floatView setNicknameLabalWithText:@""];
        [self.floatView setMicStateImagesOpen:nil closed:nil];
        return;
    }
    // 昵称格式与连麦小窗一致：actor-昵称
    NSString *actor = [PLVFdUtil checkStringUseable:user.actor] ? [NSString stringWithFormat:@"%@-", user.actor] : @"";
    NSString *nickname = [PLVFdUtil checkStringUseable:user.nickname] ? [NSString stringWithFormat:@"%@%@", actor, user.nickname] : [NSString stringWithFormat:@"unknown%@", user.linkMicUserId];
    [self.floatView setNicknameLabalWithText:nickname];
    [self.floatView setMicStateImagesOpen:[PLVLWUtils imageForWatchResource:@"plvlw_linkmic_window_mic_open"]
                                   closed:[PLVLWUtils imageForWatchResource:@"plvlw_linkmic_window_mic_close"]];
    [self.floatView setMicOpen:user.currentMicOpen];

    __weak typeof(self) weakSelf = self;
    [user addMicOpenChangedBlock:^(PLVLinkMicOnlineUser * _Nonnull onlineUser) {
        __strong typeof(weakSelf) strongSelf = weakSelf;
        if (!strongSelf) return;
        if (onlineUser != strongSelf.currentFloatLinkMicUser) return;
        dispatch_async(dispatch_get_main_queue(), ^{
            [strongSelf.floatView setMicOpen:onlineUser.currentMicOpen];
        });
    } blockKey:self.floatView];
}

#pragma mark - PLVLWPlayerViewControllerProtocol（参考 LC PLVPlayerPresenterDelegate streamStateUpdate）

- (void)playerController:(PLVLWPlayerViewController *)playerController
           codeRateItems:(NSArray<NSString *> *)codeRateItems
                codeRate:(NSString *)codeRate
                   lines:(NSUInteger)lines
                    line:(NSInteger)line
        noDelayWatchMode:(BOOL)noDelayWatchMode {
    NSString *resolvedCodeRate = codeRate;
    if (![PLVFdUtil checkStringUseable:resolvedCodeRate] || ![codeRateItems containsObject:resolvedCodeRate]) {
        resolvedCodeRate = codeRateItems.count > 0 ? codeRateItems.firstObject : nil;
    }
    self.currentCodeRate = resolvedCodeRate;

    if ([PLVFdUtil checkStringUseable:resolvedCodeRate]) {
        [self.homeView.skinContainer.landscapeSkinView updateQuality:resolvedCodeRate];
    }
}

- (void)playerController:(PLVLWPlayerViewController *)playerController streamStateDidChangeToLive:(BOOL)didChangeToLive {
    if (didChangeToLive) {
        [self setNeedsLayout];
        [self layoutIfNeeded];
    }
}

- (void)playerController:(PLVLWPlayerViewController *)playerController liveStreamStateDidChange:(PLVChannelLiveStreamState)liveStreamState {
    [self.homeView updatePageMenuLiveStatus:PLVLWLiveStatusFromChannelLiveStreamState(liveStreamState)];
    if (self.roomData.videoType == PLVChannelVideoType_Live &&
        liveStreamState != PLVChannelLiveStreamState_Live) {
        if (self.isThreeScreenMode && [self.mediaStageView isPPTView:[self.mediaStageView currentMainContentView]]) {
            [self.mediaStageView restorePlayerDisplayViewOnMain];
            [self.mediaStageView setPPTUserInteractionEnabled:NO];
        }
        if (self.mediaStageView.floatViewCreated) {
            [self configFloatViewWithLinkMicUser:nil];
            [self.mediaStageView setFloatViewVisible:NO animated:YES];
        }
    }
    [self setNeedsLayout];
    [self layoutIfNeeded];
}

- (void)playerController:(PLVLWPlayerViewController *)playerController advertViewPlayingDidChange:(BOOL)playing {
    [self.homeView updateAdvertPlaying:playing];
    [self updateScrollViewSkipSkinRectIfNeeded];
}

#pragma mark - Private (Touch passthrough)

- (void)updateScrollViewSkipSkinRectIfNeeded {
    if (!self.mediaView.player.advertPlaying) {
        self.scrollView.advertPlaying = NO;
        self.scrollView.skipSkinRect = CGRectZero;
        return;
    }
    self.scrollView.advertPlaying = YES;
    CGRect skinFrameInScrollView = [self.homeView convertRect:self.homeView.skinContainer.frame toView:self.scrollView];
    self.scrollView.skipSkinRect = skinFrameInScrollView;
}

- (void)playerControllerWannaSwitchLine:(PLVLWPlayerViewController *)playerController {
    [self showMoreLineView];
}

- (void)playerController:(PLVLWPlayerViewController *)playerController playingStateDidChange:(BOOL)playing {
    [self.homeView updatePlayerPlayingState:playing];
}

- (void)updateDowloadProgress:(CGFloat)dowloadProgress
               playedProgress:(CGFloat)playedProgress
                     duration:(NSTimeInterval)duration
  currentPlaybackTimeInterval:(NSTimeInterval)currentPlaybackTimeInterval
          currentPlaybackTime:(NSString *)currentPlaybackTime
                 durationTime:(NSString *)durationTime {
    [self.homeView updatePlaybackProgress:dowloadProgress
                           playedProgress:playedProgress
                                 duration:duration
                           currentTimeStr:currentPlaybackTime
                              durationStr:durationTime];
}

- (void)playerController:(PLVLWPlayerViewController *)playerController playbackVideoInfoDidUpdated:(PLVPlaybackVideoInfoModel *)videoInfo {
    if ([videoInfo isKindOfClass:[PLVPlaybackLocalVideoInfoModel class]]) {
        [self.homeView updatePageMenuLiveStatus:PLVLWLiveStatusCached];
    } else {
        [self.homeView updatePageMenuLiveStatus:PLVLWLiveStatusPlayback];
    }
    [self.homeView updatePlaybackVideoInfo];
}

- (void)playerController:(PLVLWPlayerViewController *)playerController seiDidChangeNewTimeStamp:(long)newTimeStamp {
    if (self.pptView) {
        [self.pptView setSEIDataWithNewTimestamp:newTimeStamp];
    }
}

#pragma mark - PLVDocumentViewDelegate

- (void)documentView_pageStatusChangeWithAutoId:(NSUInteger)autoId pageNumber:(NSUInteger)pageNumber totalPage:(NSUInteger)totalPage pptStep:(NSUInteger)step maxNextNumber:(NSUInteger)maxNextNumber {
    [self.homeView setupDocumentPageNumber:pageNumber totalPage:totalPage maxNextNumber:maxNextNumber];
}

- (void)documentView_changePPTPositionToMain:(BOOL)pptToMain {
    dispatch_async(dispatch_get_main_queue(), ^{
        if (self.isThreeScreenMode && self.linkMicAreaView.inLinkMic) {
            if (pptToMain != self.pptOnMainSite) {
                if (pptToMain) {
                    // exchangeExtraExternalView 依赖 extraExternalView 已就绪，先同步一次
                    [self syncLinkMicExtraExternalView];
                    [self.linkMicAreaView exchangeExtraExternalView];
                } else {
                    [self.linkMicAreaView restoreExternalView];
                }
                [self applyPostMainContentExchangeWithReloadLinkMicWindows:YES];
            } else {
                [self applyPostMainContentExchangeWithReloadLinkMicWindows:NO];
            }
            return;
        }
        if (pptToMain != self.pptOnMainSite) {
            [self.floatView triggerViewExchangeEvent];
        } else {
            [self applyPostMainContentExchangeWithReloadLinkMicWindows:NO];
        }
    });
}

- (NSTimeInterval)documentView_getPlayerCurrentTime {
    return self.mediaView.player.currentPlaybackTime * 1000;
}

- (unsigned int)documentView_getRefreshDelayTime {
    // 与 LC 一致：连麦场景下延迟 0，否则 5000ms
    if (self.linkMicAreaView.inRTCRoom) {
        return 0;
    }
    return 5000;
}

#pragma mark - 三分屏 PPT 信令

- (void)changePPTWithAutoId:(NSUInteger)autoId pageNumber:(NSInteger)pageNumber {
    if (self.pptView) {
        [self.pptView changePPTWithAutoId:autoId pageNumber:pageNumber];
    }
}

@end
