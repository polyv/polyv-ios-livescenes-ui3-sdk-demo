//
//  PLVLWLinkMicAreaView.m
//  PolyvLiveScenesDemo
//
//  Created by Dhan on 2025/1/22.
//  Copyright © 2025 PLV. All rights reserved.
//

#import "PLVLWLinkMicAreaView.h"
#import "PLVLWLinkMicWindowsView.h"
#import "PLVLWLinkMicPreviewView.h"
#import "PLVRoomData.h"
#import "PLVMultiLanguageManager.h"
#import <PLVFoundationSDK/PLVFoundationSDK.h>

@interface PLVLWLinkMicAreaView () <
PLVLinkMicPresenterDelegate,
PLVLWLinkMicWindowsViewDelegate,
PLVLWLinkMicPreviewViewDelegate
>

#pragma mark 状态
@property (nonatomic, assign) BOOL areaViewShow;
@property (nonatomic, assign, readonly) BOOL channelInLive;

#pragma mark 数据
@property (nonatomic, assign) NSInteger currentRTCRoomUserCount;

#pragma mark 对象
@property (nonatomic, strong) PLVLinkMicPresenter * presenter; // 连麦逻辑处理模块

#pragma mark UI
@property (nonatomic, strong) PLVLWLinkMicWindowsView * windowsView; // 连麦窗口列表视图
@property (nonatomic, strong) PLVLWLinkMicPreviewView *linkMicPreView; // 邀请连麦预览视图

@property (nonatomic, weak) PLVRoomData *roomData;

@end

@implementation PLVLWLinkMicAreaView

#pragma mark - [ Life Period ]
- (void)dealloc {
    PLV_LOG_INFO(PLVConsoleLogModuleTypeLinkMic,@"%s", __FUNCTION__);
}

- (instancetype)initWithRoomData:(PLVRoomData *)roomData {
    if (self = [super initWithFrame:CGRectZero]) {
        self.roomData = roomData;
        [self setup];
        [self setupUI];
    }
    return self;
}

- (void)layoutSubviews {
    [super layoutSubviews];

    self.windowsView.frame = CGRectMake(0, 0, CGRectGetWidth(self.bounds), CGRectGetHeight(self.bounds));
}

#pragma mark - [ Public Methods ]
- (void)showAreaView:(BOOL)showStatus{
    if (!self.inRTCRoom) {
        PLV_LOG_ERROR(PLVConsoleLogModuleTypeLinkMic,@"PLVLWLinkMicAreaView - showAreaView failed, not in RTC Room");
        return;
    }
    self.areaViewShow = showStatus;
    __weak typeof(self) weakSelf = self;
    CGFloat toAlpha = showStatus ? 1.0 : 0.0;
    [UIView animateWithDuration:0.3 animations:^{
        weakSelf.alpha = toAlpha;
    }];
}

- (void)leaveLinkMicOnlyEmit {
    [self.presenter leaveLinkMicOnlyEmit];
}

- (void)restoreExternalView {
    [self.windowsView restoreExternalView];
    self.extraExternalView = nil;
}

- (void)reloadLinkMicWindows {
    [self.windowsView reloadLinkMicUserWindowsWithCompleteBlock:nil];
}

- (void)exchangeExtraExternalView {
    [self.windowsView exchangeExtraExternalView];
}

#pragma mark Getter
- (BOOL)inRTCRoom{
    return self.presenter.inRTCRoom;
}

- (PLVChannelLinkMicSceneType)linkMicSceneType{
    return self.presenter.linkMicSceneType;
}

- (BOOL)inLinkMic{
    return self.presenter.inLinkMic;
}

- (PLVLinkMicPresenter *)presenter {
    return _presenter;
}

#pragma mark - [ Private Methods ]
- (void)setup{
    // 添加 连麦功能模块
    self.presenter = [[PLVLinkMicPresenter alloc] initWithRoomData:self.roomData];
    self.presenter.delegate = self;
    self.presenter.preRenderContainer = self;

    // 配置默认值
    self.presenter.micDefaultOpen = YES;
    self.presenter.cameraDefaultOpen = NO;
    self.presenter.cameraDefaultFront = YES;
}

- (void)setupUI{
    self.alpha = 0;

    // 添加 连麦窗口列表视图
    [self addSubview:self.windowsView];
}

