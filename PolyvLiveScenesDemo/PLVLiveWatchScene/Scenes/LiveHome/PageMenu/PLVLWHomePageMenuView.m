//
//  PLVLWHomePageMenuView.m
//  PolyvLiveScenesDemo
//
//  Created by polyv on 2024/12/18.
//  Copyright © 2024 PLV. All rights reserved.
//

#import "PLVLWHomePageMenuView.h"
#import "PLVLWPageController.h"
#import "PLVLWQuizViewController.h"
#import "PLVLWTuwenViewController.h"
#import "PLVLWTextViewController.h"
#import "PLVLWQAViewController.h"
#import "PLVLWIframeViewController.h"
#import "PLVLWPlaybackListViewController.h"
#import "PLVLWSectionViewController.h"
#import "PLVLWBuyViewController.h"
#import "PLVLWNoNetworkDescViewController.h"
#import "PLVLWOnlineListViewController.h"
#import "PLVRoomDataManager.h"
#import "PLVMultiLanguageManager.h"
#import "PLVLWChatroomPlaybackViewModel.h"
#import "PLVLWChatroomViewModel.h"
#import "PLVLWMultiMeetingViewController.h"
#import "PLVActionSheet.h"
#import "PLVLWUtils.h"
#import "PLVImagePickerViewController.h"
#import <PLVLiveScenesSDK/PLVLiveVideoChannelMenuInfo.h>

PLVLWHomePageMenuType PLVLWHomePageMenuTypeWithMenuTypeString(NSString *menuString) {
    if (!menuString || ![menuString isKindOfClass:[NSString class]] || menuString.length == 0) {
        return PLVLWHomePageMenuTypeUnknown;
    }

    if ([menuString isEqualToString:@"desc"]) {
        return PLVLWHomePageMenuTypeDesc;
    } else if ([menuString isEqualToString:@"chat"]) {
        return PLVLWHomePageMenuTypeChat;
    } else if ([menuString isEqualToString:@"quiz"]) {
        return PLVLWHomePageMenuTypeQuiz;
    } else if ([menuString isEqualToString:@"tuwen"]) {
        return PLVLWHomePageMenuTypeTuwen;
    } else if ([menuString isEqualToString:@"text"]) {
        return PLVLWHomePageMenuTypeText;
    } else if ([menuString isEqualToString:@"qa"]) {
        return PLVLWHomePageMenuTypeQA;
    } else if ([menuString isEqualToString:@"iframe"]) {
        return PLVLWHomePageMenuTypeIframe;
    } else if ([menuString isEqualToString:@"buy"]) {
        return PLVLWHomePageMenuTypeBuy;
    } else if ([menuString isEqualToString:@"members"]) {
        return PLVLWHomePageMenuTypeMembers;
    }
    return PLVLWHomePageMenuTypeUnknown;
}

@interface PLVLWHomePageMenuView ()<
UINavigationControllerDelegate,
UIImagePickerControllerDelegate,
PLVLWTuwenDelegate,
PLVLWBuyViewControllerDelegate,
PLVLWSectionViewControllerDelegate,
PLVLWChatViewControllerDelegate,
PLVLWOnlineListViewControllerDelegate,
PLVRoomDataManagerProtocol
>

@property (nonatomic, strong) PLVLWPageController *pageController;
/// 直播介绍页，直播状态更改时需改变其 UI 文本
@property (nonatomic, strong) PLVLWDescViewController *descVctrl;
/// 无网络播放离线缓存视频时的直播介绍页
@property (nonatomic, strong) PLVLWNoNetworkDescViewController *noNetworkDescVctrl;
/// 回放列表
@property (nonatomic, strong) PLVLWPlaybackListViewController *playbackListVctrl;
/// 章节列表页
@property (nonatomic, strong) PLVLWSectionViewController *sectionVctrl;
/// 图文直播页
@property (nonatomic, strong) PLVLWTuwenViewController *tuwenVctrl;
/// 问答直播页
@property (nonatomic ,strong) PLVLWQAViewController *qaVctrl;
/// 成员列表页
@property (nonatomic, strong) PLVLWOnlineListViewController *onlineListVctrl;

/// 根控制器
@property (nonatomic, weak) UIViewController *liveRoom;

@property (nonatomic, assign) BOOL showCommodityMenu;

#pragma mark 业务数据
@property (nonatomic, weak) PLVRoomDataManager *roomDataManager;
@property (nonatomic, weak) PLVLWChatroomViewModel *chatRoomViewModel;
/// 回放数据
@property (nonatomic, weak) PLVLWChatroomPlaybackViewModel *playbackViewModel;

