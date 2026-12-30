//
//  PLVLWLinkMicWindowsView.m
//  PolyvLiveScenesDemo
//
//  Created by Dhan on 2025/1/22.
//  Copyright © 2025 PLV. All rights reserved.
//

#import "PLVLWLinkMicWindowsView.h"
#import "PLVRoomData.h"
#import "PLVLWLinkMicWindowCell.h"
#import "PLVLWLinkMicWindowCellContentView.h"
#import "PLVLWLinkMicCanvasView.h"
#import "PLVLinkMicOnlineUser+LW.h"
#import <PLVFoundationSDK/PLVFoundationSDK.h>
#import <PLVLiveScenesSDK/PLVConsoleLogger.h>

static NSString * PLVLWLinkMicWindowCellId = @"PLVLWLinkMicWindowCellId";

@interface PLVLWLinkMicWindowsView () <
UICollectionViewDataSource,
UICollectionViewDelegate,
UICollectionViewDelegateFlowLayout
>

#pragma mark 状态
@property (nonatomic, assign, readonly) PLVChannelLinkMicSceneType linkMicSceneType;
@property (nonatomic, assign, readonly) BOOL showingExternalView;
@property (nonatomic, copy) NSString * currentMainSpeakerUserId;

#pragma mark 数据
@property (nonatomic, readonly) NSArray <PLVLinkMicOnlineUser *> * dataArray;
@property (nonatomic, strong) UIView * externalView;
@property (nonatomic, strong) NSIndexPath * showingExternalCellIndexPath;
@property (nonatomic, copy) NSString * showingExternalCellLinkMicUserId;

#pragma mark UI
@property (nonatomic, strong) UICollectionView * collectionView;
@property (nonatomic, readonly) UICollectionViewFlowLayout * collectionViewLayout;

@property (nonatomic, weak) PLVRoomData *roomData;

@end

@implementation PLVLWLinkMicWindowsView

#pragma mark - [ Life Period ]
- (void)dealloc{
    PLV_LOG_INFO(PLVConsoleLogModuleTypeLinkMic,@"%s",__FUNCTION__);
}

- (instancetype)initWithRoomData:(PLVRoomData *)roomData{
    if (self = [super initWithFrame:CGRectZero]) {
        self.roomData = roomData;
        [self setupUI];
    }
    return self;
}

- (void)layoutSubviews{
    CGFloat selfWidth = CGRectGetWidth(self.bounds);
    CGFloat selfHeight = CGRectGetHeight(self.bounds);

    BOOL fullScreen = [UIScreen mainScreen].bounds.size.width > [UIScreen mainScreen].bounds.size.height;
    if (fullScreen) {
        // 横屏：单列 90pt cell + 间距，与 RoomView 中连麦区域宽度一致
        selfWidth = [[UIDevice currentDevice] userInterfaceIdiom] == UIUserInterfaceIdiomPad ? 140.0 : 110.0;
        CGFloat originX = [[UIDevice currentDevice] userInterfaceIdiom] == UIUserInterfaceIdiomPad ? 10 : 6;
        self.collectionView.frame = CGRectMake(originX, 0, selfWidth, selfHeight);
        self.collectionView.alwaysBounceHorizontal = NO;
        self.collectionView.alwaysBounceVertical = YES;

        self.collectionViewLayout.scrollDirection = UICollectionViewScrollDirectionVertical;
        self.collectionViewLayout.minimumLineSpacing = 8;
        self.collectionViewLayout.minimumInteritemSpacing = 8;
    }else{
        // 竖屏
        self.collectionView.frame = CGRectMake(0, 0, selfWidth, selfHeight);
        self.collectionView.alwaysBounceHorizontal = YES;
        self.collectionView.alwaysBounceVertical = NO;

        self.collectionViewLayout.scrollDirection = UICollectionViewScrollDirectionHorizontal;
        self.collectionViewLayout.minimumLineSpacing = 8;
        self.collectionViewLayout.minimumInteritemSpacing = 8;
    }

    [self.collectionView.collectionViewLayout invalidateLayout];
    [self.collectionView setCollectionViewLayout:self.collectionViewLayout animated:YES];
}