- (BOOL)channelInLive{
    if (self.delegate && [self.delegate respondsToSelector:@selector(plvLWLinkMicAreaViewGetChannelInLive:)]) {
        return [self.delegate plvLWLinkMicAreaViewGetChannelInLive:self];
    }else{
        PLV_LOG_ERROR(PLVConsoleLogModuleTypeLinkMic,@"PLVLWLinkMicAreaView - delegate not implement method:[plvLWLinkMicAreaViewGetChannelInLive:]");
        return NO;
    }
}

#pragma mark Getter
- (PLVLWLinkMicWindowsView *)windowsView{
    if (!_windowsView) {
        _windowsView = [[PLVLWLinkMicWindowsView alloc] initWithRoomData:self.roomData];
        _windowsView.delegate = self;
    }
    return _windowsView;
}

- (PLVLWLinkMicPreviewView *)linkMicPreView {
    if (!_linkMicPreView) {
        _linkMicPreView = [[PLVLWLinkMicPreviewView alloc] init];
        _linkMicPreView.delegate = self;
    }
    return _linkMicPreView;
}

#pragma mark 画面数据（LW 专用）

- (PLVLinkMicOnlineUser *)currentMainUser {
    if (self.presenter.linkMicSceneType == PLVChannelLinkMicSceneType_PPT_PureRtc) {
        return self.presenter.realMainSpeakerUser;
    }
    // 优先使用本地主讲（本地可通过点击切换第一画面），否则退回真实主讲
    PLVLinkMicOnlineUser *mainUser = self.presenter.localMainSpeakerUser;
    if (!mainUser) {
        mainUser = self.presenter.realMainSpeakerUser;
    }
    return mainUser;
}

- (NSArray<PLVLinkMicOnlineUser *> *)orderedWindowUsers {
    NSArray<PLVLinkMicOnlineUser *> *allUsers = self.presenter.onlineUserArray;
    if (![PLVFdUtil checkArrayUseable:allUsers]) {
        return @[];
    }
    PLVLinkMicOnlineUser *mainUser = [self currentMainUser];
    if (!mainUser || allUsers.count <= 1) {
        return allUsers;
    }
    NSMutableArray<PLVLinkMicOnlineUser *> *result = [NSMutableArray arrayWithCapacity:allUsers.count - 1];
    for (PLVLinkMicOnlineUser *user in allUsers) {
        if (user == mainUser) {
            continue;
        }
        if (self.presenter.linkMicSceneType == PLVChannelLinkMicSceneType_PPT_PureRtc && user.localUser) {
            continue;
        }
        [result addObject:user];
    }
    return result;
}

- (NSInteger)firstSiteIndexInOnlineUsers {
    NSArray<PLVLinkMicOnlineUser *> *allUsers = self.presenter.onlineUserArray;
    if (![PLVFdUtil checkArrayUseable:allUsers]) {
        return 0;
    }
    PLVLinkMicOnlineUser *mainUser = [self currentMainUser];
    if (!mainUser) {
        return 0;
    }
    NSUInteger idx = [allUsers indexOfObjectIdenticalTo:mainUser];
    if (idx == NSNotFound) {
        return 0;
    }
    return (NSInteger)idx;
}

#pragma mark - [ Delegate ]
#pragma mark PLVLWLinkMicWindowsViewDelegate
- (PLVChannelLinkMicSceneType)plvLWLinkMicWindowsViewGetCurrentLinkMicSceneType:(PLVLWLinkMicWindowsView *)windowsView{
    return self.presenter.linkMicSceneType;
}

- (NSArray *)plvLWLinkMicWindowsViewGetCurrentUserModelArray:(PLVLWLinkMicWindowsView *)windowsView{
    PLVChannelLinkMicSceneType sceneType = self.presenter.linkMicSceneType;
    if (sceneType == PLVChannelLinkMicSceneType_PPT_PureRtc) {
        // 三分屏场景：由 LinkMicAreaView 统一管理窗口展示顺序，
        // orderedWindowUsers 始终返回“除当前主画面外，其余应在窗口区域展示的用户”
        return [self orderedWindowUsers];
    } else {
        // 纯视频等其它场景：保持原有行为，直接使用 presenter.onlineUserArray
        return self.presenter.onlineUserArray;
    }
}

- (NSInteger)plvLWLinkMicWindowsViewGetFirstSiteIndex:(PLVLWLinkMicWindowsView *)windowsView {
    return [self firstSiteIndexInOnlineUsers];
}