#pragma mark UI
@property (nonatomic, assign) BOOL isPortraitMode; // YES  竖屏模版

@end

@implementation PLVLWHomePageMenuView

#pragma mark - Life Cycle

- (void)layoutSubviews {
    [super layoutSubviews];
    self.pageController.view.frame = self.bounds;
    // 保持既有逻辑：不因修复横屏皮肤而影响竖屏皮肤布局
    if (self.isPortraitMode) {
        self.chatVctrl.view.frame = self.bounds;
    } else {
        // 横屏皮肤模式下，chatVctrl 可能作为 pageController 的一个子控制器存在
    }
}

- (void)setupUI{
    self.backgroundColor = [UIColor clearColor];

    if (self.isPortraitMode){
        // 无菜单栏布局
        [self updatePortraitChatViewVisibilityWithMenuInfo:self.roomDataManager.roomData.menuInfo];
//            [self.chatVctrl updatePlaybackViewModel:self.playbackViewModel];
    }
    else{
        // 菜单栏布局
        self.pageController = [[PLVLWPageController alloc] initWithRoomData:self.roomDataManager.roomData];
        [self addSubview:self.pageController.view];

        PLVLWChatViewController *chatVctrl = [[PLVLWChatViewController alloc] initWithRoomDataManager:self.roomDataManager chatRoomViewModel:self.chatRoomViewModel isPortraitMode:self.isPortraitMode];
        chatVctrl.delegate = self;
        self.chatVctrl = chatVctrl;
        [chatVctrl view];// 强制加载 view，触发 viewDidLoad

        PLVRoomData * roomData = self.roomDataManager.roomData;
        if (roomData.menuInfo || roomData.noNetWorkOfflineIntroductionEnabled) {
            [self roomDataManager_didMenuInfoChanged:roomData.menuInfo];
        }
    }
}

#pragma mark - Public Method

- (instancetype)initWithLiveRoom:(UIViewController *)liveRoom roomDataManager:(nonnull PLVRoomDataManager *)roomDataManager chatRoomManager:(nonnull PLVLWChatroomViewModel *)chatRoomViewModel isPortraitMode:(BOOL)isPortraitMode{
    self = [super init];
    if (self) {
        self.roomDataManager = roomDataManager;
        self.chatRoomViewModel = chatRoomViewModel;
        self.isPortraitMode = isPortraitMode;

        [self.roomDataManager addDelegate:self delegateQueue:dispatch_get_main_queue()];
        self.liveRoom = liveRoom;

        [self setupUI];
    }
    return self;
}

- (void)updateLiveStatus:(PLVLWLiveStatus)liveStatus {
    if (self.descVctrl) {
        [self.descVctrl updateLiveStatus:liveStatus];
    }
    if (self.tuwenVctrl) {
        [self.tuwenVctrl updateLiveStatusIsLive:(liveStatus == PLVLWLiveStatusLiving || liveStatus == PLVLWLiveStatusStop)];
    }
}

- (void)updateLiveUserInfo {
    if (self.tuwenVctrl) {
        [self.tuwenVctrl updateUserInfo];
    }
}

- (void)updateQAUserInfo {
    if (self.qaVctrl) {
        [self.qaVctrl updateUserInfo];
    }
}

- (void)updatePlaybackViewModel:(PLVLWChatroomPlaybackViewModel *)playbackViewModel {
    self.playbackViewModel = playbackViewModel;
//    [self.chatVctrl updatePlaybackViewModel:self.playbackViewModel];
}

- (void)startCardPush:(BOOL)start cardPushInfo:(NSDictionary *)dict callback:(void (^)(BOOL show))callback {
//    [self.chatVctrl startCardPush:start cardPushInfo:dict callback:callback];
}

- (void)updateSectionMenuTab {
    NSMutableArray *titleArray = [NSMutableArray arrayWithArray:self.pageController.titles];
    NSMutableArray *controllers = [NSMutableArray arrayWithArray:self.pageController.controllers];
    PLVRoomData *roomData = self.roomDataManager.roomData;
    if (roomData.sectionEnable) {
        if (![controllers containsObject:self.sectionVctrl]) {
            PLVLWSectionViewController *vctrl = [[PLVLWSectionViewController alloc] initWithRoomDataManager:self.roomDataManager];
            self.sectionVctrl = vctrl;
            self.sectionVctrl.delegate = self;
            [titleArray addObject:PLVLocalizedString(@"章节")];
            [controllers addObject:vctrl];
        }
        if (!roomData.sectionList) {
            [self.sectionVctrl requestData];
        }
    } else {
        if ([controllers containsObject:self.sectionVctrl]) {
            [titleArray removeObject:PLVLocalizedString(@"章节")];
            [controllers removeObject:self.sectionVctrl];
            self.sectionVctrl = nil;
        }
    }

    [self.pageController setTitles:titleArray.copy controllers:controllers.copy];
}