#pragma mark - [ Public Methods ]
- (void)reloadLinkMicUserWindowsWithCompleteBlock:(void (^)(void))reloadCompleteBlock{
    NSArray * currentDataArray = self.dataArray;
    NSInteger finalCellNum = self.dataArray.count;

    // 主屏展示用户：优先从 delegate 获取“应显示在主屏的用户”（主讲）。
    // 三分屏时 dataArray=orderedWindowUsers 不包含主讲，若用 dataArray[firstSiteIndex] 会误取到本地用户导致主讲丢失、本地重复。
    PLVLinkMicOnlineUser * mainUserForDisplay = nil;
    if ([self.delegate respondsToSelector:@selector(plvLWLinkMicWindowsViewGetMainUserForDisplay:)]) {
        mainUserForDisplay = [self.delegate plvLWLinkMicWindowsViewGetMainUserForDisplay:self];
    }
    NSInteger firstSiteIndex = 0;
    if ([self.delegate respondsToSelector:@selector(plvLWLinkMicWindowsViewGetFirstSiteIndex:)]) {
        firstSiteIndex = [self.delegate plvLWLinkMicWindowsViewGetFirstSiteIndex:self];
    }
    PLVLinkMicOnlineUser * firstSiteOnlineUser = mainUserForDisplay;
    if (!firstSiteOnlineUser && firstSiteIndex >= 0 && firstSiteIndex < currentDataArray.count) {
        firstSiteOnlineUser = currentDataArray[firstSiteIndex];
    }
    if (!firstSiteOnlineUser) {
        firstSiteOnlineUser = currentDataArray.firstObject;
    }

    for (NSInteger i = 0; i < currentDataArray.count; i++) {
        PLVLinkMicOnlineUser *user = currentDataArray[i];

        // 参考 LC 场景：凡是当前在线的连麦用户，都应该具备一个稳定的 canvasView，
        // 否则当其从主屏切回 windowView 或再次成为 firstSite 时，会出现“主讲丢失 / 画面空白”的情况。
        if (user.canvasView == nil) {
            [self checkUserModelAndSetupLinkMicCanvasView:user];
            [self setupUserModelWillDeallocBlock:user];
        }
    }

    if (self.linkMicSceneType == PLVChannelLinkMicSceneType_Alone_PureRtc) {
        // 纯视频 Alone_PureRtc：
        //  - 初次进入连麦或主屏仍为默认内容时，需要将 firstSite 推到主屏；
        //  - 一旦主屏已是某个连麦画布（包括用户通过点击交换后的画面），则不再强行覆盖，
        //    避免竖屏交换后“刚点出的画面”被重新换回 firstSite，造成画面丢失的观感。
        BOOL shouldShowFirstSite = YES;
        if ([self.delegate respondsToSelector:@selector(plvLWLinkMicWindowsViewShouldShowFirstSiteOnMain:)]) {
            shouldShowFirstSite = [self.delegate plvLWLinkMicWindowsViewShouldShowFirstSiteOnMain:self];
        }
        if (self.showingExternalView) {
            shouldShowFirstSite = NO;
        }
        if (firstSiteOnlineUser && shouldShowFirstSite) {
            [self checkUserModelAndSetupLinkMicCanvasView:firstSiteOnlineUser];
            [self setupUserModelWillDeallocBlock:firstSiteOnlineUser];
            PLVLWLinkMicWindowCellContentView *rtcContentView = [[PLVLWLinkMicWindowCellContentView alloc] init];
            [rtcContentView setModel:firstSiteOnlineUser roomData:self.roomData];
            rtcContentView.showInWindowCell = NO;
            if ([self.delegate respondsToSelector:@selector(plvLWLinkMicWindowsView:showFirstSiteCanvasViewOnExternal:)]) {
                [self.delegate plvLWLinkMicWindowsView:self showFirstSiteCanvasViewOnExternal:rtcContentView];
            }
        }
        finalCellNum = (finalCellNum - 1) <= 0 ? 0 : (finalCellNum - 1);
    } else if (self.linkMicSceneType == PLVChannelLinkMicSceneType_PPT_PureRtc) {
        // 横竖屏切换时主屏内容应保持不变；若主屏已是 PPT（用户点击 floatView 交换后），则跳过 showFirstSiteCanvasViewOnExternal，
        // 否则会覆盖主屏并创建新 rtcContentView 抢走 first site 的 canvasView，导致 windowView 第一个 cell 丢失内容
        BOOL shouldShowFirstSite = YES;
        if ([self.delegate respondsToSelector:@selector(plvLWLinkMicWindowsViewShouldShowFirstSiteOnMain:)]) {
            shouldShowFirstSite = [self.delegate plvLWLinkMicWindowsViewShouldShowFirstSiteOnMain:self];
        }
        if (self.showingExternalView) {
            shouldShowFirstSite = NO;
        }
        if (firstSiteOnlineUser && shouldShowFirstSite) {
            [self checkUserModelAndSetupLinkMicCanvasView:firstSiteOnlineUser];
            [self setupUserModelWillDeallocBlock:firstSiteOnlineUser];
            PLVLWLinkMicWindowCellContentView *rtcContentView = [[PLVLWLinkMicWindowCellContentView alloc] init];
            [rtcContentView setModel:firstSiteOnlineUser roomData:self.roomData];
            rtcContentView.showInWindowCell = NO;
            if ([self.delegate respondsToSelector:@selector(plvLWLinkMicWindowsView:showFirstSiteCanvasViewOnExternal:)]) {
                [self.delegate plvLWLinkMicWindowsView:self showFirstSiteCanvasViewOnExternal:rtcContentView];
            }
        }
    }

    if ([PLVFdUtil checkArrayUseable:currentDataArray]) {
        self.currentMainSpeakerUserId = firstSiteOnlineUser.linkMicUserId;
    } else {
        self.currentMainSpeakerUserId = nil;
        if (![self isShowingExtraExternalCell]) {
            self.showingExternalCellIndexPath = nil;
            self.showingExternalCellLinkMicUserId = nil;
            self.externalView = nil;
        }
    }
    [self normalizeShowingExternalCellIndexPath];

    __weak typeof(self) weakSelf = self;
    dispatch_async(dispatch_get_main_queue(), ^{
        [weakSelf.collectionView layoutIfNeeded];
        [weakSelf.collectionView reloadData];
        if (reloadCompleteBlock) { reloadCompleteBlock(); }
    });
}