- (PLVLinkMicOnlineUser *)plvLWLinkMicWindowsViewGetMainUserForDisplay:(PLVLWLinkMicWindowsView *)windowsView {
    PLVLinkMicOnlineUser *main = [self currentMainUser];
    return main;
}

- (NSInteger)plvLWLinkMicWindowsView:(PLVLWLinkMicWindowsView *)windowsView findUserModelIndexWithFiltrateBlock:(BOOL(^)(PLVLinkMicOnlineUser * enumerateUser))filtrateBlockBlock{
    return [self.presenter findUserModelIndexWithFiltrateBlock:filtrateBlockBlock];
}

- (PLVLinkMicOnlineUser *)plvLWLinkMicWindowsView:(PLVLWLinkMicWindowsView *)windowsView getUserModelFromOnlineUserArrayWithIndex:(NSInteger)targetIndex{
    return [self.presenter getUserModelFromOnlineUserArrayWithIndex:targetIndex];
}

- (void)plvLWLinkMicWindowsView:(PLVLWLinkMicWindowsView *)windowsView showFirstSiteCanvasViewOnExternal:(UIView *)canvasView {
    if ([self.delegate respondsToSelector:@selector(plvLWLinkMicAreaView:showFirstSiteCanvasViewOnExternal:)]) {
        [self.delegate plvLWLinkMicAreaView:self showFirstSiteCanvasViewOnExternal:canvasView];
    }
}

- (UIView *)plvLWLinkMicWindowsView:(PLVLWLinkMicWindowsView *)windowsView wantExchangeWithExternalViewForLinkMicUser:(PLVLinkMicOnlineUser *)linkMicUser canvasView:(UIView *)canvasView {
    if ([self.delegate respondsToSelector:@selector(plvLWLinkMicAreaView:wantExchangeWithExternalViewForCanvasView:)]) {
        return [self.delegate plvLWLinkMicAreaView:self wantExchangeWithExternalViewForCanvasView:canvasView];
    }
    return nil;
}

- (void)plvLWLinkMicWindowsView:(PLVLWLinkMicWindowsView *)windowsView rollbackExternalView:(UIView *)externalView {
    if ([self.delegate respondsToSelector:@selector(plvLWLinkMicAreaView:rollbackExternalView:)]) {
        [self.delegate plvLWLinkMicAreaView:self rollbackExternalView:externalView];
    }
}

- (UIView * _Nullable)plvLWLinkMicWindowsViewGetExtraExternalView:(PLVLWLinkMicWindowsView *)windowsView {
    return self.extraExternalView;
}

- (BOOL)plvLWLinkMicWindowsViewShouldShowFirstSiteOnMain:(PLVLWLinkMicWindowsView *)windowsView {
    if ([self.delegate respondsToSelector:@selector(plvLWLinkMicAreaViewShouldShowFirstSiteOnMain:)]) {
        return [self.delegate plvLWLinkMicAreaViewShouldShowFirstSiteOnMain:self];
    }
    return YES;
}

#pragma mark PLVLinkMicPresenterDelegate
/// 房间加入状态发生改变
- (void)plvLinkMicPresenter:(PLVLinkMicPresenter *)presenter currentRtcRoomJoinStatus:(PLVLinkMicPresenterRoomJoinStatus)currentRtcRoomJoinStatus inRTCRoomChanged:(BOOL)inRTCRoomChanged inRTCRoom:(BOOL)inRTCRoom{
    if (inRTCRoomChanged) {
        [self showAreaView:inRTCRoom]; /// 作为默认显示状态

        if ([self.delegate respondsToSelector:@selector(plvLWLinkMicAreaView:inRTCRoomChanged:)]) {
            [self.delegate plvLWLinkMicAreaView:self inRTCRoomChanged:inRTCRoom];
        }
    }
}