- (void)updatePlaybackListMenuTab {
    NSMutableArray *titleArray = [NSMutableArray arrayWithArray:self.pageController.titles];
    NSMutableArray *controllers = [NSMutableArray arrayWithArray:self.pageController.controllers];
    PLVRoomData *roomData = self.roomDataManager.roomData;
    if (roomData.playbackListEnable) {
        if (![controllers containsObject:self.playbackListVctrl]) {
            PLVLWPlaybackListViewController *vctrl = [[PLVLWPlaybackListViewController alloc] initWithRoomDataManager:self.roomDataManager];
            self.playbackListVctrl = vctrl;
            [titleArray addObject:PLVLocalizedString(@"往期")];
            [controllers addObject:vctrl];
        }
        if (!roomData.playbackList) {
            [self.sectionVctrl requestData];
        }
    } else {
        if ([controllers containsObject:self.sectionVctrl]) {
            [titleArray removeObject:PLVLocalizedString(@"章节")];
            [controllers removeObject:self.sectionVctrl];
            self.sectionVctrl = nil;
        }
    }

    [self.pageController setTitles:titleArray.copy controllers:controllers.copy];
}

- (void)updateOnlineList:(NSArray<PLVChatUser *> *)list total:(NSInteger)total {
    [self.onlineListVctrl updateOnlineList:list];
}

- (void)displayProductPageToExternalView:(UIView *)externalView {
//    if (self.productVctrl) {
//        if (!self.productVctrl.isViewLoaded) {
//            [self.productVctrl viewDidLoad];
//        }
//        [self displaySubview:self.productVctrl.contentBackgroudView toSuperview:externalView];
//        [self.productVctrl showInLandscape];
//
//        // 保证商品库视图 低于PopoverView视图之下
//        for (UIView *subview in externalView.subviews) {
//            if ([subview isKindOfClass:NSClassFromString(@"PLVPopoverView")]) {
//                [externalView insertSubview:self.productVctrl.contentBackgroudView belowSubview:subview];
//                return;
//            }
//        }
//    }
}

- (void)rollbackProductPageContentView {
//    [self.productVctrl rollbackProductPageContentView];
}

- (void)leaveLiveRoom {
    if (self.chatVctrl) {
        [self.chatVctrl leaveLiveRoom];
    }
}

- (BOOL)showCommodityMenu {
    PLVLiveVideoChannelMenuInfo *channelMenuInfo = self.roomDataManager.roomData.menuInfo;
    if (![PLVFdUtil checkArrayUseable:channelMenuInfo.channelMenus]) {
        return NO;
    }

    __block BOOL commodityMenu = NO;
    [channelMenuInfo.channelMenus enumerateObjectsUsingBlock:^(PLVLiveVideoChannelMenu * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        PLVLWHomePageMenuType menuType = PLVLWHomePageMenuTypeWithMenuTypeString(obj.menuType);
        if (menuType == PLVLWHomePageMenuTypeBuy) {
            commodityMenu = obj.displayEnabled;
            *stop = YES;
        }
    }];

    return commodityMenu;
}

- (void)sendProductClickedEvent:(PLVCommodityModel *)model {
    [self.chatVctrl sendProductClickedEvent:model];
}

#pragma mark - Private Method

- (PLVLWChatViewController *)createChatViewController {
    PLVLWChatViewController *vctrl = [[PLVLWChatViewController alloc] initWithRoomDataManager:self.roomDataManager chatRoomViewModel:self.chatRoomViewModel isPortraitMode:self.isPortraitMode];
    vctrl.delegate = self;
    return vctrl;
}

- (BOOL)chatMenuDisplayEnabledWithMenuInfo:(PLVLiveVideoChannelMenuInfo *)menuInfo {
    if (!menuInfo || ![PLVFdUtil checkArrayUseable:menuInfo.channelMenus]) {
        return YES;
    }

    for (PLVLiveVideoChannelMenu *menu in menuInfo.channelMenus) {
        if (![menu isKindOfClass:[PLVLiveVideoChannelMenu class]]) {
            continue;
        }
        if (PLVLWHomePageMenuTypeWithMenuTypeString(menu.menuType) == PLVLWHomePageMenuTypeChat) {
            return menu.displayEnabled;
        }
    }
    return NO;
}

