//
//  PLVLWHomeView.m
//  PolyvLiveScenesDemo
//
//  Created by polyv on 2024/12/18.
//  Copyright © 2024 PLV. All rights reserved.
//

#import "PLVLWHomeView.h"
#import "PLVLWUtils.h"

// 模块
#import "PLVRoomDataManager.h"
#import "PLVLWChatroomViewModel.h"
#import "PLVPopoverView.h"
#import "PLVRewardDisplayManager.h"
#import <PLVLiveScenesSDK/PLVSocketManager.h>

// UI
#import "PLVLWHomeAnchorInfoAreaView.h"
#import "PLVLWHomeTopToolView.h"
#import "PLVLWHomePageMenuView.h"
#import "PLVLWTopToolPopupView.h"
#import "PLVLWBuyViewController.h"
#import "PLVCommodityDetailViewController.h"
#import "PLVBaseNavigationController.h"
#import "PLVLWHomeSkinContainer.h"
#import "PLVLWTopToolModel.h"
#import "PLVLWPlaybackSheetView.h"
#import "PLVLWCommodityPushView.h"
#import "PLVLWOnlineListRuleSheetView.h"
#import "PLVCommodityDetailPopupView.h"
#import "PLVCommodityExplainedViewController.h"
#import "PLVLivePictureInPictureRestoreManager.h"


// SDK
#import <PLVLiveScenesSDK/PLVLiveScenesSDK.h>
#import "PLVFoundationSDK/PLVFdUtil.h"
#import "PLVLWMediaPipSet.h"

/// view hierarchy
///
/// (UIView) self
/// ├── (UIView) portraitContainer                // 竖屏布局容器
/// │   ├── (UIButton) backButton                // 返回按钮
/// │   ├── (PLVLWHomeAnchorInfoAreaView) anchorInfoAreaView   // 主播信息区域
/// │   ├── (PLVLWHomeTopToolView) topToolAreaView             // 顶部工具栏
/// │   └── (PLVLWHomePageMenuView) pageMenuAreaView           // 多功能菜单核心区域
/// ├── (PLVLWHomeSkinContainer) skinContainer   // 播放器皮肤容器（横屏/竖屏均有）
/// │   ├── (PLVLWHomeAnchorInfoAreaView) anchorInfoAreaView   // 主播信息区域（横屏时添加）
/// │   └── (PLVLWHomeTopToolView) topToolAreaView             // 顶部工具栏（横屏时添加）
/// ├── (PLVPopoverView) popoverView             // 浮动区域（如互动、奖励、公告等弹窗）
/// │   └── (PLVInteractGenericView) interactView // 互动视图
/// └── (PLVLWBuyViewController) buyVctrl        // 商品库弹窗（以 modal 方式弹出）
///
/// [竖屏]
/// (UIView) portraitContainer
/// ├── (UIButton) backButton
/// ├── (PLVLWHomeAnchorInfoAreaView) anchorInfoAreaView
/// ├── (PLVLWHomeTopToolView) topToolAreaView
/// └── (PLVLWHomePageMenuView) pageMenuAreaView
///
/// [横屏]
/// (PLVLWHomeSkinContainer) skinContainer
/// ├── (PLVLWHomeAnchorInfoAreaView) anchorInfoAreaView
/// └── (PLVLWHomeTopToolView) topToolAreaView
/// │__ (PLVLWCommodityPushView) pushView 商品推送视图 (如果需要显示)
///
/// 其他弹出层
/// ├── (PLVPopoverView) popoverView
/// │   └── (PLVInteractGenericView) interactView
/// └── (PLVLWBuyViewController) buyVctrl

@interface PLVLWHomeView ()<
PLVLWHomeTopToolViewDelegate,
PLVPopoverViewDelegate,
PLVInteractGenericViewDelegate,
PLVLWHomePageMenuViewDelegate,
PLVCommodityDetailViewControllerDelegate,
PLVLWBuyViewControllerDelegate,
PLVLWHomeSkinContainerDelegate,
PLVLWChatroomViewModelProtocol,
PLVLWCommodityPushViewDelegate,
PLVCommodityDetailPopupViewDelegate,
PLVCommodityExplainedViewControllerDelegate,
PLVSocketManagerProtocol,
PLVRoomDataManagerProtocol
>

#pragma mark 业务数据
@property (nonatomic, weak) PLVRoomDataManager *roomDataManager;
@property (nonatomic, weak) PLVRoomData *roomData;
@property (nonatomic, weak) PLVLWChatroomViewModel *chatRoomViewModel;
@property (nonatomic, strong) NSURL *commodityURL;

#pragma mark 模块

#pragma mark UI
@property (nonatomic, strong) UIView *portraitContainer;    // 竖屏布局容器 封装竖屏控件
@property (nonatomic, strong) UIButton *backButton;         // 退出当前界面按钮
@property (nonatomic, strong) PLVLWHomeAnchorInfoAreaView *anchorInfoAreaView;   // 主播信息区域
@property (nonatomic, strong) PLVLWHomeTopToolView *topToolAreaView;             // 顶部工具栏区域
@property (nonatomic, strong) PLVLWTopToolPopupView *topToolPopupView;           // 顶部工具栏 对应弹出视图
@property (nonatomic, strong) PLVLWBuyViewController *buyVctrl;                  // 商品库
@property (nonatomic, strong) PLVLWCommodityPushView *goodPushView;                  // 商品推送视图
@property (nonatomic, strong) UIView *goodPushViewContainer;                  // 商品推送视图容器
//@property (nonatomic, strong) PLVCommodityCardDetailView *cardDetailView;      // 卡片推送加载视图
@property (nonatomic, strong) PLVLWHomePageMenuView *pageMenuAreaView;           // 多功能菜单核心区域（子功能）
@property (nonatomic, strong) PLVPopoverView *popoverView;                       // 浮动区域
@property (nonatomic, strong) PLVCommodityDetailPopupView *commodityDetailPopupView; // 商品详情弹出页
@property (nonatomic, strong) PLVPinMessagePopupView *pinMsgPopupView; // 评论上墙视图

@property (nonatomic, strong) PLVLWOnlineListRuleSheetView *onlineListRuleSheetView;            // 用户列表规则

@property (nonatomic, strong) PLVLWHomeSkinContainer *skinContainer; // 播放器皮肤容器

@property (nonatomic, assign) BOOL isPortraitMode;
/// 当前是否为竖屏视频（宽高比 < 1）；以 warmUpResolutionRatio 为默认值，视频实际尺寸到达后更新
@property (nonatomic, assign) BOOL isVerticalVideo;

@property (nonatomic, weak) UIViewController *liveRoomVC;

/// 打赏动画管理器
@property (nonatomic, strong) PLVRewardDisplayManager *rewardDisplayManager;

/// 小窗播放设置面板
@property (nonatomic, strong) PLVLWMediaPipSet *pipPopSet;

/// 缓存播放器同步后的直播状态
@property (nonatomic, assign) PLVLWLiveStatus cachedDescLiveStatusForTopPopup;
@property (nonatomic, assign) BOOL hasCachedDescLiveStatusForTopPopup;
@property (nonatomic, assign) CGRect displayContentRect; // 播放器实际显示区域（用于皮肤与菜单对齐）

@end

@implementation PLVLWHomeView{
     /// PLVSocketManager回调的执行队列
    dispatch_queue_t socketDelegateQueue;
}

#pragma mark -- [Life Cycle]
- (instancetype)initWithLiveRoom:(UIViewController *)liveRoom roomDataManager:(PLVRoomDataManager *)roomDataManager chatRoomManager:(PLVLWChatroomViewModel *)chatRoomViewModel isPortraitMode:(BOOL)isPortraitMode{
    if (self = [super init]){
        self.roomDataManager  = roomDataManager;
        self.roomData = roomDataManager.roomData;

        self.chatRoomViewModel = chatRoomViewModel;
        self.isPortraitMode = isPortraitMode;

        //监听消息
        [self.chatRoomViewModel addDelegate:self delegateQueue:dispatch_get_main_queue()];
        [self.roomDataManager addDelegate:self delegateQueue:dispatch_get_main_queue()];

         socketDelegateQueue = dispatch_get_main_queue();
        [[PLVSocketManager sharedManager] addDelegate:self delegateQueue:socketDelegateQueue];

        self.liveRoomVC = liveRoom;

        [self initUI];
        [self freshUIWithData];
    }
    return self;
}