/// 连麦状态 发生改变
- (void)plvLinkMicPresenter:(PLVLinkMicPresenter *)presenter currentLinkMicStatus:(PLVLinkMicStatus)currentLinkMicStatus inLinkMicChanged:(BOOL)inLinkMicChanged inLinkMic:(BOOL)inLinkMic{
    if (inLinkMicChanged) {
        if (self.delegate && [self.delegate respondsToSelector:@selector(plvLWLinkMicAreaView:inLinkMicChanged:)]) {
            [self.delegate plvLWLinkMicAreaView:self inLinkMicChanged:inLinkMic];
        }
    }

    // 转发状态给外部（用于 Chatroom 等）
    if (self.delegate && [self.delegate respondsToSelector:@selector(plvLWLinkMicAreaView:currentLinkMicStatus:)]) {
        [self.delegate plvLWLinkMicAreaView:self currentLinkMicStatus:currentLinkMicStatus];
    }

    // 邀请上麦预览逻辑（参考 EC / LC 场景）
    if (currentLinkMicStatus == PLVLinkMicStatus_NotOpen ||
        currentLinkMicStatus == PLVLinkMicStatus_Open ||
        currentLinkMicStatus == PLVLinkMicStatus_Waiting ||
        currentLinkMicStatus == PLVLinkMicStatus_Joined) {
        [self.linkMicPreView showLinkMicPreviewView:NO];
    } else if (currentLinkMicStatus == PLVLinkMicStatus_Inviting) {
        self.linkMicPreView.isOnlyAudio = (presenter.linkMicMediaType == PLVChannelLinkMicMediaType_Audio);
        // 邀请预览需要覆盖播放器、聊天区、浮窗等所有房间 UI。
        UIView *parentView = self.window ?: self.superview ?: self;
        if (self.linkMicPreView.superview != parentView) {
            [self.linkMicPreView removeFromSuperview];
            [parentView addSubview:self.linkMicPreView];
        }
        self.linkMicPreView.frame = parentView.bounds;
        [parentView bringSubviewToFront:self.linkMicPreView];
        [self.linkMicPreView showLinkMicPreviewView:YES];
    }
}

/// 连麦在线用户数组 发生变化
- (void)plvLinkMicPresenter:(PLVLinkMicPresenter *)presenter linkMicOnlineUserListRefresh:(NSArray *)onlineUserArray{
    NSInteger userCount = onlineUserArray.count;
    BOOL needCallback = (self.currentRTCRoomUserCount != userCount);
    self.currentRTCRoomUserCount = userCount;
    if (needCallback) {
        if ([self.delegate respondsToSelector:@selector(plvLWLinkMicAreaView:currentRTCRoomUserCountChanged:)]) {
            [self.delegate plvLWLinkMicAreaView:self currentRTCRoomUserCountChanged:self.currentRTCRoomUserCount];
        }
    }

    [self.windowsView reloadLinkMicUserWindowsWithCompleteBlock:nil];
}

- (void)plvLinkMicPresenter:(PLVLinkMicPresenter *)presenter mainSpeakerLinkMicUserId:(NSString *)mainSpeakerLinkMicUserId mainSpeakerToMainScreen:(BOOL)mainSpeakerToMainScreen{
    if (presenter.inRTCRoom) {
        [self.windowsView linkMicWindowMainSpeaker:mainSpeakerLinkMicUserId toMainScreen:mainSpeakerToMainScreen];
    }else{
        PLV_LOG_ERROR(PLVConsoleLogModuleTypeLinkMic,@"PLVLWLinkMicAreaView -  call [linkMicWindowLinkMicUserId:wannaBecomeFirstSite:] failed, not in linkmic");
    }
}

- (BOOL)plvLinkMicPresenterGetChannelInLive:(PLVLinkMicPresenter *)presenter{
    return self.channelInLive;
}

#pragma mark PLVLWLinkMicPreviewViewDelegate

/// 连麦邀请 剩余等待时间
- (void)plvLWLinkMicPreviewView:(PLVLWLinkMicPreviewView *)linkMicPreView inviteLinkMicTTL:(void (^)(NSInteger ttl))callback {
    [self.presenter requestInviteLinkMicTTLCallback:callback];
}

/// 同意 连麦邀请
- (void)plvLWLinkMicPreviewViewAcceptLinkMicInvitation:(PLVLWLinkMicPreviewView *)linkMicPreView {
    self.presenter.cameraDefaultOpen = self.linkMicPreView.cameraOpen;
    self.presenter.micDefaultOpen = self.linkMicPreView.micOpen;
    [self.presenter acceptLinkMicInvitation:YES timeoutCancel:NO];
}

/// 拒绝 / 超时 连麦邀请
- (void)plvLWLinkMicPreviewView:(PLVLWLinkMicPreviewView *)linkMicPreView
   cancelLinkMicInvitationReason:(PLVLWCancelLinkMicInvitationReason)reason {
    BOOL timeout = (reason == PLVLWCancelLinkMicInvitationReason_Timeout);
    [self.presenter acceptLinkMicInvitation:NO timeoutCancel:timeout];
}

@end