- (void)linkMicWindowMainSpeaker:(NSString *)linkMicUserId toMainScreen:(BOOL)mainSpeakerToMainScreen{
    if (![PLVFdUtil checkStringUseable:linkMicUserId]) {
        PLV_LOG_ERROR(PLVConsoleLogModuleTypeLinkMic,@"PLVLWLinkMicWindowsView - [linkMicWindowMainSpeaker:toMainScreen:] call failed ,linkMicUserId illegale:%@",linkMicUserId);
        return;
    }
    NSInteger cellIndex = [self findCellIndexWithUserId:linkMicUserId];
    if (mainSpeakerToMainScreen && !self.showingExternalView && cellIndex >= 0) {
        PLVLinkMicOnlineUser *user = [self readUserModelFromDataArray:cellIndex];
        if (user) {
            [self wantExchangeWithExternalViewForLinkMicUser:user needReload:YES];
        }
    } else if (!mainSpeakerToMainScreen && self.showingExternalView) {
        [self rollbackExternalViewAndRestoreCellIfNeeded:YES];
    }
}

- (void)restoreExternalView {
    if (self.externalView && self.showingExternalView) {
        [self rollbackExternalViewAndRestoreCellIfNeeded:YES];
    }
}

- (void)exchangeExtraExternalView {
    UIView *rawExtraView = [self rawExtraExternalViewForCurrentState];
    if (rawExtraView && rawExtraView == self.externalView && ![self isShowingExtraExternalCell]) {
        [self rollbackExternalViewAndRestoreCellIfNeeded:YES];
        [self.collectionView reloadData];
        return;
    }

    UIView *extraView = [self extraExternalViewForCurrentState];
    if (!extraView ||
        ![self.delegate respondsToSelector:@selector(plvLWLinkMicWindowsView:wantExchangeWithExternalViewForLinkMicUser:canvasView:)]) {
        return;
    }
    if (self.showingExternalView && self.showingExternalCellLinkMicUserId != nil) {
        [self rollbackExternalViewAndRestoreCellIfNeeded:YES];
    }
    UIView *returnView = [self.delegate plvLWLinkMicWindowsView:self wantExchangeWithExternalViewForLinkMicUser:nil canvasView:extraView];
    if (returnView && [returnView isKindOfClass:UIView.class]) {
        self.externalView = returnView;
        self.showingExternalCellIndexPath = [NSIndexPath indexPathForRow:0 inSection:0];
        self.showingExternalCellLinkMicUserId = nil;
        [self reloadCollectionViewAndShowExternalView:nil atIndexPath:nil];
    }
}