- (void)dealloc {
    // 移除聊天室代理
    [self.roomDataManager removeDelegate:self];
}

- (void)layoutSubviews{
    [super layoutSubviews];

    [self updateUI];
}

#pragma mark -- [Setup]

- (void)initUI{
    // 设置背景色为透明
    self.backgroundColor = [UIColor clearColor];

    // 添加竖屏容器视图
    [self addSubview:self.portraitContainer];
    // 添加返回按钮
    [self.portraitContainer addSubview:self.backButton];
    // 添加主播信息区域视图
    [self.portraitContainer addSubview:self.anchorInfoAreaView];
    // 添加顶部工具区域视图
    [self.portraitContainer addSubview:self.topToolAreaView];

    // 添加页面菜单区域视图
    [self.portraitContainer addSubview:self.pageMenuAreaView];

    // 添加播放器皮肤容器
    [self addSubview:self.skinContainer];

    // 添加弹出视图
    [self addSubview:self.popoverView];
    [self addSubview:self.pinMsgPopupView];
    // 商品详情弹出页需要位于互动弹层之上
    [self addSubview:self.commodityDetailPopupView];
}

- (void)updateUI{
    BOOL fullscreen = [UIScreen mainScreen].bounds.size.width > [UIScreen mainScreen].bounds.size.height;
    if (fullscreen){
        [self updateLandscapeUI];
    }
    else{
        [self updatePortraitUI];
    }
}

- (void)updatePortraitUI{
    // 添加子控件
    // 显示竖屏容器
    self.portraitContainer.hidden = NO;

    // 将主播信息区域视图添加到竖屏容器
    [self.portraitContainer addSubview:self.anchorInfoAreaView];
    // 将顶部工具区域视图添加到竖屏容器
    [self.portraitContainer addSubview:self.topToolAreaView];

    // 计算返回按钮的frame
    CGFloat start_x = 16;
    CGFloat start_y = P_SafeAreaTopEdgeInsets() + 11;
    self.backButton.frame = CGRectMake(start_x, start_y, 20, 20);

    // 计算主播信息区域视图的frame
    start_x = CGRectGetMaxX(self.backButton.frame) + 2;
    start_y = P_SafeAreaTopEdgeInsets();
    self.anchorInfoAreaView.frame = CGRectMake(start_x, start_y, self.bounds.size.width, 44);

    // 计算顶部工具区域视图的frame
    start_x = 16;
    start_y = CGRectGetMaxY(self.anchorInfoAreaView.frame) + 6;
    self.topToolAreaView.frame = CGRectMake(start_x, start_y, self.bounds.size.width, 20);

    // 获取连麦区域高度（从 delegate 获取）
    CGFloat linkMicAreaHeight = 0;
    if (self.delegate && [self.delegate respondsToSelector:@selector(plvLWHomeView_getLinkMicAreaHeight:)]) {
        linkMicAreaHeight = [self.delegate plvLWHomeView_getLinkMicAreaHeight:self];
    }

    // 皮肤顶部 Y（紧接顶部工具栏底边 + 连麦区域高度）
    CGFloat skinTopY = CGRectGetMaxY(self.topToolAreaView.frame) + 5 + linkMicAreaHeight;

    CGRect targetSkinFrame;

    if (self.isPortraitMode && self.isVerticalVideo) {
        // 竖屏模版 + 竖屏视频：皮肤从顶部工具栏延伸至底部工具栏上方
        // 底部工具栏（PLVLWChatroomView.bottomToolView）高度 36，贴安全区底边
        CGFloat skinBottomY = self.bounds.size.height - P_SafeAreaBottomEdgeInsets() - 36;
        CGFloat skinHeight = MAX(skinBottomY - skinTopY, 0);
        targetSkinFrame = CGRectMake(0, skinTopY, self.bounds.size.width, skinHeight);
    } else {
        // 横屏模版（isPortraitMode == NO）或 宽屏视频：皮肤固定 16:9
        targetSkinFrame = CGRectMake(0, skinTopY, self.bounds.size.width, self.bounds.size.width * 9.0 / 16.0);
    }

    // 竖屏播放器皮肤布局
    if (self == self.skinContainer.superview) {
        self.skinContainer.frame = targetSkinFrame;
    }

    // 页面菜单区域视图：始终紧贴 16:9 皮肤底边（与视频类型无关）
    CGRect baseSkinFrame = CGRectMake(0, skinTopY, self.bounds.size.width, self.bounds.size.width * 9.0 / 16.0);
    start_x = 0;
    start_y = CGRectGetMaxY(baseSkinFrame);
    self.pageMenuAreaView.frame = CGRectMake(start_x, start_y, self.bounds.size.width, self.bounds.size.height - start_y);

    // 设置弹出视图的frame，使其铺满整个视图
    self.popoverView.frame = self.bounds;
    self.pinMsgPopupView.frame = CGRectMake((self.bounds.size.width - 320) / 2.0, P_SafeAreaTopEdgeInsets() + 80, 320, 66);
    self.commodityDetailPopupView.frame = self.bounds;
    // 通知商品购买控制器其视图将要布局子视图
    [self.buyVctrl viewWillLayoutSubviews];

    // 设置竖屏容器的frame，使其铺满整个视图
    self.portraitContainer.frame = self.bounds;
}

- (void)updateLandscapeUI{
    self.portraitContainer.hidden = YES;

    [self.skinContainer addAnchorInfoView:self.anchorInfoAreaView];
    [self.skinContainer addTopToolView:self.topToolAreaView];

    self.skinContainer.frame = self.bounds;
    self.popoverView.frame = self.bounds;
    self.pinMsgPopupView.frame = CGRectMake((self.bounds.size.width - 320) / 2.0, 47, 320, 66);
    self.commodityDetailPopupView.frame = self.bounds;
}

- (void)freshUIWithData{
    // 以封面图比例作为视频方向的默认判断（视频尺寸回调到来前的兜底值）
    [self updateIsVerticalVideoFromWarmUpRatio];

    // 主播信息刷新
    PLVLWAnchorInfoModel *anchorModel = [[PLVLWAnchorInfoModel alloc] init];
    anchorModel.avatarUrl = self.roomData.menuInfo.coverImage;
    anchorModel.anchorName = self.roomData.menuInfo.publisher;
    anchorModel.viewCount = self.roomData.menuInfo.pageView.integerValue;
    [self.anchorInfoAreaView freshUIWithData:anchorModel];

    // 顶部工具栏信息刷新
    NSMutableArray<PLVLWTopToolModel *> *topToolModels = [NSMutableArray array];

    // 如果是横屏布局 添加直播介绍
    if (self.isPortraitMode) {
        PLVLWTopToolModel *liveIntroModel = [[PLVLWTopToolModel alloc] init];
        liveIntroModel.toolType = PLVLWTopToolTypeIntro;
        liveIntroModel.title = @"介绍";
        liveIntroModel.iconUrl = @"plvlw_home_liveintro_icon";
        [topToolModels addObject: liveIntroModel];
    }

    // 如果支持多会场 添加多会场选项
    if (self.roomData.menuInfo.multiMeetingEnabled) {
        PLVLWTopToolModel *multiMeetingModel = [[PLVLWTopToolModel alloc] init];
        multiMeetingModel.toolType = PLVLWTopToolTypeMultiMeeting;
        multiMeetingModel.title = @"分会场";
        multiMeetingModel.iconUrl = @"plvlw_home_multimeet_icon";
        [topToolModels addObject: multiMeetingModel];
    }
    [self.topToolAreaView addTopToolModels:topToolModels];
    [self updateBottomToolBarVisibilityWithMenuInfo:self.roomData.menuInfo];
    [self.skinContainer.landscapeSkinView updateLikeCount:self.roomData.likeCount];
}

- (BOOL)hasDisplayEnabledMenus:(PLVLiveVideoChannelMenuInfo *)menuInfo {
    if (!menuInfo || ![menuInfo.channelMenus isKindOfClass:[NSArray class]] || menuInfo.channelMenus.count == 0) {
        return NO;
    }

    for (PLVLiveVideoChannelMenu *menu in menuInfo.channelMenus) {
        if ([menu isKindOfClass:[PLVLiveVideoChannelMenu class]] && menu.displayEnabled) {
            return YES;
        }
    }
    return NO;
}