- (void)updatePortraitChatViewVisibilityWithMenuInfo:(PLVLiveVideoChannelMenuInfo *)menuInfo {
    if (!self.isPortraitMode) {
        return;
    }

    BOOL chatMenuDisplayEnabled = [self chatMenuDisplayEnabledWithMenuInfo:menuInfo];
    if (!self.chatVctrl) {
        self.chatVctrl = [self createChatViewController];
        [self addSubview:self.chatVctrl.view];
    } else if (self.chatVctrl.view.superview != self) {
        [self addSubview:self.chatVctrl.view];
    }

    self.chatVctrl.view.hidden = !chatMenuDisplayEnabled;
    [self setNeedsLayout];
}

- (void)updateChannelMenuInfo {
    PLVLiveVideoChannelMenuInfo *channelMenuInfo = self.roomDataManager.roomData.menuInfo;
    if (self.isPortraitMode) {
        [self updatePortraitChatViewVisibilityWithMenuInfo:channelMenuInfo];
        return;
    }

    NSMutableArray *titleArray = [[NSMutableArray alloc] init];
    NSMutableArray *ctrlArray = [[NSMutableArray alloc] init];

    if (self.roomDataManager.roomData.noNetWorkOfflineIntroductionEnabled) {
        // 即没有网络，又播放离线缓存视频的情况，展示无网络直播介绍
        PLVLWNoNetworkDescViewController *vctrl = [[PLVLWNoNetworkDescViewController alloc] init];
        self.noNetworkDescVctrl = vctrl;
        [titleArray addObject:PLVLocalizedString(@"直播介绍")];
        [ctrlArray addObject:vctrl];
    }
    else {
        if (channelMenuInfo.channelMenus == nil ||
            ![channelMenuInfo.channelMenus isKindOfClass:[NSArray class]] ||
            [channelMenuInfo.channelMenus count] == 0 ) {
            return;
        }

        NSInteger menuCount = channelMenuInfo.channelMenus.count;

        for (int i = 0; i < menuCount; i++) {
            PLVLiveVideoChannelMenu *menu = channelMenuInfo.channelMenus[i];
            if (!menu.displayEnabled) {
                continue;
            }
            UIViewController *vctrl = [self controllerWithMenu:menu];
            if (!vctrl) {
                continue;
            }
            [titleArray addObject:PLVLocalizedString(menu.name)];
            [ctrlArray addObject:vctrl];
        }

        if (self.roomDataManager.roomData.menuInfo.portraitOnlineListEnabled && self.roomDataManager.roomData.videoType == PLVChannelVideoType_Live &&!self.onlineListVctrl) {
            PLVLWOnlineListViewController *vctrl = [[PLVLWOnlineListViewController alloc] init];
            self.onlineListVctrl = vctrl;
            self.onlineListVctrl.delegate = self;
            [titleArray addObject:PLVLocalizedString(@"成员")];
            [ctrlArray addObject:vctrl];
        }
    }

    if (self.roomDataManager.roomData.menuInfo.multiMeetingEnabled) {
//        PLVLWMultiMeetingViewController *vctrl = [[PLVLWMultiMeetingViewController alloc] initWithRoomData:self.roomDataManager.roomData];
//        [titleArray addObject:PLVLocalizedString(@"多会场")];
//        [ctrlArray addObject:vctrl];
    }

    [self.pageController setTitles:[titleArray copy] controllers:[ctrlArray copy]];
}

