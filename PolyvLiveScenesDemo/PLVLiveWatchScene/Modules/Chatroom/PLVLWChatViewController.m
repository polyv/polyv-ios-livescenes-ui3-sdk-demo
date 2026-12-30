//
//  PLVLWChatViewController.m
//  PolyvLiveScenesDemo
//
//  Created by polyv on 2024/12/18.
//  Copyright © 2024 PLV. All rights reserved.
//

#import "PLVLWChatViewController.h"
#import "PLVLWChatroomView.h"

@interface PLVLWChatViewController () <
PLVLWChatroomViewDelegate
>

@property (nonatomic, strong) PLVLWChatroomView *chatroomView;
@property (nonatomic, assign) BOOL isPortraitMode;

#pragma mark 业务数据
@property (nonatomic, weak) PLVRoomDataManager *roomDataManager;
@property (nonatomic, weak) PLVLWChatroomViewModel *chatroomViewModel;

@end

@implementation PLVLWChatViewController

- (instancetype)initWithRoomDataManager:(PLVRoomDataManager *)roomDataManager chatRoomViewModel:(PLVLWChatroomViewModel *)viewModel {
    self = [super init];
    if (self) {
        self.roomDataManager = roomDataManager;
        self.chatroomViewModel = viewModel;
        self.isPortraitMode = YES;
    }
    return self;
}

- (instancetype)initWithRoomDataManager:(PLVRoomDataManager *)roomDataManager
                        chatRoomViewModel:(PLVLWChatroomViewModel *)viewModel
                           isPortraitMode:(BOOL)isPortraitMode {
    self = [super init];
    if (self) {
        self.roomDataManager = roomDataManager;
        self.chatroomViewModel = viewModel;
        self.isPortraitMode = isPortraitMode;
    }
    return self;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.chatroomView = [[PLVLWChatroomView alloc] initWithRoomDataManager:self.roomDataManager
                                                          chatRoomViewModel:self.chatroomViewModel
                                                             isPortraitMode:self.isPortraitMode];
    self.chatroomView.delegate = self;
    [self.view addSubview:self.chatroomView];
    // Do any additional setup after loading the view.
    self.view.backgroundColor = [UIColor clearColor];
}

- (void)viewWillLayoutSubviews {
    CGRect chatroomViewFrame = self.view.bounds;
    // 保持既有逻辑：聊天室内部高度始终扣除底部安全区，避免遮挡输入栏
    chatroomViewFrame.size.height -= P_SafeAreaBottomEdgeInsets();
    self.chatroomView.frame = chatroomViewFrame;
}

#pragma mark - Public Method

- (void)sendProductClickedEvent:(PLVCommodityModel *)model {
    [self.chatroomView sendProductClickedEvent:model];
}

- (void)leaveLiveRoom {
    [self.chatroomView leaveLiveRoom];
}

- (void)updateLotteryWidgetViewInfo:(NSArray *)dataArray {
    [self.chatroomView updateLotteryWidgetViewInfo:dataArray];
}

- (void)updateWelfareLotteryWidgetInfo:(NSDictionary *)dict {
    [self.chatroomView updateWelfareLotteryWidgetInfo:dict];
}

- (void)showBulletinWithContent:(NSString *)content {
    [self.chatroomView showBulletinWithContent:content];
}

- (void)updateDisplayContentRect:(CGRect)displayContentRect {
    [self.chatroomView updateDisplayContentRect:displayContentRect];
}

- (void)updateLinkMicButtonStatus:(PLVLinkMicStatus)linkMicStatus {
    [self.chatroomView updateLinkMicButtonStatus:linkMicStatus];
}

- (void)handleLinkMicButtonTappedFromLandscape {
    [self.chatroomView handleLinkMicButtonTappedFromLandscape];
}

- (void)setBottomToolBarVisible:(BOOL)visible {
    [self.chatroomView setBottomToolBarVisible:visible];
}

- (void)updatePlaybackDuration:(NSTimeInterval)duration {
    [self.chatroomView updateDuration:duration];
}

- (void)playbackTimeChanged {
    [self.chatroomView playbackTimeChanged];
}

- (void)playbackVideoInfoDidUpdated {
    [self.chatroomView playbackVideoInfoDidUpdated];
}

#pragma mark - PLVLWChatroomViewDelegate

- (NSTimeInterval)chatroomView_currentPlaybackTime {
    if (self.delegate && [self.delegate respondsToSelector:@selector(PLVLWChatroomViewController_currentPlaybackTime)]) {
        return [self.delegate PLVLWChatroomViewController_currentPlaybackTime];
    }
    return 0;
}

- (void)chatroomView_openReward {
    if (self.delegate && [self.delegate respondsToSelector:@selector(PLVLWChatroomViewController_openReward)]) {
        [self.delegate PLVLWChatroomViewController_openReward];
    }
}