- (void)updateBottomToolBarVisibilityWithMenuInfo:(PLVLiveVideoChannelMenuInfo *)menuInfo {
    BOOL hasDisplayMenus = [self hasDisplayEnabledMenus:menuInfo];
    [self.skinContainer.landscapeSkinView setBottomToolBarVisible:hasDisplayMenus];
    [self.pageMenuAreaView.chatVctrl setBottomToolBarVisible:hasDisplayMenus];
}


#pragma mark -- [Public]

- (void)resetskinContainerView{
    [self insertSubview:self.skinContainer belowSubview:self.popoverView];
    CGRect skinContainerFrame = self.skinContainer.frame;
    skinContainerFrame.origin.x = 0;
    self.skinContainer.frame = skinContainerFrame;
}

- (void)updateUserInfo {
    [self.popoverView.interactView updateUserInfo];
    [self.pageMenuAreaView updateLiveUserInfo];
    [self.pageMenuAreaView updateQAUserInfo];
}

- (void)updatePageMenuLiveStatus:(PLVLWLiveStatus)liveStatus {
    [self.pageMenuAreaView updateLiveStatus:liveStatus];
    self.cachedDescLiveStatusForTopPopup = liveStatus;
    self.hasCachedDescLiveStatusForTopPopup = YES;
    if (_topToolPopupView) {
        [self.topToolPopupView updateLiveStatus:liveStatus];
    }
}

- (void)updateDisplayContentRect:(CGRect)displayContentRect {
    BOOL rectChanged = !CGRectEqualToRect(self.displayContentRect, displayContentRect);
    self.displayContentRect = displayContentRect;
    if (rectChanged) {
        [self setNeedsLayout];
    }
    [self.pageMenuAreaView updateDisplayContentRect:displayContentRect];
}

- (void)exitClean {
    [self.skinContainer exitClean];

    // 移除Socket代理
    [[PLVSocketManager sharedManager] removeDelegate:self];

    // 清理奖励显示管理器
    if (self.rewardDisplayManager) {
        self.rewardDisplayManager = nil;
    }
}

#pragma mark -- [Private]

/// 以 warmUpResolutionRatio（封面图宽高比）作为视频方向默认值
/// ratio < 1.0 → 竖屏视频；ratio >= 1.0 或未配置 → 宽屏视频
- (void)updateIsVerticalVideoFromWarmUpRatio {
    NSNumber *ratio = self.roomData.menuInfo.warmUpResolutionRatio;
    if (ratio && [ratio floatValue] > 0) {
        self.isVerticalVideo = ([ratio floatValue] < 1.0);
    }
    // 未配置时保持默认值 NO（宽屏视频）
}

// 跳转至商品详情页
- (void)jumpToCommodityDetailViewController {
    PLVCommodityDetailViewController *commodityDetailVC = [[PLVCommodityDetailViewController alloc] initWithCommodityURL:self.commodityURL];
    commodityDetailVC.delegate = self;
    self.commodityURL = nil;
    if (self.liveRoomVC.navigationController) {
        self.liveRoomVC.navigationController.navigationBarHidden = NO;
        [self.liveRoomVC.navigationController pushViewController:commodityDetailVC animated:YES];
    } else {
        // TODO: 补齐画中画逻辑
//        [PLVLivePictureInPictureRestoreManager sharedInstance].restoreWithPresent = NO;
        PLVBaseNavigationController *nav = [[PLVBaseNavigationController alloc] initWithRootViewController:commodityDetailVC];
        nav.navigationBarHidden = NO;
        nav.modalPresentationStyle = UIModalPresentationFullScreen;
        [self.liveRoomVC presentViewController:nav animated:YES completion:nil];
    }
}

/// 跳转至商品讲解页
- (void)jumpToCommodityExplainedViewController:(PLVCommodityModel *)commodity {
    if (self.roomDataManager.roomData.videoType != PLVChannelVideoType_Live || !commodity || commodity.productId <= 0) {
        return;
    }
    if (self.delegate && [self.delegate respondsToSelector:@selector(plvLWHomeView:setPlayerMuted:)]) {
        [self.delegate plvLWHomeView:self setPlayerMuted:YES];
    }
    PLVCommodityExplainedViewController *explainedVC = [[PLVCommodityExplainedViewController alloc] initWithProductId:[@(commodity.productId) stringValue] roomData:self.roomDataManager.roomData];
    explainedVC.delegate = self;
    if (self.liveRoomVC.navigationController) {
        self.liveRoomVC.navigationController.navigationBarHidden = NO;
        [self.liveRoomVC.navigationController pushViewController:explainedVC animated:YES];
    } else {
        [PLVLivePictureInPictureRestoreManager sharedInstance].restoreWithPresent = NO;
        PLVBaseNavigationController *nav = [[PLVBaseNavigationController alloc] initWithRootViewController:explainedVC];
        nav.navigationBarHidden = NO;
        nav.modalPresentationStyle = UIModalPresentationFullScreen;
        [self.liveRoomVC presentViewController:nav animated:YES completion:nil];
    }
}

// 发送商品点击事件
- (void)sendProductClickedEvent:(PLVCommodityModel *)model {
    if (self.goodPushView && model) {
        [self.goodPushView sendProductClickedEvent:model];
    }
}

- (void)notifyWillShowInteractView {
    if (self.delegate && [self.delegate respondsToSelector:@selector(plvLWHomeView_willShowInteractView:)]) {
        [self.delegate plvLWHomeView_willShowInteractView:self];
    }
}

#pragma mark -- [Getter]

- (UIButton *)backButton{
    if (!_backButton){
        _backButton = [[UIButton alloc] init];
        [_backButton setImage:[PLVLWUtils imageForWatchResource:@"plvlw_icon_back_image"] forState:UIControlStateNormal];
        [_backButton addTarget:self action:@selector(backButtonClick:) forControlEvents:UIControlEventTouchUpInside];
    }
    return _backButton;
}

- (UIView *)portraitContainer{
    if (!_portraitContainer){
        _portraitContainer = [[UIView alloc] init];
    }
    return _portraitContainer;
}

- (PLVLWHomeAnchorInfoAreaView *)anchorInfoAreaView{
    if (!_anchorInfoAreaView){
        _anchorInfoAreaView = [[PLVLWHomeAnchorInfoAreaView alloc] init];
    }

    return _anchorInfoAreaView;
}

- (PLVLWHomeTopToolView *)topToolAreaView{
    if (!_topToolAreaView){
        _topToolAreaView = [[PLVLWHomeTopToolView alloc] init];
        _topToolAreaView.delegate = self;
    }

    return _topToolAreaView;
}

- (PLVLWTopToolPopupView *)topToolPopupView{
    if (!_topToolPopupView){
        _topToolPopupView = [[PLVLWTopToolPopupView alloc] initWithRoomData:self.roomData isPortraitMode:self.isPortraitMode];
        _topToolPopupView.backgroundColor = [UIColor clearColor];
    }

    return _topToolPopupView;
}

- (PLVLWHomePageMenuView *)pageMenuAreaView{
    if (!_pageMenuAreaView){
        _pageMenuAreaView = [[PLVLWHomePageMenuView alloc] initWithLiveRoom:self.liveRoomVC
                                                            roomDataManager:self.roomDataManager chatRoomManager:self.chatRoomViewModel isPortraitMode:self.isPortraitMode];
        _pageMenuAreaView.delegate = self;
    }
    return _pageMenuAreaView;
}

- (PLVPopoverView *)popoverView {
    if (!_popoverView) {
        _popoverView = [[PLVPopoverView alloc] initWithLiveRoom:self.roomDataManager.roomData.videoType == PLVChannelVideoType_Live
                                                       roomData:self.roomDataManager.roomData];
        _popoverView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
        if (self.roomDataManager.roomData.videoType == PLVChannelVideoType_Live) {
            _popoverView.delegate = self;
        }
        _popoverView.interactView.delegate = self;
    }
    return _popoverView;
}

- (PLVLWCommodityPushView *)goodPushView{
    if (!_goodPushView){
        _goodPushView = [[PLVLWCommodityPushView alloc] initWithRoomData:self.roomData];
        _goodPushView.delegate = self;
    }
    return _goodPushView;
}

- (UIView *)goodPushViewContainer{
    if (!_goodPushViewContainer){
        _goodPushViewContainer = [[UIView alloc] init];
    }
    return _goodPushViewContainer;
}
- (PLVLWHomeSkinContainer *)skinContainer{
    if (!_skinContainer){
        _skinContainer = [[PLVLWHomeSkinContainer alloc] initWithRoomData:self.roomData isPortrait:self.isPortraitMode];
        _skinContainer.delegate = self;
    }
    return _skinContainer;
}