/// 通过 menu 实例获得对应控制器
- (UIViewController *)controllerWithMenu:(PLVLiveVideoChannelMenu *)menu {
    PLVLWHomePageMenuType menuType = PLVLWHomePageMenuTypeWithMenuTypeString(menu.menuType);

    if (menuType == PLVLWHomePageMenuTypeDesc) {
        // 竖屏模式 入口在主页顶部
        if (self.isPortraitMode) {
            return nil;
        }
        PLVLWDescViewController *vctrl = [[PLVLWDescViewController alloc] initWithChannelInfo:self.roomDataManager.roomData.menuInfo
                                                                                       content:menu.content
                                                                                isPortraitMode:self.isPortraitMode];
        self.descVctrl = vctrl;
        return vctrl;
    } else if (menuType == PLVLWHomePageMenuTypeChat) {
        if (self.chatVctrl) {
            return self.chatVctrl;
        }

        PLVLWChatViewController *vctrl = [self createChatViewController];
        self.chatVctrl = vctrl;
        return vctrl;
    } else if (menuType == PLVLWHomePageMenuTypeTuwen) {
        PLVLWTuwenViewController *vctrl = [[PLVLWTuwenViewController alloc] initWithRoomData:self.roomDataManager.roomData];
        vctrl.delegate = self;
        self.tuwenVctrl = vctrl;
        return vctrl;
    } else if (menuType == PLVLWHomePageMenuTypeText) {
        PLVLWTextViewController *vctrl = [[PLVLWTextViewController alloc] init];
        [vctrl loadHtmlWithContent:menu.content];
        return vctrl;
    } else if (menuType == PLVLWHomePageMenuTypeQA) {
        PLVLWQAViewController *vctrl = [[PLVLWQAViewController alloc] initWithRoomData:self.roomDataManager.roomData theme:@"black"];
        self.qaVctrl = vctrl;
        return vctrl;
    } else if (menuType == PLVLWHomePageMenuTypeIframe) {
        PLVLWIframeViewController *vctrl = [[PLVLWIframeViewController alloc] init];
        [vctrl loadURLString:menu.content];
        return vctrl;
    } else if (menuType == PLVLWHomePageMenuTypeMembers && self.roomDataManager.roomData.videoType == PLVChannelVideoType_Live) {
        PLVLWOnlineListViewController *vctrl = [[PLVLWOnlineListViewController alloc] initWithRoomData:self.roomDataManager.roomData];
        vctrl.delegate = self;
        self.onlineListVctrl = vctrl;
        return vctrl;
    }

    return nil;
}

- (void)displaySubview:(UIView *)subview toSuperview:(UIView *)superview {
    if (subview.superview != superview) {
        [superview addSubview:subview];
        subview.frame = superview.bounds;
        subview.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    }
}

- (void)openAlbum {
    PLVImagePickerViewController *vctrl = [[PLVImagePickerViewController alloc] initWithColumnNumber:4];

    [vctrl setDidFinishPickingPhotosHandle:^(NSArray<UIImage *> *photos, NSArray *assets, BOOL isSelectOriginalPhoto) {
        if ([photos isKindOfClass:NSArray.class]) {
            BOOL success = [self.chatRoomViewModel sendImageMessage:photos.firstObject];
            if (!success) {
                [PLVLWUtils showHUDWithTitle:PLVLocalizedString(@"消息发送失败") detail:@"" view:self];
            }
        }
    }];
    [self.liveRoom presentViewController:vctrl animated:YES completion:nil];
}

- (void)openCamera {
    [PLVLiveVideoConfig sharedInstance].unableRotate = YES;
    [PLVFdUtil changeDeviceOrientationToPortrait];
    [[PLVLWUtils sharedUtils] setupDeviceOrientation:UIDeviceOrientationPortrait];

    UIImagePickerController *cameraVC = [[UIImagePickerController alloc] init];
    cameraVC.delegate = self;
    cameraVC.sourceType = UIImagePickerControllerSourceTypeCamera;
    [self.liveRoom presentViewController:cameraVC animated:YES completion:nil];
}

- (void)presentAlertController:(NSString *)message {
    [PLVAuthorizationManager showAlertWithTitle:nil message:message viewController:self.liveRoom];
}

#pragma mark - PLVRoomDataManagerProtocol

- (void)roomDataManager_didMenuInfoChanged:(PLVLiveVideoChannelMenuInfo *)menuInfo {
    if (self.isPortraitMode) {
        [self updatePortraitChatViewVisibilityWithMenuInfo:menuInfo];
        return;
    }
    [self updateChannelMenuInfo];
}

- (void)roomDataManager_didSectionEnableChanged:(BOOL)sectionEnable {
    [self updateSectionMenuTab];
}

- (void)roomDataManager_didPlaybackListEnableChanged:(BOOL)playbackListEnable {
    [self updatePlaybackListMenuTab];
}


#pragma mark - PLVWebViewTuwen Protocol

- (void)clickTuwenImage:(BOOL)showImage {
    [self.pageController scrollEnable:!showImage];
}

#pragma mark - PLVLWSectionViewControllerDelegate