#pragma mark - [ Private Methods ]
- (PLVLinkMicOnlineUser *)readUserModelFromDataArray:(NSInteger)targetIndex{
    // 这里的 targetIndex 表示的是 collectionView 的 cell 下标（indexPath.row），
    // 需要根据是否存在额外的 externalView（如 PPT）换算成可见连麦用户下标
    return [self userModelForCellIndex:targetIndex];
}

// 若 连麦用户Model 未有 连麦rtc画布视图，则此时需创建并交由 连麦用户Model 进行管理
- (void)checkUserModelAndSetupLinkMicCanvasView:(PLVLinkMicOnlineUser *)linkMicUserModel{
    if (linkMicUserModel.canvasView == nil) {
        // LW 场景使用通用的 canvasView
        PLVLWLinkMicCanvasView * canvasView = [[PLVLWLinkMicCanvasView alloc] initWithRoomData:self.roomData];
        [canvasView addRTCView:linkMicUserModel.rtcView];
        linkMicUserModel.canvasView = canvasView;
    }
}

// 设置 连麦用户Model的 '即将销毁Block' Block
- (void)setupUserModelWillDeallocBlock:(PLVLinkMicOnlineUser *)linkMicUserModel{
    __weak typeof(self) weakSelf = self;
    linkMicUserModel.willDeallocBlock = ^(PLVLinkMicOnlineUser * _Nonnull onlineUser) {
        PLVLWLinkMicCanvasView * canvasView = onlineUser.canvasView;
        dispatch_async(dispatch_get_main_queue(), ^{
            [canvasView removeRTCView];
            [canvasView removeFromSuperview];
        });
    };
}

#pragma mark UI
- (void)setupUI{
    // 添加 视图
    [self addSubview:self.collectionView];
}

#pragma mark Getter
- (UICollectionView *)collectionView{
    if (!_collectionView) {
        UICollectionViewFlowLayout * layout = [[UICollectionViewFlowLayout alloc] init];
        layout.scrollDirection = UICollectionViewScrollDirectionHorizontal;
        layout.minimumInteritemSpacing = 8;
        layout.minimumLineSpacing = 8;
        layout.headerReferenceSize = CGSizeZero;
        layout.footerReferenceSize = CGSizeZero;
        layout.sectionInset = UIEdgeInsetsMake(0, 8, 0, 8);

        _collectionView = [[UICollectionView alloc] initWithFrame:self.bounds collectionViewLayout:layout];
        _collectionView.backgroundColor = [UIColor clearColor];
        _collectionView.dataSource = self;
        _collectionView.delegate = self;
        _collectionView.showsVerticalScrollIndicator = NO;
        _collectionView.showsHorizontalScrollIndicator = NO;
        _collectionView.alwaysBounceHorizontal = YES;
        _collectionView.alwaysBounceVertical = NO;

        [_collectionView registerClass:[PLVLWLinkMicWindowCell class] forCellWithReuseIdentifier:PLVLWLinkMicWindowCellId];
    }
    return _collectionView;
}

- (UICollectionViewFlowLayout *)collectionViewLayout{
    return ((UICollectionViewFlowLayout *)_collectionView.collectionViewLayout);
}

- (PLVChannelLinkMicSceneType)linkMicSceneType{
    if ([self.delegate respondsToSelector:@selector(plvLWLinkMicWindowsViewGetCurrentLinkMicSceneType:)]) {
        return [self.delegate plvLWLinkMicWindowsViewGetCurrentLinkMicSceneType:self];
    }
    return PLVChannelLinkMicSceneType_Unknown;
}

- (NSArray<PLVLinkMicOnlineUser *> *)dataArray{
    if ([self.delegate respondsToSelector:@selector(plvLWLinkMicWindowsViewGetCurrentUserModelArray:)]) {
        NSArray * dataArray = [self.delegate plvLWLinkMicWindowsViewGetCurrentUserModelArray:self];
        return dataArray;
    }
    return nil;
}