- (void)chatroomView_loadRewardEnable:(BOOL)rewardEnable payWay:(NSString *)payWay rewardModelArray:(NSArray *)modelArray pointUnit:(NSString *)pointUnit {
    if (self.delegate && [self.delegate respondsToSelector:@selector(PLVLWChatroomViewController_loadRewardEnable:payWay:rewardModelArray:pointUnit:)]) {
        [self.delegate PLVLWChatroomViewController_loadRewardEnable:rewardEnable payWay:payWay rewardModelArray:modelArray pointUnit:pointUnit];
    }
}

- (void)chatroomView_openShoppingCart {
    if (self.delegate && [self.delegate respondsToSelector:@selector(PLVLWChatroomViewController_openShoppingCart)]) {
        [self.delegate PLVLWChatroomViewController_openShoppingCart];
    }
}

- (void)chatroomView_didClickCommodityDetail:(PLVCommodityModel *)commodity {
    if (self.delegate && [self.delegate respondsToSelector:@selector(PLVLWChatroomViewController_didClickCommodityDetail:)]) {
        [self.delegate PLVLWChatroomViewController_didClickCommodityDetail:commodity];
    }
}

- (void)chatroomView_didClickCommodityExplained:(PLVCommodityModel *)commodity {
    if (self.delegate) {
        [self.delegate PLVLWChatroomViewController_didClickCommodityExplained:commodity];
    }
}

- (void)chatroomView_needOpenInteract:(NSDictionary *)dict {
    if (self.delegate && [self.delegate respondsToSelector:@selector(PLVLWChatroomViewController:needOpenInteract:)]) {
        [self.delegate PLVLWChatroomViewController:self needOpenInteract:dict];
    }
}

- (void)chatroomView_emitInteractEvent:(NSString *)event {
    if (self.delegate && [self.delegate respondsToSelector:@selector(PLVLWChatroomViewController:emitInteractEvent:)]) {
        [self.delegate PLVLWChatroomViewController:self emitInteractEvent:event];
    }
}

- (void)chatroomView_wannaShowWelfareLottery {
    if (self.delegate && [self.delegate respondsToSelector:@selector(PLVLWChatroomViewControllerWannaShowWelfareLottery:)]) {
        [self.delegate PLVLWChatroomViewControllerWannaShowWelfareLottery:self];
    }
}

- (void)chatroomView_openMore {
    if (self.delegate && [self.delegate respondsToSelector:@selector(PLVLWChatroomViewController_openMore)]) {
        [self.delegate PLVLWChatroomViewController_openMore];
    }
}

- (void)chatroomView_wannaSendImage {
    if (self.delegate && [self.delegate respondsToSelector:@selector(PLVLWChatroomViewController_wannaSendImage)]) {
        [self.delegate PLVLWChatroomViewController_wannaSendImage];
    }
}

- (void)chatroomView_openPlayback {
    if (self.delegate && [self.delegate respondsToSelector:@selector(PLVLWChatroomViewController_openPlayback)]) {
        [self.delegate PLVLWChatroomViewController_openPlayback];
    }
}

- (void)chatroomView_didTapBulletinContentWithContent:(NSString *)content {
    if (self.delegate && [self.delegate respondsToSelector:@selector(PLVLWChatroomViewController_didTapBulletin:)]) {
        [self.delegate PLVLWChatroomViewController_didTapBulletin:self];
    }
}

- (void)chatroomView_requestJoinLinkMic {
    if (self.delegate && [self.delegate respondsToSelector:@selector(PLVLWChatroomViewController_requestJoinLinkMic:)]) {
        [self.delegate PLVLWChatroomViewController_requestJoinLinkMic:self];
    }
}

- (void)chatroomView_cancelRequestJoinLinkMic {
    if (self.delegate && [self.delegate respondsToSelector:@selector(PLVLWChatroomViewController_cancelRequestJoinLinkMic:)]) {
        [self.delegate PLVLWChatroomViewController_cancelRequestJoinLinkMic:self];
    }
}

- (void)chatroomView_requestShowLinkMicControlView {
    if (self.delegate && [self.delegate respondsToSelector:@selector(PLVLWChatroomViewController_requestShowLinkMicControlView:)]) {
        [self.delegate PLVLWChatroomViewController_requestShowLinkMicControlView:self];
    }
}

- (void)chatroomView_receiveSpeakTopMessageChatModel:(PLVChatModel *)model showPinMsgView:(BOOL)show {
    if (self.delegate && [self.delegate respondsToSelector:@selector(PLVLWChatroomViewController_receiveSpeakTopMessageChatModel:showPinMsgView:)]) {
        [self.delegate PLVLWChatroomViewController_receiveSpeakTopMessageChatModel:model showPinMsgView:show];
    }
}

- (void)chatroomView_receivePlaybackDanmu:(NSString *)content {
    if (self.delegate && [self.delegate respondsToSelector:@selector(PLVLWChatroomViewController_receivePlaybackDanmu:)]) {
        [self.delegate PLVLWChatroomViewController_receivePlaybackDanmu:content];
    }
}

- (void)chatroomView_willShowInteractView {
    if (self.delegate && [self.delegate respondsToSelector:@selector(PLVLWChatroomViewController_willShowInteractView)]) {
        [self.delegate PLVLWChatroomViewController_willShowInteractView];
    }
}

@end