- (NSTimeInterval)plvLWSectionViewGetPlayerCurrentTime:(PLVLWSectionViewController *)PLVLWSectionViewController {
    if ([self.delegate respondsToSelector:@selector(plvLWHomePageMenuViewGetPlayerCurrentTime:)]) {
        return [self.delegate plvLWHomePageMenuViewGetPlayerCurrentTime:self];
    } else {
        return 0;
    }
}

- (void)plvLWSectionView:(PLVLWSectionViewController *)PLVLWSectionViewController seekTime:(NSTimeInterval)time {
    if (self.delegate && [self.delegate respondsToSelector:@selector(plvLWHomePageMenuView:seekTime:)]) {
        [self.delegate plvLWHomePageMenuView:self seekTime:time];
    }
}

#pragma mark - PLVLWBuyViewControllerDelegate

- (void)plvLCClickProductInViewController:(PLVLWBuyViewController *)viewController commodityModel:(PLVCommodityModel *)commodity {
//    if (self.delegate && [self.delegate respondsToSelector:@selector(plvLCLivePageMenuAreaView:clickProductCommodityModel:)]) {
//        [self.delegate plvLCLivePageMenuAreaView:self clickProductCommodityModel:commodity];
//    }
}

- (void)plvLCBuyViewController:(PLVLWBuyViewController *)viewController didShowJobDetail:(NSDictionary *)data {
    if (self.delegate && [self.delegate respondsToSelector:@selector(plvLCLivePageMenuAreaView:didShowJobDetail:)]) {
        [self.delegate plvLCLivePageMenuAreaView:self didShowJobDetail:data];
    }
}

- (void)plvLCCloseProductViewInViewController:(PLVLWBuyViewController *)viewController {
    if (self.delegate && [self.delegate respondsToSelector:@selector(plvLCLivePageMenuAreaViewCloseProductView:)]) {
        [self.delegate plvLCLivePageMenuAreaViewCloseProductView:self];
    }
}

#pragma mark - PLVLWChatViewControllerDelegate

- (void)PLVLWChatroomViewController_openReward {
    if (self.delegate && [self.delegate respondsToSelector:@selector(PLVLWHomePageMenuView_openReward:)]) {
        [self.delegate PLVLWHomePageMenuView_openReward:self];
    }
}

- (void)PLVLWChatroomViewController_loadRewardEnable:(BOOL)rewardEnable payWay:(NSString *)payWay rewardModelArray:(NSArray *)modelArray pointUnit:(NSString *)pointUnit {
    if (self.delegate && [self.delegate respondsToSelector:@selector(PLVLWHomePageMenuView_loadRewardEnable:payWay:rewardModelArray:pointUnit:)]) {
        [self.delegate PLVLWHomePageMenuView_loadRewardEnable:rewardEnable payWay:payWay rewardModelArray:modelArray pointUnit:pointUnit];
    }
}

- (void)PLVLWChatroomViewController_openShoppingCart {
    if (self.delegate && [self.delegate respondsToSelector:@selector(PLVLWHomePageMenuView_openShoppingCart:)]) {
        [self.delegate PLVLWHomePageMenuView_openShoppingCart:self];
    }
}

- (void)PLVLWChatroomViewController_didClickCommodityDetail:(PLVCommodityModel *)commodity {
    if (self.delegate && [self.delegate respondsToSelector:@selector(PLVLWHomePageMenuView_didClickCommodityDetail:)]) {
        [self.delegate PLVLWHomePageMenuView_didClickCommodityDetail:commodity];
    }
}

- (void)PLVLWChatroomViewController_didClickCommodityExplained:(PLVCommodityModel *)commodity {
    if (self.delegate && [self.delegate respondsToSelector:@selector(PLVLWHomePageMenuView_didClickCommodityExplained:)]) {
        [self.delegate PLVLWHomePageMenuView_didClickCommodityExplained:commodity];
    }
}

- (NSTimeInterval)PLVLWChatroomViewController_currentPlaybackTime {
    if (self.delegate && [self.delegate respondsToSelector:@selector(plvLWHomePageMenuViewGetPlayerCurrentTime:)]) {
        return [self.delegate plvLWHomePageMenuViewGetPlayerCurrentTime:self];
    }
    return 0;
}

- (void)PLVLWChatroomViewController_receiveSpeakTopMessageChatModel:(PLVChatModel *)model showPinMsgView:(BOOL)show {
    if (self.delegate && [self.delegate respondsToSelector:@selector(PLVLWHomePageMenuView_receiveSpeakTopMessageChatModel:showPinMsgView:)]) {
        [self.delegate PLVLWHomePageMenuView_receiveSpeakTopMessageChatModel:model showPinMsgView:show];
    }
}