- (PLVLWLinkMicWindowCell *)getWindowCellWithIndex:(NSInteger)cellRow {
    if (cellRow < 0) { return nil; }
    return (PLVLWLinkMicWindowCell *)[self.collectionView cellForItemAtIndexPath:[NSIndexPath indexPathForRow:cellRow inSection:0]];
}

- (BOOL)showingExternalView {
    return self.externalView != nil;
}

- (UIView *)rawExtraExternalViewForCurrentState {
    if ([self.delegate respondsToSelector:@selector(plvLWLinkMicWindowsViewGetExtraExternalView:)]) {
        return [self.delegate plvLWLinkMicWindowsViewGetExtraExternalView:self];
    }
    return nil;
}

- (UIView *)extraExternalViewForCurrentState {
    UIView *extraView = [self rawExtraExternalViewForCurrentState];
    if (extraView && extraView == self.externalView && ![self isShowingExtraExternalCell]) {
        return nil;
    }
    return extraView;
}

- (BOOL)hasExtraExternalView {
    BOOL showingExchangedExtraCell = [self isShowingExtraExternalCell];
    return [self extraExternalViewForCurrentState] != nil || showingExchangedExtraCell;
}

- (BOOL)isShowingExtraExternalCell {
    return self.showingExternalView &&
    self.showingExternalCellLinkMicUserId == nil &&
    (self.showingExternalCellIndexPath == nil || self.showingExternalCellIndexPath.row == 0);
}

- (void)normalizeShowingExternalCellIndexPath {
    if (!self.showingExternalView) {
        return;
    }
    if ([self isShowingExtraExternalCell]) {
        self.showingExternalCellIndexPath = [NSIndexPath indexPathForRow:0 inSection:0];
        return;
    }
    NSInteger cellIndex = [self findCellIndexWithUserId:self.showingExternalCellLinkMicUserId];
    self.showingExternalCellIndexPath = cellIndex >= 0 ? [NSIndexPath indexPathForRow:cellIndex inSection:0] : nil;
}

- (void)rollbackExternalViewAndRestoreCellIfNeeded:(BOOL)restoreCell {
    NSIndexPath *oriIndexPath = self.showingExternalCellIndexPath;
    BOOL isExtraExternalCell = [self isShowingExtraExternalCell];
    [self rollbackExternalView];
    if (restoreCell && !isExtraExternalCell) {
        [self rollbackLinkMicCanvasView:oriIndexPath];
    }
}

- (void)reloadCollectionViewAndShowExternalView:(UIView *)externalView atIndexPath:(NSIndexPath *)indexPath {
    __weak typeof(self) weakSelf = self;
    dispatch_async(dispatch_get_main_queue(), ^{
        [weakSelf.collectionView reloadData];
        [weakSelf.collectionView layoutIfNeeded];
        if (externalView && indexPath) {
            PLVLWLinkMicWindowCell *cell = (PLVLWLinkMicWindowCell *)[weakSelf.collectionView cellForItemAtIndexPath:indexPath];
            [cell switchToShowExternalContentView:externalView];
        }
    });
}

#pragma mark 可见窗口与数据源映射