- (PLVPinMessagePopupView *)pinMsgPopupView {
    if (!_pinMsgPopupView) {
        _pinMsgPopupView = [[PLVPinMessagePopupView alloc] init];
        _pinMsgPopupView.hidden = YES;
    }
    return _pinMsgPopupView;
}

- (PLVCommodityDetailPopupView *)commodityDetailPopupView {
    if (!_commodityDetailPopupView) {
        _commodityDetailPopupView = [[PLVCommodityDetailPopupView alloc] initWithRoomData:self.roomData];
        _commodityDetailPopupView.delegate = self;
        _commodityDetailPopupView.hidden = YES;
    }
    return _commodityDetailPopupView;
}

- (PLVLWOnlineListRuleSheetView *)onlineListRuleSheetView {
    if (!_onlineListRuleSheetView) {
        _onlineListRuleSheetView = [[PLVLWOnlineListRuleSheetView alloc] init];
        [_onlineListRuleSheetView setSheetCornerRadius:16.0];
    }
    return _onlineListRuleSheetView;
}

#pragma mark - [Delegate]
#pragma mark PLVSocketManager Protocol

- (void)socketMananger_didReceiveMessage:(NSString *)subEvent
                                    json:(NSString *)jsonString
                              jsonObject:(id)object {
    NSDictionary *jsonDict = (NSDictionary *)object;
    if (![jsonDict isKindOfClass:[NSDictionary class]]) {
        return;
    }
    if ([subEvent isEqualToString:@"BULLETIN"]) { //
         [self bulletinEvent:jsonDict];
    } else if ([subEvent isEqualToString:@"REMOVE_BULLETIN"]) { //
//        [self removeBulletinEvent:jsonDict];
    } else if ([subEvent isEqualToString:@"LIKES"]) {
        // [self likesEvent:jsonDict];
    } else if ([subEvent isEqualToString:@"PRODUCT_MESSAGE"]) {
        // 横屏状态 才处理消息，竖屏状态在chatroomview 中处理了
        BOOL fullscreen = [UIScreen mainScreen].bounds.size.width > [UIScreen mainScreen].bounds.size.height;
        if (!fullscreen) {
            return;
        }
        [self productMessageEvent:jsonDict];
    }

    // 消息事件只刷新对应内容，不打断用户正在操作的更多面板。
}

- (void)socketMananger_didReceiveEvent:(NSString *)event
                              subEvent:(NSString *)subEvent
                                  json:(NSString *)jsonString
                            jsonObject:(id)object {
    NSDictionary *jsonDict = (NSDictionary *)object;
    if (![jsonDict isKindOfClass:[NSDictionary class]]) {
        return;
    }

    if ([event isEqualToString:@"newsPush"]) {
        // [self newsPushEvent:jsonDict];
    } else if ([event isEqualToString:@"product"]) {
        if ([subEvent isEqualToString:@"PRODUCT_CLICK_TIMES"]) {
            NSDictionary *jsonDict = (NSDictionary *)object;
            if ([PLVFdUtil checkDictionaryUseable:jsonDict]) {
                [self.goodPushView updateProductClickTimes:jsonDict];
            }
        }
    }
}

- (void)bulletinEvent:(NSDictionary *)jsonDict {
    if (self.roomDataManager.roomData.videoType == PLVChannelVideoType_Playback) {
        return;
    }

    NSString *content = PLV_SafeStringForDictKey(jsonDict, @"content");
    BOOL enabled = PLV_SafeBoolForDictKey(jsonDict, @"isTop");
    if ([PLVFdUtil checkStringUseable:content] && enabled) {

        [self.pageMenuAreaView.chatVctrl showBulletinWithContent:content];
    }
}

- (void)productMessageEvent:(NSDictionary *)jsonDict {
    NSString *subEvent = PLV_SafeStringForDictKey(jsonDict, @"EVENT");
    if (![subEvent isEqualToString:@"PRODUCT_MESSAGE"]) {
        return;
    }
    NSInteger status = PLV_SafeIntegerForDictKey(jsonDict, @"status");

    if (status == 10) {
        // 收到 开启/关闭商品列表 消息时进行处理
        NSDictionary *contentDict = PLV_SafeDictionaryForDictKey(jsonDict, @"content");
        NSString *enabledString = PLV_SafeStringForDictKey(contentDict, @"enabled");
        BOOL enabled = [enabledString isEqualToString:@"N"]?NO:YES;
        if (!enabled && _goodPushView) { // 收到 关闭商品列表 消息时进行处理
            [ _goodPushView hide];
        }
//        [self showShoppingCart:enabled];
    }
//    else if (self.shoppingCartButton.isHidden) {
//        return; // 未开启商品功能
//    }

    if (9 == status) {
        NSDictionary *content = PLV_SafeDictionaryForDictKey(jsonDict, @"content");
        PLVCommodityModel *model = [PLVCommodityModel commodityModelWithDict:content];
        if (![PLVFdUtil checkStringUseable:model.productPushRule]) {
            return;
        }

        [self notifyWillShowInteractView];
        if ([model.productPushRule isEqualToString:@"smallCard"]) {
            __weak typeof(self)weakSelf = self;
            plv_dispatch_main_async_safe(^{
                [weakSelf.skinContainer addSubview:weakSelf.goodPushViewContainer];
                weakSelf.goodPushViewContainer.frame = CGRectMake(weakSelf.skinContainer.bounds.size.width - 104 -20, 88, 104, 204);
                [weakSelf.goodPushView setModel:model];
                [weakSelf.goodPushView showOnView:weakSelf.goodPushViewContainer initialFrame:weakSelf.goodPushViewContainer.bounds];
            })

//            if (self.visiable) {
//                [self.pushView reportTrackEvent];
//            }
        } else {
            [_goodPushView hide];
        }
    } else if (status == 3 || status == 2) { // 收到 删除/下架商品 消息时进行处理
        [ _goodPushView hide];
    }
}


#pragma mark [PLVLWChatroomViewModelProtocol]
- (void)chatroomManager_startCardPush:(BOOL)start pushInfo:(NSDictionary *)pushDict{
    // 接收卡片推送事件
    if (start) {
        [self notifyWillShowInteractView];
    }
    [self.skinContainer.landscapeSkinView.topToolView.interactWidgetView startCardPush:start cardPushInfo:pushDict];

    // 添加卡片推送点击事件回调
    __weak typeof(self) weakSelf = self;
    self.skinContainer.landscapeSkinView.topToolView.interactWidgetView.onTapCardPushBlock = ^(PLVLWLandscapeWidgetView *widgetView, NSDictionary *info) {
        [weakSelf notifyWillShowInteractView];
        [weakSelf.popoverView.interactView openNewPushCardWithDict:info];
    };

    // // 处理商品小卡片推送
    // if (start && [PLVFdUtil checkDictionaryUseable:pushDict]) {
    //     NSString *type = PLV_SafeStringForDictKey(pushDict, @"type");
    //     if ([type isEqualToString:@"product"]) {
    //         NSDictionary *contentDict = PLV_SafeDictionaryForDictKey(pushDict, @"content");
    //         if ([PLVFdUtil checkDictionaryUseable:contentDict]) {
    //             // 创建商品模型
    //             PLVCommodityModel *model = [PLVCommodityModel modelWithSocketObject:contentDict];
    //             if (model && [model.productPushRule isEqualToString:@"smallCard"]) {
    //                 // 懒加载商品推送视图
    //                 if (!self.pushView) {
    //                     self.pushView = [[PLVLWCommodityPushView alloc] initWithRoomData:self.roomData];
    //                     self.pushView.delegate = self;
    //                 }

    //                 // 设置模型并显示
    //                 self.pushView.model = model;

    //                 // 计算显示位置
    //                 CGFloat width = 104;
    //                 CGFloat height = 204;
    //                 CGFloat x = self.skinContainer.bounds.size.width - width - 20;
    //                 CGFloat y = 80;
    //                 CGRect frame = CGRectMake(x, y, width, height);

    //                 // 显示商品推送视图
    //                 [self.pushView showOnView:self.skinContainer initialFrame:frame];

    //                 // 上报日志
    //                 [self.pushView reportTrackEvent];
    //             }
    //         }
    //     }
    // } else if (!start) {
    //     // 隐藏商品推送视图
    //     [self.pushView hide];
    // }
}