- (void)PLVLWChatroomViewController_receivePlaybackDanmu:(NSString *)content {
    if (self.delegate && [self.delegate respondsToSelector:@selector(PLVLWHomePageMenuView_receivePlaybackDanmu:)]) {
        [self.delegate PLVLWHomePageMenuView_receivePlaybackDanmu:content];
    }
}

- (void)PLVLWChatroomViewController_willShowInteractView {
    if (self.delegate && [self.delegate respondsToSelector:@selector(PLVLWHomePageMenuView_willShowInteractView:)]) {
        [self.delegate PLVLWHomePageMenuView_willShowInteractView:self];
    }
}

- (void)PLVLWChatroomViewController:(PLVLWChatViewController *)chatVC needOpenInteract:(NSDictionary *)dict {
    if (self.delegate && [self.delegate respondsToSelector:@selector(PLVLWLivePageMenuAreaView:needOpenInteract:)]) {
        [self.delegate PLVLWLivePageMenuAreaView:self needOpenInteract:dict];
    }
}

- (void)plvLCChatViewController:(PLVLWChatViewController *)chatVC alertLongContentMessage:(PLVChatModel *)model {
    if (self.delegate &&
        [self.delegate respondsToSelector:@selector(plvLCLivePageMenuAreaView:alertLongContentMessage:)]) {
        [self.delegate plvLCLivePageMenuAreaView:self alertLongContentMessage:model];
    }
}

- (void)PLVLWChatroomViewController:(PLVLWChatViewController *)chatVC emitInteractEvent:(NSString *)event {
    if (self.delegate &&
        [self.delegate respondsToSelector:@selector(PLVLWHomePageMenuView:emitInteractEvent:)]) {
        [self.delegate PLVLWHomePageMenuView:self emitInteractEvent:event];
    }
}

- (void)plvLCChatViewController:(PLVLWChatViewController *)chatVC lotteryWidgetShowStatusChanged:(BOOL)show {
    if (self.delegate &&
        [self.delegate respondsToSelector:@selector(plvLCLivePageMenuAreaView:lotteryWidgetShowStatusChanged:)]) {
        [self.delegate plvLCLivePageMenuAreaView:self lotteryWidgetShowStatusChanged:show];
    }
}

- (void)PLVLWChatroomViewControllerWannaShowWelfareLottery:(PLVLWChatViewController *)chatVC {
    if (self.delegate &&
        [self.delegate respondsToSelector:@selector(PLVLWHomePageMenuViewWannaShowWelfareLottery:)]) {
        [self.delegate PLVLWHomePageMenuViewWannaShowWelfareLottery:self];
    }
}

- (void)plvLCChatViewController:(PLVLWChatViewController *)chatVC welfareLotteryWidgetShowStatusChanged:(BOOL)show {
    if (self.delegate &&
        [self.delegate respondsToSelector:@selector(plvLCLivePageMenuAreaView:welfareLotteryWidgetShowStatusChanged:)]) {
        [self.delegate plvLCLivePageMenuAreaView:self welfareLotteryWidgetShowStatusChanged:show];
    }
}

- (void)PLVLWChatroomViewController_openMore {
    if (self.delegate && [self.delegate respondsToSelector:@selector(PLVLWHomePageMenuView_openMore:)]) {
        [self.delegate PLVLWHomePageMenuView_openMore:self];
    }
}

- (void)PLVLWChatroomViewController_openPlayback {
    if (!self.roomDataManager.roomData.playbackListEnable) {
        return;
    }

    if (self.delegate && [self.delegate respondsToSelector:@selector(PLVLWHomePageMenuView_openPlayback:)]) {
        [self.delegate PLVLWHomePageMenuView_openPlayback:self];
    }
}