/// 判断某个用户在当前数据源下是否需要显示在窗口列表中
- (BOOL)shouldShowUserInWindows:(PLVLinkMicOnlineUser *)user atDataIndex:(NSInteger)dataIndex {
    BOOL fullScreen = [UIScreen mainScreen].bounds.size.width > [UIScreen mainScreen].bounds.size.height;

    // 三分屏 PPT_PureRtc：窗口区域的数据源已由 LinkMicAreaView 过滤为“非主画面用户”，
    // 此处不再对 firstSite 做任何特殊隐藏逻辑；本地用户固定在 floatView，不进入列表。
    if (self.linkMicSceneType == PLVChannelLinkMicSceneType_PPT_PureRtc) {
        return !user.localUser;
    }

    if (user.localUser) {
        // 本地用户：
        //  - 纯视频场景：保持旧逻辑，仅横屏时出现在 windowView 中
        // 纯视频等其它场景：竖屏只通过 floatView 展示，不在 windowView 中重复显示
        return fullScreen;
    }

    // Alone 场景中：
    //  - 竖屏：期望布局为 “主屏 + floatView(本地) + 1 个 window cell（额外远端）”，
    //          因此窗口列表中只展示「非本地、非当前主画面」的用户；
    //  - 横屏：保持原有策略，仅当当前布局期望第一画面在主屏上时，才将 firstSite 从窗口列表中隐藏，
    //          以避免 cell 抢走 canvasView 导致主屏变空。
    if (self.linkMicSceneType == PLVChannelLinkMicSceneType_Alone_PartRtc ||
        self.linkMicSceneType == PLVChannelLinkMicSceneType_Alone_PureRtc) {
        NSInteger firstSiteIndex = 0;
        if ([self.delegate respondsToSelector:@selector(plvLWLinkMicWindowsViewGetFirstSiteIndex:)]) {
            firstSiteIndex = [self.delegate plvLWLinkMicWindowsViewGetFirstSiteIndex:self];
        }

        if (!fullScreen) {
            // 竖屏：隐藏当前主画面用户（firstSiteIndex），本地用户也在上面 localUser 分支被隐藏，
            // 确保窗口中只剩下「额外远端」这一条，实现 3 人连麦时 1 个 cell 的布局。
            if (dataIndex == firstSiteIndex) {
                return NO;
            }
        } else {
            // 横屏：无论当前主画面来源如何，windowView 都应排除当前主画面用户（firstSiteIndex），
            // 确保「主屏 + 右侧窗口」总画面数等于连麦人数，且任一连麦用户只出现在一个容器中。
            if (dataIndex == firstSiteIndex) {
                return NO;
            }
        }
    }

    return YES;
}

/// 根据可见 cell 下标获取对应的连麦用户
- (PLVLinkMicOnlineUser *)userModelForVisibleCellIndex:(NSInteger)cellIndex {
    if (cellIndex < 0) {
        return nil;
    }

    NSArray *users = self.dataArray;
    NSInteger visibleIndex = 0;
    for (NSInteger i = 0; i < users.count; i++) {
        PLVLinkMicOnlineUser *user = users[i];
        if ([self shouldShowUserInWindows:user atDataIndex:i]) {
            if (visibleIndex == cellIndex) {
                return user;
            }
            visibleIndex++;
        }
    }
    return nil;
}

/// 根据 collectionView 的 cell 下标获取对应的连麦用户
/// @note 当存在额外 externalView（例如横屏三分屏场景下 index=0 的 PPT cell）时，
///       需要将 cell 下标减一后再映射到可见连麦用户下标
- (PLVLinkMicOnlineUser *)userModelForCellIndex:(NSInteger)cellIndex {
    if (cellIndex < 0) {
        return nil;
    }

    BOOL hasExtraExternalView = [self hasExtraExternalView];

    NSInteger visibleIndex = cellIndex;
    if (hasExtraExternalView) {
        // 当第 0 个 cell 被用于展示 externalView（如 PPT）时，其后的 cell 才对应连麦用户
        visibleIndex = MAX(0, cellIndex - 1);
    }

    PLVLinkMicOnlineUser *model = [self userModelForVisibleCellIndex:visibleIndex];
    return model;
}

/// 根据用户 id 获取其所在的可见 cell 下标
- (NSInteger)visibleCellIndexForUserId:(NSString *)userId {
    if (![PLVFdUtil checkStringUseable:userId]) {
        return -1;
    }
    NSArray *users = self.dataArray;
    NSInteger visibleIndex = 0;
    NSInteger result = -1;
    for (NSInteger i = 0; i < users.count; i++) {
        PLVLinkMicOnlineUser *user = users[i];
        if (![self shouldShowUserInWindows:user atDataIndex:i]) {
            continue;
        }
        if ([user.linkMicUserId isEqualToString:userId]) {
            result = visibleIndex;
            break;
        }
        visibleIndex++;
    }
    return result;
}

- (NSInteger)findCellIndexWithUserId:(NSString *)userId {
    NSInteger visibleIndex = [self visibleCellIndexForUserId:userId];
    if (visibleIndex < 0) {
        return -1;
    }

    BOOL hasExtraExternalView = [self hasExtraExternalView];

    // 若存在额外 externalView，则其占用了 index=0 的位置，后续连麦用户 cell 需要整体后移一位
    NSInteger cellIndex = visibleIndex;
    if (hasExtraExternalView) {
        cellIndex = visibleIndex + 1;
    }
    return cellIndex;
}