- (void)chatroomManager_updateProductClickTimes:(NSDictionary *)dict {
    // 更新商品点击次数
    if (self.goodPushView && [PLVFdUtil checkDictionaryUseable:dict]) {
        [self.goodPushView updateProductClickTimes:dict];
    }
}

- (void)chatroomManager_rewardSuccess:(NSDictionary *)modelDict {
    // 横屏才显示
    BOOL fullscreen = [UIScreen mainScreen].bounds.size.width > [UIScreen mainScreen].bounds.size.height;
    if (!fullscreen) {
        return;
    }

    // 解析打赏数据
    NSInteger goodNum = [[modelDict objectForKey:@"goodNum"] integerValue];
    NSString *unick = [modelDict objectForKey:@"unick"];

    // 创建礼物模型
    PLVRewardGoodsModel *goodsModel = [PLVRewardGoodsModel modelWithSocketObject:modelDict];

    // 懒加载打赏动画管理器
    if (!self.rewardDisplayManager) {
        self.rewardDisplayManager = [[PLVRewardDisplayManager alloc] init];
        // 横屏皮肤下需要避开顶部工具栏区域
        self.rewardDisplayManager.superView = self.skinContainer.rewardDisplayContainerView;
    }

    // 显示打赏动画
    [self notifyWillShowInteractView];
    NSDictionary *rewardUser = PLV_SafeDictionaryForDictKey(modelDict, @"rewardUser");
    [self.rewardDisplayManager addGoodsShowWithModel:goodsModel goodsNum:goodNum personName:unick
                                      userLevels:[PLVUserLevel levelsWithValue:rewardUser[@"userLevels"]]];
}

- (void)chatroomManager_didUpdateOnlineList:(NSArray<PLVChatUser *> *)list total:(NSInteger)total {
    [self.pageMenuAreaView updateOnlineList:list total:total];
}

- (void)chatroomManager_checkRedpackStateResult:(PLVRedpackState)state chatModel:(PLVChatModel *)model {
    if (!model) {
        return;
    }
    plv_dispatch_main_async_safe(^{
        [self notifyWillShowInteractView];
        [self.popoverView.interactView openRedpackWithChatModel:model];
    })
}

#pragma mark PLVPopoverViewDelegate

#pragma mark PLVInteractGenericViewDelegate

- (void)backButtonClick:(UIButton *)button{
    [self.pageMenuAreaView leaveLiveRoom];
    if (self.liveRoomVC){
        if ([self.liveRoomVC respondsToSelector:@selector(exitCleanCurrentLiveController)]) {
            [self.liveRoomVC performSelector:@selector(exitCleanCurrentLiveController)];
        } else if (self.liveRoomVC.navigationController){
            [self.liveRoomVC.navigationController popViewControllerAnimated:YES];
        } else {
            [self.liveRoomVC dismissViewControllerAnimated:YES completion:nil];
        }
    }
}

#pragma mark - PLVLWHomeTopToolViewDelegate

- (void)topToolAreaView:(PLVLWHomeTopToolView *)topToolAreaView didSelectItem:(nonnull PLVLWTopToolModel *)model{
    [self addSubview:self.topToolPopupView];
    self.topToolPopupView.frame = self.bounds;
    [self.topToolPopupView layoutIfNeeded];
    [self.topToolPopupView showViewWithContentType:model.toolType];
    if (model.toolType == PLVLWTopToolTypeIntro && self.hasCachedDescLiveStatusForTopPopup) {
        [self.topToolPopupView updateLiveStatus:self.cachedDescLiveStatusForTopPopup];
    }
}

#pragma mark PLVPopoverViewDelegate

- (void)popoverViewDidDonatePointWithError:(NSString *)error {
//    plv_dispatch_main_async_safe(^{
//        [PLVLWUtils showHUDWithTitle:error detail:@"" view:self];
//    })
}

#pragma mark PLVInteractGenericViewDelegate

- (void)plvInteractGenericView:(PLVInteractGenericView *)interactView loadWebViewURL:(NSURL *)url insideLoad:(BOOL)insideLoad {
    if (insideLoad) {
//        [self.cardDetailView loadWebviewWithCardURL:url];
//        if (self.currentLandscape) {
//            [self.liveRoomSkinView hiddenLiveRoomPlayerSkinView:YES];
//            [self.cardDetailView showOnView:self.view frame:CGRectMake(self.view.bounds.size.width * 0.6, 0, self.view.bounds.size.width * 0.4, self.view.bounds.size.height)];
//        } else {
//            [self.cardDetailView showOnView:self.view frame:CGRectMake(0, CGRectGetMinY(self.menuAreaView.frame) +  48, self.menuAreaView.bounds.size.width, self.menuAreaView.bounds.size.height - 48)];
//        }
    } else {
        self.commodityURL = url;
        [self jumpToCommodityDetailViewController];
    }
}

- (void)plvInteractGenericView:(PLVInteractGenericView *)interactView
                didOpenRedpack:(NSString *)redpackId
                        status:(NSString *)status {
    [self.chatRoomViewModel changeRedpackStateWithRedpackId:redpackId state:status];
}

- (void)plvInteractGenericView:(PLVInteractGenericView *)interactView updateLotteryWidget:(NSDictionary *)dict {
    NSArray *dataArray = PLV_SafeArraryForDictKey(dict, @"dataArray");
    [self.pageMenuAreaView.chatVctrl updateLotteryWidgetViewInfo:dataArray];

    if ([PLVFdUtil checkArrayUseable:dataArray]) {
        [self notifyWillShowInteractView];
        [self.skinContainer.landscapeSkinView.topToolView.interactWidgetView updateLotteryWidgetInfo:dataArray.firstObject];
    } else {
        [self.skinContainer.landscapeSkinView.topToolView.interactWidgetView hideLotteryWidget];
    }
}

- (void)plvInteractGenericView:(PLVInteractGenericView *)interactView clickBigCardCommodityDetail:(PLVCommodityModel *)commodity {
    [self plvCommodityPushViewDidClickCommodityDetail:commodity];
}

- (void)plvInteractGenericView:(PLVInteractGenericView *)interactView clickBigCardCommodityDetailPopup:(PLVCommodityModel *)commodity {
    if (commodity && commodity.productId > 0) {
        NSString *productId = [NSString stringWithFormat:@"%ld", (long)commodity.productId];
        [self notifyWillShowInteractView];
        [self.commodityDetailPopupView showWithProductId:productId];
    }
}

- (void)plvInteractGenericView:(PLVInteractGenericView *)interactView clickBigCardCommodityExplained:(PLVCommodityModel *)commodity {
    [self jumpToCommodityExplainedViewController:commodity];
}

- (void)plvInteractGenericView:(PLVInteractGenericView *)interactView updateWelfareLotteryWidget:(NSDictionary *)dict {
    [self.pageMenuAreaView.chatVctrl updateWelfareLotteryWidgetInfo:dict];

    if ([PLVFdUtil checkDictionaryUseable:dict]) {
        [self notifyWillShowInteractView];
        [self.skinContainer.landscapeSkinView.topToolView.interactWidgetView updateWelfareLotteryWidgetInfo:dict];
    } else {
        [self.skinContainer.landscapeSkinView.topToolView.interactWidgetView hideWelfareLotteryWidget];
    }
}

- (void)plvInteractGenericView:(PLVInteractGenericView *)interactView welfareLotteryCommentSuccess:(NSDictionary *)dict {
//    NSString *comment = PLV_SafeStringForDictKey(dict, @"comment");
//    if ([PLVFdUtil checkStringUseable:comment]) {
//        [[PLVLWChatroomViewModel sharedViewModel] welfareLotteryCommentSuccess:comment];
//    }
}

#pragma mark PLVLWHomePageMenuViewDelegate

- (void)PLVLWHomePageMenuView_willShowInteractView:(PLVLWHomePageMenuView *)pageMenuAreaView {
    [self notifyWillShowInteractView];
}

- (void)PLVLWHomePageMenuView_openReward:(PLVLWHomePageMenuView *)pageMenuAreaView {
    [self notifyWillShowInteractView];
    [self.popoverView showRewardView];
}

- (void)PLVLWHomePageMenuView_loadRewardEnable:(BOOL)rewardEnable payWay:(NSString *)payWay rewardModelArray:(NSArray *)modelArray pointUnit:(NSString *)pointUnit {
    [self.popoverView setRewardViewData:payWay rewardModelArray:modelArray pointUnit:pointUnit];
}