- (void)PLVLWChatroomViewController_wannaSendImage {
    [PLVActionSheet showActionSheetWithTitle:nil cancelBtnTitle:PLVLocalizedString(@"取消") destructiveBtnTitle:nil otherBtnTitles:@[PLVLocalizedString(@"拍摄"), PLVLocalizedString(@"相册")] isDarkMode:NO handler:^(PLVActionSheet * _Nonnull actionSheet, NSInteger index) {
        if (index > 0) {
            if (index == 1) {
                __weak typeof(self) weakSelf = self;
                PLVAuthorizationStatus status = [PLVAuthorizationManager authorizationStatusWithType:PLVAuthorizationTypeMediaVideo];
                switch (status) {
                    case PLVAuthorizationStatusAuthorized: {
                        [weakSelf openCamera];
                    } break;
                    case PLVAuthorizationStatusDenied:
                    case PLVAuthorizationStatusRestricted:
                    {
                        [weakSelf performSelector:@selector(presentAlertController:) withObject:PLVLocalizedString(@"你没开通访问相机的权限，如要开通，请移步到:设置->隐私->相机 开启") afterDelay:0.1];
                    } break;
                    case PLVAuthorizationStatusNotDetermined: {
                        [PLVAuthorizationManager requestAuthorizationWithType:PLVAuthorizationTypeMediaVideo completion:^(BOOL granted) {
                            if (granted) {
                                [weakSelf openCamera];
                            }else {
                                [weakSelf performSelector:@selector(presentAlertController:) withObject:PLVLocalizedString(@"你没开通访问相机的权限，如要开通，请移步到:设置->隐私->相机 开启") afterDelay:0.1];
                            }
                        }];
                    } break;
                    default:
                        break;
                }
            } else {
                [self openAlbum];
            }
        }
    }];
}



- (void)PLVLWChatroomViewController_didTapBulletin:(PLVLWChatViewController *)chatVC {
    if (self.delegate && [self.delegate respondsToSelector:@selector(PLVLWHomePageMenuView_didTapBulletin:)]) {
        [self.delegate PLVLWHomePageMenuView_didTapBulletin:self];
    }
}

- (void)PLVLWChatroomViewController_requestJoinLinkMic:(PLVLWChatViewController *)chatVC {
    if (self.delegate && [self.delegate respondsToSelector:@selector(PLVLWHomePageMenuView_requestJoinLinkMic:)]) {
        [self.delegate PLVLWHomePageMenuView_requestJoinLinkMic:self];
    }
}

- (void)PLVLWChatroomViewController_cancelRequestJoinLinkMic:(PLVLWChatViewController *)chatVC {
    if (self.delegate && [self.delegate respondsToSelector:@selector(PLVLWHomePageMenuView_cancelRequestJoinLinkMic:)]) {
        [self.delegate PLVLWHomePageMenuView_cancelRequestJoinLinkMic:self];
    }
}

- (void)PLVLWChatroomViewController_requestShowLinkMicControlView:(PLVLWChatViewController *)chatVC {
    if (self.delegate && [self.delegate respondsToSelector:@selector(PLVLWHomePageMenuView_requestShowLinkMicControlView:)]) {
        [self.delegate PLVLWHomePageMenuView_requestShowLinkMicControlView:self];
    }
}

#pragma mark - PLVLWOnlineListViewControllerDelegate

- (void)plvLWOnlineListViewControllerWannaShowRule:(PLVLWOnlineListViewController *)viewController {
    if (self.delegate &&
        [self.delegate respondsToSelector:@selector(plvLWLivePageMenuAreaViewWannaShowOnlineListRule:)]) {
        [self.delegate plvLWLivePageMenuAreaViewWannaShowOnlineListRule:self];
    }
}

- (void)plvLWOnlineListViewControllerNeedUpdateOnlineList:(PLVLWOnlineListViewController *)viewController {
    if (self.delegate &&
        [self.delegate respondsToSelector:@selector(plvLWLivePageMenuAreaViewNeedUpdateOnlineList:)]) {
        [self.delegate plvLWLivePageMenuAreaViewNeedUpdateOnlineList:self];
    }
}

#pragma mark - UIImagePickerControllerDelegate

- (void)imagePickerController:(UIImagePickerController *)picker didFinishPickingMediaWithInfo:(NSDictionary<UIImagePickerControllerInfoKey,id> *)info {
    UIImage *image = info[UIImagePickerControllerOriginalImage];
    [picker dismissViewControllerAnimated:YES completion:nil];
    [self.chatRoomViewModel sendImageMessage:image];
}

- (void)imagePickerControllerDidCancel:(UIImagePickerController *)picker {
    [picker dismissViewControllerAnimated:YES completion:nil];
}

- (void)updateDisplayContentRect:(CGRect)displayContentRect {
    if (self.chatVctrl) {
        [self.chatVctrl updateDisplayContentRect:displayContentRect];
    }
}

- (void)updatePlaybackDuration:(NSTimeInterval)duration {
    [self.chatVctrl updatePlaybackDuration:duration];
}

- (void)playbackTimeChanged {
    [self.chatVctrl playbackTimeChanged];
}

- (void)playbackVideoInfoDidUpdated {
    [self.chatVctrl playbackVideoInfoDidUpdated];
}

@end