- (void)wantExchangeWithExternalViewForLinkMicUser:(PLVLinkMicOnlineUser *)linkMicUser needReload:(BOOL)reload {
    if (![self.delegate respondsToSelector:@selector(plvLWLinkMicWindowsView:wantExchangeWithExternalViewForLinkMicUser:canvasView:)]) {
        return;
    }
    if (self.linkMicSceneType == PLVChannelLinkMicSceneType_PPT_PureRtc && linkMicUser.localUser) {
        return;
    }
    if ([self isShowingExtraExternalCell]) {
        // 当前是 PPT 在主屏、原主屏内容在 extra cell。点击其它连麦用户时，
        // 先把 extra cell 回滚成 PPT，再执行本次用户与主屏交换，避免同时追踪两个 externalView。
        [self rollbackExternalViewAndRestoreCellIfNeeded:NO];
        [self.collectionView reloadData];
    } else if (self.showingExternalView &&
               ![self.showingExternalCellLinkMicUserId isEqualToString:linkMicUser.linkMicUserId]) {
        // 当前已有某个用户 cell 承载旧主屏内容（常见为主讲画面）时，
        // 先回滚旧主屏，再执行新的用户交换，避免 externalView 被覆盖后主讲画面丢失。
        [self rollbackExternalViewAndRestoreCellIfNeeded:YES];
        [self.collectionView reloadData];
    }
    PLVLWLinkMicWindowCellContentView *rtcContentView = [[PLVLWLinkMicWindowCellContentView alloc] init];
    [rtcContentView setModel:linkMicUser roomData:self.roomData];
    rtcContentView.showInWindowCell = NO;

    UIView *returnView = [self.delegate plvLWLinkMicWindowsView:self wantExchangeWithExternalViewForLinkMicUser:linkMicUser canvasView:rtcContentView];
    if (returnView && [returnView isKindOfClass:UIView.class]) {
        self.showingExternalCellLinkMicUserId = linkMicUser.linkMicUserId;
        self.externalView = returnView;
        NSInteger targetCellRow = [self findCellIndexWithUserId:linkMicUser.linkMicUserId];
        if (targetCellRow >= 0) {
            self.showingExternalCellIndexPath = [NSIndexPath indexPathForRow:targetCellRow inSection:0];
            if (reload) {
                [self reloadCollectionViewAndShowExternalView:returnView atIndexPath:self.showingExternalCellIndexPath];
            }
        }
    }
}

- (void)rollbackExternalView {
    if (self.externalView) {
        // externalView 被放入 window cell 时 showInWindowCell 被置 YES（shadowLayer 可见）；
        // 回退主屏前必须先关闭窗口样式，否则 shadowLayer.frame 在主屏 layoutSubviews 中
        // 从格子尺寸跳变到主屏尺寸时会被 CA 动画化，产生"底部工具栏冒出"的残影。
        if ([self.externalView isKindOfClass:[PLVLWLinkMicWindowCellContentView class]]) {
            ((PLVLWLinkMicWindowCellContentView *)self.externalView).showInWindowCell = NO;
        }
        if ([self.delegate respondsToSelector:@selector(plvLWLinkMicWindowsView:rollbackExternalView:)]) {
            [self.delegate plvLWLinkMicWindowsView:self rollbackExternalView:self.externalView];
        }
    }
    self.showingExternalCellIndexPath = nil;
    self.showingExternalCellLinkMicUserId = nil;
    self.externalView = nil;
}

- (void)rollbackLinkMicCanvasView:(NSIndexPath *)oriIndexPath {
    if (!oriIndexPath) {
        return;
    }
    PLVLinkMicOnlineUser *oriUserModel = [self readUserModelFromDataArray:oriIndexPath.row];
    if (oriUserModel) {
        PLVLWLinkMicWindowCell *cell = (PLVLWLinkMicWindowCell *)[self.collectionView cellForItemAtIndexPath:oriIndexPath];
        // 1) 先把 cell 恢复成内部默认的 rtcContentView 容器
        [cell switchToShowDefaultRtcContentView];
        // 2) 再显式用当前数据源里的 oriUserModel 重新绑定一次内容（昵称 / 麦克风 / canvasView）
        //    避免该 rtcContentView 之前在主屏使用时被其它逻辑改动导致 window cell 内只剩占位昵称或无画面。
        [cell.rtcContentView setModel:oriUserModel roomData:self.roomData];
    }
}