- (void)PLVLWHomePageMenuView_openShoppingCart:(PLVLWHomePageMenuView *)pageMenuAreaView {
    if (self.buyVctrl) {
        self.buyVctrl = nil;
    }

    PLVLWBuyViewController *buyVctrl = [[PLVLWBuyViewController alloc] initWithRoomData:self.roomData];
    buyVctrl.delegate = self;
    buyVctrl.providesPresentationContextTransitionStyle = YES;
    buyVctrl.definesPresentationContext = YES;
    buyVctrl.modalPresentationStyle = UIModalPresentationOverCurrentContext;
    [self.liveRoomVC presentViewController:buyVctrl animated:YES completion:nil];

    self.buyVctrl = buyVctrl;
}

- (void)PLVLWHomePageMenuView_didClickCommodityDetail:(PLVCommodityModel *)commodity {
    [self plvCommodityPushViewDidClickCommodityDetail:commodity];
}

- (void)PLVLWHomePageMenuView_didClickCommodityExplained:(PLVCommodityModel *)commodity {
    [self jumpToCommodityExplainedViewController:commodity];
}

- (void)PLVLWLivePageMenuAreaView:(PLVLWHomePageMenuView *)pageMenuAreaView needOpenInteract:(NSDictionary *)dict {
    [self notifyWillShowInteractView];
    [self.popoverView.interactView openNewPushCardWithDict:dict];
}

- (void)PLVLWHomePageMenuView:(PLVLWHomePageMenuView *)pageMenuAreaView emitInteractEvent:(NSString *)event {
    [self notifyWillShowInteractView];
    [self.popoverView.interactView openInteractAppWithEventName:event];
}

- (void)plvLWClickProductInViewController:(PLVLWBuyViewController *)viewController commodityModel:(PLVCommodityModel *)commodity {
    [self plvCommodityPushViewDidClickCommodityDetail:commodity];
}

- (void)plvLWClickProductExplainedInViewController:(PLVLWBuyViewController *)viewController commodityModel:(PLVCommodityModel *)commodity {
    [self jumpToCommodityExplainedViewController:commodity];
}

/// 点击职位详情的回调
/// @param viewController 商品库页面控制器
/// @param data 商品详情数据
- (void)plvLWBuyViewController:(PLVLWBuyViewController *)viewController didShowJobDetail:(NSDictionary *)data {
    [self notifyWillShowInteractView];
    [self.popoverView.interactView openJobDetailWithData:data];
}

- (void)plvLWBuyViewController:(PLVLWBuyViewController *)viewController didShowProductDetail:(NSDictionary *)data {
    NSString *productId = PLV_SafeStringForDictKey(data, @"productId");
    if ([PLVFdUtil checkStringUseable:productId]) {
        [self notifyWillShowInteractView];
        [self.commodityDetailPopupView showWithProductId:productId];
    }
}

/// 关闭商品库弹窗页面的回调
- (void)plvLWCloseProductViewInViewController:(PLVLWBuyViewController *)viewController {
    [self.buyVctrl dismissViewControllerAnimated:YES completion:^{}];
}

- (void)PLVLWHomePageMenuViewWannaShowWelfareLottery:(PLVLWHomePageMenuView *)pageMenuAreaView {
    [self notifyWillShowInteractView];
    [self.popoverView.interactView openWelfareLottery];
}

- (void)PLVLWHomePageMenuView_openMore:(PLVLWHomePageMenuView *)pageMenuAreaView {
    if (self.delegate && [self.delegate respondsToSelector:@selector(plvLWHomeView_openMore:)]) {
        [self.delegate plvLWHomeView_openMore:self];
    }
}

- (NSTimeInterval)plvLWHomePageMenuViewGetPlayerCurrentTime:(PLVLWHomePageMenuView *)pageMenuAreaView {
    if (self.delegate && [self.delegate respondsToSelector:@selector(plvLWHomeView_getPlayerCurrentTime:)]) {
        return [self.delegate plvLWHomeView_getPlayerCurrentTime:self];
    }
    return 0;
}

- (void)plvLWHomePageMenuView:(PLVLWHomePageMenuView *)pageMenuAreaView seekTime:(NSTimeInterval)time {
    if (self.delegate && [self.delegate respondsToSelector:@selector(plvLWHomeView:seekToTime:)]) {
        [self.delegate plvLWHomeView:self seekToTime:time];
    }
}

- (void)PLVLWHomePageMenuView_openPlayback:(PLVLWHomePageMenuView *)pageMenuAreaView {
    if (!self.roomDataManager.roomData.playbackListEnable) {
        return;
    }

    PLVLWPlaybackSheetView *sheetView = [[PLVLWPlaybackSheetView alloc] initWithSheetHeight:490 roomDataManager:self.roomDataManager];
    [sheetView showInView:self];
}

- (void)PLVLWHomePageMenuView_didTapBulletin:(PLVLWHomePageMenuView *)pageMenuAreaView {
    if (self.delegate && [self.delegate respondsToSelector:@selector(plvLWHomeView_didTapBulletin:)]) {
        [self.delegate plvLWHomeView_didTapBulletin:self];
    }
}

- (void)PLVLWHomePageMenuView_receiveSpeakTopMessageChatModel:(PLVChatModel *)model showPinMsgView:(BOOL)show {
    if (show) {
        [self notifyWillShowInteractView];
    }
    [self showPinMessagePopupView:show message:(PLVSpeakTopMessage *)model.message];
}

- (void)PLVLWHomePageMenuView_receivePlaybackDanmu:(NSString *)content {
    if (self.delegate && [self.delegate respondsToSelector:@selector(plvLWHomeView:receivePlaybackDanmu:)]) {
        [self.delegate plvLWHomeView:self receivePlaybackDanmu:content];
    }
}

- (void)PLVLWHomePageMenuView_requestJoinLinkMic:(PLVLWHomePageMenuView *)pageMenuAreaView {
    // 通过 delegate 传递到 PLVLWRoomView
    if (self.delegate && [self.delegate respondsToSelector:@selector(plvLWHomeView_requestJoinLinkMic:)]) {
        [self.delegate plvLWHomeView_requestJoinLinkMic:self];
    }
}

- (void)PLVLWHomePageMenuView_cancelRequestJoinLinkMic:(PLVLWHomePageMenuView *)pageMenuAreaView {
    // 通过 delegate 传递到 PLVLWRoomView
    if (self.delegate && [self.delegate respondsToSelector:@selector(plvLWHomeView_cancelRequestJoinLinkMic:)]) {
        [self.delegate plvLWHomeView_cancelRequestJoinLinkMic:self];
    }
}

- (void)PLVLWHomePageMenuView_requestShowLinkMicControlView:(PLVLWHomePageMenuView *)pageMenuAreaView {
    // 已连麦时点击连麦按钮，通过 delegate 传递到 PLVLWRoomView 显示底部连麦控制
    if (self.delegate && [self.delegate respondsToSelector:@selector(plvLWHomeView_requestShowLinkMicControlView:)]) {
        [self.delegate plvLWHomeView_requestShowLinkMicControlView:self];
    }
}

- (void)plvLWLivePageMenuAreaViewWannaShowOnlineListRule:(PLVLWHomePageMenuView *)pageMenuAreaView {
    [self.onlineListRuleSheetView showInView:self];
}

- (void)plvLWLivePageMenuAreaViewNeedUpdateOnlineList:(PLVLWHomePageMenuView *)pageMenuAreaView {
    [self.chatRoomViewModel updateOnlineList];
}

- (void)plvLWLivePageMenuAreaView:(PLVLWHomePageMenuView *)pageMenuAreaView didJumpToOtherChannel:(NSString *)channelId isPlayback:(BOOL)isPlayback {
    // TODO: 跳转
}

- (void)updateLinkMicButtonStatus:(PLVLinkMicStatus)linkMicStatus {
    if (self.pageMenuAreaView && self.pageMenuAreaView.chatVctrl) {
        [self.pageMenuAreaView.chatVctrl updateLinkMicButtonStatus:linkMicStatus];
    }
    // 同步横屏底部工具栏连麦按钮状态
    [self.skinContainer.landscapeSkinView updateLinkMicButtonStatus:linkMicStatus];
}

#pragma mark - PLVRoomDataManagerProtocol

- (void)roomDataManager_didLikeCountChanged:(NSUInteger)likeCount {
    [self.skinContainer.landscapeSkinView updateLikeCount:likeCount];
}

- (void)roomDataManager_didMenuInfoChanged:(PLVLiveVideoChannelMenuInfo *)menuInfo {
    // 更新讲师信息
    PLVLWAnchorInfoModel *anchorModel = [[PLVLWAnchorInfoModel alloc] init];
    anchorModel.avatarUrl = menuInfo.coverImage;
    anchorModel.anchorName = menuInfo.publisher;
    anchorModel.viewCount = menuInfo.pageView.integerValue;
    [self.anchorInfoAreaView freshUIWithData:anchorModel];
    [self updateBottomToolBarVisibilityWithMenuInfo:menuInfo];
}

- (void)roomDataManager_didOnlineCountChanged:(NSUInteger)onlineCount {
    PLVChannelVideoType videoType = self.roomDataManager.roomData.videoType;
    if ((videoType == PLVChannelVideoType_Live && self.playTimesLabelUseNewStrategy_live) ||
        (videoType == PLVChannelVideoType_Playback && self.playTimesLabelUseNewStrategy_playback)) {
        PLVLWAnchorInfoModel *anchorModel = [[PLVLWAnchorInfoModel alloc] init];
        anchorModel.avatarUrl = self.roomData.menuInfo.coverImage;
        anchorModel.anchorName = self.roomData.menuInfo.publisher;
        anchorModel.viewCount = onlineCount;
        [self.anchorInfoAreaView freshUIWithData:anchorModel];
    }
}

- (void)roomDataManager_didWatchCountChanged:(NSUInteger)watchCount {
    PLVChannelVideoType videoType = self.roomDataManager.roomData.videoType;
    if ((videoType == PLVChannelVideoType_Live && !self.playTimesLabelUseNewStrategy_live) ||
        (videoType == PLVChannelVideoType_Playback && !self.playTimesLabelUseNewStrategy_playback)) {
        PLVLWAnchorInfoModel *anchorModel = [[PLVLWAnchorInfoModel alloc] init];
        anchorModel.avatarUrl = self.roomData.menuInfo.coverImage;
        anchorModel.anchorName = self.roomData.menuInfo.publisher;
        anchorModel.viewCount = watchCount;
        [self.anchorInfoAreaView freshUIWithData:anchorModel];
    }
}

- (PLVLWMediaPipSet *)pipPopSet{
    if (!_pipPopSet){
        CGFloat viewH = 226;
        _pipPopSet = [[PLVLWMediaPipSet alloc] initWithSheetHeight:viewH];
        [_pipPopSet setSheetCornerRadius:8.0];

        __weak typeof(self) weakSelf = self;
        _pipPopSet.exitRoomSwitchChanged = ^(BOOL on) {
            weakSelf.roomDataManager.roomData.disableStartPipWhenExitLiveRoom = !on;
            BOOL canBack = weakSelf.roomDataManager.roomData.canAutoStartPictureInPicture;
            BOOL can = canBack;
            [PLVLivePictureInPictureManager sharedInstance].canAutoStartPictureInPicture = can;
            __strong typeof(weakSelf) strongSelf = weakSelf;
            if (strongSelf.delegate &&
                [strongSelf.delegate respondsToSelector:@selector(plvLWHomeView:updateCanAutoStartPictureInPicture:)]) {
                [strongSelf.delegate plvLWHomeView:strongSelf updateCanAutoStartPictureInPicture:can];
            }
        };
        _pipPopSet.enterBackSwitchChanged = ^(BOOL on) {
            weakSelf.roomDataManager.roomData.disableStartPipWhenEnterBackground = !on;
            BOOL canBack = weakSelf.roomDataManager.roomData.canAutoStartPictureInPicture;
            BOOL can = canBack;
            [PLVLivePictureInPictureManager sharedInstance].canAutoStartPictureInPicture = can;
            __strong typeof(weakSelf) strongSelf = weakSelf;
            if (strongSelf.delegate &&
                [strongSelf.delegate respondsToSelector:@selector(plvLWHomeView:updateCanAutoStartPictureInPicture:)]) {
                [strongSelf.delegate plvLWHomeView:strongSelf updateCanAutoStartPictureInPicture:can];
            }
        };
    }
    return _pipPopSet;
}

- (void)openPipSetting {
    self.pipPopSet.exitRoomState = !self.roomDataManager.roomData.disableStartPipWhenExitLiveRoom;
    self.pipPopSet.enterBackState = !self.roomDataManager.roomData.disableStartPipWhenEnterBackground;
    [self.pipPopSet showInView:self];
}

#pragma mark  PLVLWCommodityPushViewDelegate

- (void)plvCommodityPushViewDidClickCommodityDetail:(PLVCommodityModel *)commodity {
    [self.pageMenuAreaView sendProductClickedEvent:commodity];
    if ([commodity.buyType isEqualToString:@"inner"]) { /// 直接购买
    } else if ([commodity.buyType isEqualToString:@"link"]) { /// 外链购买
        if (![PLVFdUtil checkStringUseable:commodity.formattedLink]) {
            return;
        }

        self.commodityURL = [NSURL URLWithString:commodity.formattedLink];
        // TODO: 补齐画中画逻辑
//        if (self.videoType == PLVChannelVideoType_Live) { /// 直播场景需要开启画中画播放
//            if (self.mediaAreaView.channelInLive &&
//                !self.linkMicAreaView.inLinkMic &&
//                [[PLVLivePictureInPictureManager sharedInstance] checkPictureInPictureSupported] &&
//                !self.roomDataManager.roomData.captureScreenProtect &&
//                !self.roomDataManager.roomData.systemScreenShotProtect) {
//                [self.mediaAreaView startPictureInPicture];
//            } else {
//                [self jumpToCommodityDetailViewController];
//            }
//        } else if (self.videoType == PLVChannelVideoType_Playback) { /// 回放场景不支持画中画
//            [self jumpToCommodityDetailViewController];
//        }
        [self jumpToCommodityDetailViewController];
    }
}

- (void)plvCommodityPushViewDidShowJobDetail:(NSDictionary *)data {
    [self notifyWillShowInteractView];
    [self.popoverView.interactView openJobDetailWithData:data];
}

#pragma mark - PLVLWCommodityPushViewDelegate

- (void)PLVLWCommodityPushViewDidClickCommodityDetail:(PLVCommodityModel *)commodity {
    // 发送商品点击事件
    [self sendProductClickedEvent:commodity];
    // 处理商品点击
    [self plvCommodityPushViewDidClickCommodityDetail:commodity];
}

- (void)PLVLWCommodityPushViewDidShowJobDetail:(NSDictionary *)data {
    [self plvCommodityPushViewDidShowJobDetail:data];
}

- (void)PLVLWCommodityPushViewDidShow:(BOOL)show {
    if (show) {
        [self notifyWillShowInteractView];
    }
}

- (void)PLVLWCommodityPushViewDidClickExplained:(PLVCommodityModel *)commodity {
    [self jumpToCommodityExplainedViewController:commodity];
}

#pragma mark - PLVCommodityExplainedViewControllerDelegate

- (void)PLVCommodityExplainedViewControllerAfterTheBack {
    if (self.delegate && [self.delegate respondsToSelector:@selector(plvLWHomeView:setPlayerMuted:)]) {
        [self.delegate plvLWHomeView:self setPlayerMuted:NO];
    }
    if (self.delegate && [self.delegate respondsToSelector:@selector(plvLWHomeViewStopPictureInPicture:)]) {
        [self.delegate plvLWHomeViewStopPictureInPicture:self];
    }
}

#pragma mark - PLVCommodityDetailPopupViewDelegate

- (void)plvCommodityDetailPopupView:(PLVCommodityDetailPopupView *)popupView didClickProductButton:(PLVCommodityModel *)commodity {
    [self plvCommodityPushViewDidClickCommodityDetail:commodity];
}

#pragma mark - PLVLWHomeSkinContainerDelegate

// 播放控制
- (void)plvLWHomeSkinContainer:(PLVLWHomeSkinContainer *)container playButtonClicked:(UIButton *)playButton isPlaying:(BOOL)isPlaying {
    if (self.delegate && [self.delegate respondsToSelector:@selector(plvLWHomeView:playButtonClicked:)]) {
        [self.delegate plvLWHomeView:self playButtonClicked:isPlaying];
    }
}