#pragma mark - [ Delegate ]
#pragma mark UICollectionViewDataSource
- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section{
    NSArray *users = self.dataArray;

    NSInteger visibleCount = 0;
    for (NSInteger i = 0; i < users.count; i++) {
        PLVLinkMicOnlineUser *user = users[i];
        if ([self shouldShowUserInWindows:user atDataIndex:i]) {
            visibleCount++;
        }
    }

    // 若存在额外外部视图（如 PPT），在连麦窗口前面多插入一个 cell
    if ([self hasExtraExternalView]) {
        return visibleCount + 1;
    }

    return visibleCount;
}

- (__kindof UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath{
    BOOL hasExtraExternalView = [self hasExtraExternalView];
    PLVLWLinkMicWindowCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:PLVLWLinkMicWindowCellId forIndexPath:indexPath];

    if ([self isShowingExtraExternalCell] && indexPath.row == 0 && self.externalView) {
        [cell switchToShowExternalContentView:self.externalView];
        return cell;
    }

    // 若该 cell 当前承载被主屏换下来的内容，优先展示 externalView。
    if (self.showingExternalView && self.externalView && [self.showingExternalCellIndexPath isEqual:indexPath]) {
        [cell switchToShowExternalContentView:self.externalView];
        return cell;
    }

    if (hasExtraExternalView) {
        UIView *extraView = [self extraExternalViewForCurrentState];
        // 存在 extraExternalView 时，第 0 个 cell 用于展示外部视图（如 PPT）
        if (indexPath.row == 0 && extraView) {
            [cell switchToShowExternalContentView:extraView];
            return cell;
        }
    }

    // 其它 cell：按可见 RTC 用户顺序展示（若有 externalView，则第一个 RTC cell 从 indexPath.row-1 开始）
    NSInteger visibleIndex = indexPath.row;
    if (hasExtraExternalView) {
        visibleIndex = MAX(0, indexPath.row - 1);
    }

    PLVLinkMicOnlineUser *linkMicUserModel = [self userModelForVisibleCellIndex:visibleIndex];
    if (!linkMicUserModel) {
        PLV_LOG_ERROR(PLVConsoleLogModuleTypeLinkMic,@"PLVLWLinkMicWindowsView - cellForItemAtIndexPath for %@ error",indexPath);
        return [collectionView dequeueReusableCellWithReuseIdentifier:PLVLWLinkMicWindowCellId forIndexPath:indexPath];
    }

    // 若该用户当前在主屏（showExternal 交换后），cell 应展示 externalView（被换下的内容），而非 setModel 移走主屏画布
    if (self.showingExternalView && self.externalView &&
        [self.showingExternalCellLinkMicUserId isEqualToString:linkMicUserModel.linkMicUserId]) {
        [cell switchToShowExternalContentView:self.externalView];
        return cell;
    }

    [self checkUserModelAndSetupLinkMicCanvasView:linkMicUserModel];
    [self setupUserModelWillDeallocBlock:linkMicUserModel];
    // 复用 cell 时，若之前展示的是 extra view（PPT），rtcContentView 已被 switchToShowExternalContentView 移出 cell，
    // 必须先切换回 rtcContentView，否则 setModel 只会往不在 cell 中的 rtcContentView 加 canvasView，导致画面丢失
    [cell switchToShowDefaultRtcContentView];
    [cell setModel:linkMicUserModel roomData:self.roomData];

    return cell;
}

#pragma mark UICollectionViewDelegate
- (CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout sizeForItemAtIndexPath:(NSIndexPath *)indexPath {
    return CGSizeMake(90.0, 90.0);
}

- (void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath {
    if (!indexPath) { return; }

    if (self.showingExternalView && [self.showingExternalCellIndexPath isEqual:indexPath]) {
        [self rollbackExternalViewAndRestoreCellIfNeeded:YES];
        [self.collectionView reloadData];
        return;
    }

    if ([self hasExtraExternalView] && indexPath.row == 0) {
        [self exchangeExtraExternalView];
        return;
    }

    // 先根据 cell 下标计算对应的连麦用户（自动处理 externalView 占位的情况）
    PLVLinkMicOnlineUser *currentTapUser = [self readUserModelFromDataArray:indexPath.row];
    if (!currentTapUser) {
        return;
    }

    [self wantExchangeWithExternalViewForLinkMicUser:currentTapUser needReload:YES];
}
@end