- (void)plvLWHomeSkinContainer:(PLVLWHomeSkinContainer *)container playRateButtonClicked:(UIButton *)playRateButton {
    if (self.delegate && [self.delegate respondsToSelector:@selector(plvLWHomeView_openPlayRate:)]) {
        [self.delegate plvLWHomeView_openPlayRate:self];
    }
}

- (void)plvLWHomeSkinContainer:(PLVLWHomeSkinContainer *)container qualityButtonClicked:(UIButton *)qualityButton {
    if (self.delegate && [self.delegate respondsToSelector:@selector(plvLWHomeView_openQuality:qualityTitle:)]) {
        NSString *qualityTitle = [qualityButton titleForState:UIControlStateNormal] ?: @"";
        [self.delegate plvLWHomeView_openQuality:self qualityTitle:qualityTitle];
    }
}

- (void)plvLWHomeSkinContainer:(PLVLWHomeSkinContainer *)container switchVideoMode:(BOOL)isVideoMode {
    if (self.delegate && [self.delegate respondsToSelector:@selector(plvLWHomeView:switchVideoMode:)]) {
        [self.delegate plvLWHomeView:self switchVideoMode:isVideoMode];
    }
}

// 弹幕控制
- (void)plvLWHomeSkinContainer:(PLVLWHomeSkinContainer *)container danmuButtonClicked:(UIButton *)danmuButton isOpen:(BOOL)isOpen {
    if (self.delegate && [self.delegate respondsToSelector:@selector(plvLWHomeView:switchDanmuStatus:)]) {
        [self.delegate plvLWHomeView:self switchDanmuStatus:isOpen];
    }
}

- (void)plvLWHomeSkinContainer:(PLVLWHomeSkinContainer *)container danmuSettingButtonClicked:(UIButton *)danmuSettingButton {
    // [container.danmuSettingView showDanmuSettingViewOnSuperview:container];
}

- (void)plvLWHomeSkinContainer:(PLVLWHomeSkinContainer *)container sendDanmuMessage:(NSString *)message {
    [self.chatRoomViewModel sendSpeakMessage:message];
}

// 互动功能
- (void)plvLWHomeSkinContainer:(PLVLWHomeSkinContainer *)container emojiButtonClicked:(UIButton *)emojiButton {
    // [container.keyboardToolView addTextViewToParentView:container];
    // [container.keyboardToolView popBoardWithNeedShowEmoji:YES];
}

- (void)plvLWHomeSkinContainer:(PLVLWHomeSkinContainer *)container callButtonClicked:(UIButton *)callButton {
    // 与竖屏底部连麦按钮一致：已连麦则显示连麦控制，否则由聊天室处理（申请/弹窗）
    if (self.pageMenuAreaView.chatVctrl && [self.pageMenuAreaView.chatVctrl respondsToSelector:@selector(handleLinkMicButtonTappedFromLandscape)]) {
        [self.pageMenuAreaView.chatVctrl handleLinkMicButtonTappedFromLandscape];
    } else if (self.delegate && [self.delegate respondsToSelector:@selector(plvLWHomeView_requestShowLinkMicControlView:)]) {
        [self.delegate plvLWHomeView_requestShowLinkMicControlView:self];
    }
}

/// 点击打赏按钮
- (void)plvLWHomeSkinContainer:(PLVLWHomeSkinContainer *)container rewardButtonClicked:(UIButton *)rewardButton {
    [self notifyWillShowInteractView];
    [self.popoverView showRewardView];
}

- (void)plvLWHomeSkinContainer:(PLVLWHomeSkinContainer *)container likeButtonClicked:(UIView *)likeButton {
    if (self.chatRoomViewModel) {
        [self.chatRoomViewModel sendLike];
    }
}

// 其他功能
- (void)plvLWHomeSkinContainer:(PLVLWHomeSkinContainer *)container moreButtonClicked:(UIButton *)moreButton {
//    [self showMoreView];
    if (self.delegate && [self.delegate respondsToSelector:@selector(plvLWHomeView_openMore:)]) {
        [self.delegate plvLWHomeView_openMore:self];
    }
}

- (void)plvLWHomeSkinContainer:(PLVLWHomeSkinContainer *)container bulletinButtonClicked:(UIButton *)bulletinButton {
    // TODO: 显示公告面板
}

- (void)plvLWHomeSkinContainer:(PLVLWHomeSkinContainer *)container shopButtonClicked:(UIButton *)shopButton {
    if (self.buyVctrl) {
        self.buyVctrl = nil;
    }

    PLVLWBuyViewController *buyVctrl = [[PLVLWBuyViewController alloc] initWithRoomData:self.roomData];
    buyVctrl.delegate = self;
    buyVctrl.providesPresentationContextTransitionStyle = YES;
    buyVctrl.definesPresentationContext = YES;
    buyVctrl.modalPresentationStyle = UIModalPresentationOverCurrentContext;
    [self.liveRoomVC presentViewController:buyVctrl animated:YES completion:nil];

    self.buyVctrl = buyVctrl;
}

- (void)plvLWHomeSkinContainer:(PLVLWHomeSkinContainer *)container refreshButtonClicked:(UIButton *)refreshButton {
    // 刷新按钮点击，调用播放器刷新方法
    if (self.delegate && [self.delegate respondsToSelector:@selector(plvLWHomeView:refreshButtonClicked:)]) {
        [self.delegate plvLWHomeView:self refreshButtonClicked:refreshButton];
    }
}

- (void)plvLWHomeSkinContainer:(PLVLWHomeSkinContainer *)container seekToTime:(NSTimeInterval)time {
    if (self.delegate && [self.delegate respondsToSelector:@selector(plvLWHomeView:seekToTime:)]) {
        [self.delegate plvLWHomeView:self seekToTime:time];
    }
}

- (void)plvLWHomeSkinContainer:(PLVLWHomeSkinContainer *)container didChangePageWithType:(PLVChangePPTPageType)type {
    if (self.delegate && [self.delegate respondsToSelector:@selector(plvLWHomeView:didChangePageWithType:)]) {
        [self.delegate plvLWHomeView:self didChangePageWithType:type];
    }
}

#pragma mark - Public Methods

- (void)updateVideoSize:(CGSize)videoSize {
    [self.skinContainer updateVideoSize:videoSize];
    // 视频实际尺寸到达后，用真实宽高比更新方向判断
    if (videoSize.width > 0 && videoSize.height > 0) {
        BOOL newIsVerticalVideo = (videoSize.height > videoSize.width);
        if (newIsVerticalVideo != self.isVerticalVideo) {
            self.isVerticalVideo = newIsVerticalVideo;
            [self setNeedsLayout];
        }
    }
}

- (void)setupDocumentPageNumber:(NSUInteger)pageNumber totalPage:(NSUInteger)totalPage maxNextNumber:(NSUInteger)maxNextNumber {
    [self.skinContainer setupDocumentPageNumber:pageNumber totalPage:totalPage maxNextNumber:maxNextNumber];
}

- (void)setupMainSpeakerPPTOnMain:(BOOL)mainSpeakerPPTOnMain {
    [self.skinContainer setupMainSpeakerPPTOnMain:mainSpeakerPPTOnMain];
}

- (void)updateAdvertPlaying:(BOOL)advertPlaying {
    [self.skinContainer updateAdvertPlaying:advertPlaying];
}

- (void)updatePlayerPlayingState:(BOOL)isPlaying {
    [self.skinContainer updatePlayState:isPlaying];
}

- (void)updatePlaybackProgress:(CGFloat)downloadProgress
                playedProgress:(CGFloat)playedProgress
                      duration:(NSTimeInterval)duration
                currentTimeStr:(NSString *)currentTimeStr
                   durationStr:(NSString *)durationStr {
    [self.skinContainer updatePlaybackProgress:downloadProgress
                                playedProgress:playedProgress
                                      duration:duration
                                currentTimeStr:currentTimeStr
                                   durationStr:durationStr];
    [self.pageMenuAreaView updatePlaybackDuration:duration];
}

- (void)updatePlaybackVideoInfo {
    [self.pageMenuAreaView playbackVideoInfoDidUpdated];
}

- (void)playbackTimeChanged {
    [self.pageMenuAreaView playbackTimeChanged];
}

- (void)showPinMessagePopupView:(BOOL)show message:(PLVSpeakTopMessage *)message {
    [self.pinMsgPopupView updatePopupViewWithMessage:show ? message : nil];
}

@end
