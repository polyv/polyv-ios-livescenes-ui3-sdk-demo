//
//  PLVLWChatroomView.m
//  PolyvLiveScenesDemo
//
//  Created by Dhan on 2024/12/23.
//  Copyright © 2024 PLV. All rights reserved.
//

#import "PLVLWChatroomView.h"
#import "PLVLWBulletinTopView.h"
#import "PLVLWChatroomMessageView.h"
#import "PLVLWBottomToolAreaView.h"
#import "PLVLWKeyboardToolView.h"
#import "PLVLWSidebarWidgetView.h"
#import "PLVLWCommodityPushView.h"
#import "PLVLWInteractMoreView.h"
#import "PLVLWLinkMicApplyDialogView.h"
#import "PLVLWLinkMicApplyingView.h"
#import "PLVLWUtils.h"
#import "PLVLWChatroomViewModel.h"
#import "PLVRoomDataManager.h"
#import "PLVMultiLanguageManager.h"
#import "PLVLiveToast.h"
#import "PLVRewardDisplayManager.h"
#import "PLVLWChatroomPlaybackViewModel.h"
#import <PLVLiveScenesSDK/PLVLiveScenesSDK.h>

@interface PLVLWChatroomView () <
PLVSocketManagerProtocol,
PLVRoomDataManagerProtocol,
PLVLWChatroomViewModelProtocol,
PLVLWChatroomPlaybackDelegate,
PLVLWCommodityPushViewDelegate,
PLVLWChatroomPlaybackViewModelDelegate,
PLVLWKeyboardToolViewDelegate,
PLVLWChatroomMessageViewDelegate,
PLVLWBottomToolAreaViewDelegate,
PLVLWSidebarWidgetViewDelegate,
PLVLWInteractMoreViewDelegate,
PLVLWLinkMicApplyDialogViewDelegate,
PLVLWLinkMicApplyingViewDelegate
>
// TODO: 聊天顶部跑道消息
@property (nonatomic, strong) UILabel *topBarMessageLabel;
/// 打赏成功提示条幅
@property (nonatomic, strong) PLVRewardDisplayManager *rewardDisplayManager;
/// 条幅视图
@property (nonatomic, strong) UIView *rewardDisplayView;
// TODO: 聊天列表
@property (nonatomic, strong) PLVLWChatroomMessageView *messageView;
// TODO: 聊天室底部工具栏
@property (nonatomic, strong) PLVLWBottomToolAreaView *bottomToolView;
// 聊天室输入框
@property (nonatomic, strong) PLVLWKeyboardToolView *keyboardToolView;
// TODO: 弹窗卡片消息
@property (nonatomic, strong) UIView *cardMessageView;
@property (nonatomic, strong) PLVLWCommodityPushView *pushView;           // 商品推送视图
// TODO: 侧边栏互动
@property (nonatomic, strong) PLVLWSidebarWidgetView * sidebarWidgetView;
@property (nonatomic, strong) PLVLWInteractMoreView *interactMoreView;     // 侧边栏互动更多视图
@property (nonatomic, strong) UIImageView *receiveAQMessageImgView;
@property (nonatomic, assign) CGRect originWelcomeViewFrame;
/// 聊天室是否处于聊天回放状态，默认为NO
@property (nonatomic, assign) BOOL playbackEnable;
/// 聊天重放viewModel
@property (nonatomic, strong) PLVLWChatroomPlaybackViewModel *playbackViewModel;
/// 当前视频类型
@property (nonatomic, assign, readonly) PLVChannelVideoType videoType;
/// 输入框的Y坐标
@property (nonatomic, assign, readonly) CGFloat textViewAreaRectY;
/// 是否启用提问功能
@property (nonatomic, assign) BOOL enableQuiz;
/// 是否显示商品推送
@property (nonatomic, assign) BOOL showPushView;
/// 播放器显示区域rect
@property (nonatomic, assign) CGRect displayContentRect;
/// 连麦申请对话框
@property (nonatomic, strong) PLVLWLinkMicApplyDialogView *linkMicApplyDialogView;
/// 连麦申请中等待弹窗
@property (nonatomic, strong) PLVLWLinkMicApplyingView *linkMicApplyingView;
/// 当前连麦状态
@property (nonatomic, assign) PLVLinkMicStatus currentLinkMicStatus;
/// 是否竖屏布局
@property (nonatomic, assign) BOOL isPortraitMode;

#pragma mark -- 业务数据
@property (nonatomic, weak) PLVRoomDataManager *roomDataManager;
@property (nonatomic, weak) PLVLWChatroomViewModel *chatroomViewModel;
@property (nonatomic, assign) NSUInteger localLikeCount; // 本地点赞数量，用于区分自己的点赞还是别人的点赞，控制动画显示。
@property (nonatomic, strong) PLVLWBulletinTopView *bulletinTopView;
@property (nonatomic, copy) NSString *latestBulletinContent;
@property (nonatomic, assign) BOOL bulletinDismissedByUser;
@property (nonatomic, assign) BOOL bulletinHiddenByAskMode;
@property (nonatomic, assign) BOOL bottomToolBarVisible;

@end

@implementation PLVLWChatroomView {
    /// PLVSocketManager回调的执行队列
    dispatch_queue_t socketDelegateQueue;
}

#pragma mark - Private

- (void)plvlw_applyRoomDataConfigToKeyboardToolView {
    PLVRoomData *roomData = self.roomDataManager.roomData;
    if (!roomData) {
        return;
    }
    self.keyboardToolView.enableSendImage = !roomData.sendImageDisable;
}

- (void)plvlw_applyPlaybackInputDisabledState {
    if (self.videoType != PLVChannelVideoType_Playback) {
        return;
    }

    [self.bottomToolView changeCloseRoomStatus:YES];
    self.keyboardToolView.enabledKeyboardTool = NO;
    [self.keyboardToolView changePlaceholderText:PLVLocalizedString(@"聊天室暂时关闭")];
}

- (BOOL)plvlw_hasQuizMenuWithRoomData:(PLVRoomData *)roomData {
    for (PLVLiveVideoChannelMenu *menu in roomData.menuInfo.channelMenus) {
        if ([menu.menuType isEqualToString:@"quiz"]) {
            return YES;
        }
    }
    return NO;
}

/// 未布局完成时 bounds 可能为 0，同步父视图 layout 后再算子视图尺寸。
- (void)plvlw_layoutSuperviewIfWidthInvalid {
    if (CGRectGetWidth(self.bounds) >= 120 || !self.superview) {
        return;
    }
    [self.superview setNeedsLayout];
    [self.superview layoutIfNeeded];
}

- (void)dealloc {
    [self.chatroomViewModel clear];
    [NSObject cancelPreviousPerformRequestsWithTarget:self];
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

- (instancetype)initWithRoomDataManager:(PLVRoomDataManager *)roomDataManager chatRoomViewModel:(PLVLWChatroomViewModel *)viewModel {
    return [self initWithRoomDataManager:roomDataManager chatRoomViewModel:viewModel isPortraitMode:YES];
}

- (instancetype)initWithRoomDataManager:(PLVRoomDataManager *)roomDataManager
                      chatRoomViewModel:(PLVLWChatroomViewModel *)viewModel
                         isPortraitMode:(BOOL)isPortraitMode {
    self.roomDataManager = roomDataManager;
    self.chatroomViewModel = viewModel;
    self.isPortraitMode = isPortraitMode;

    self = [self initWithFrame:CGRectZero];
    if (self) {
        socketDelegateQueue = dispatch_get_global_queue(0, DISPATCH_QUEUE_PRIORITY_DEFAULT);
        [[PLVSocketManager sharedManager] addDelegate:self delegateQueue:socketDelegateQueue];
        [self.roomDataManager addDelegate:self delegateQueue:dispatch_get_main_queue()];
    }
    return self;
}

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        PLVRoomData *roomData = self.roomDataManager.roomData;
        self.playbackEnable = roomData.videoType == PLVChannelVideoType_Playback;

        if (self.videoType == PLVChannelVideoType_Live) { // 直播一定会显示聊天室
            [self.chatroomViewModel setupWithRoomDataManager:self.roomDataManager];
            [self.chatroomViewModel addDelegate:self delegateQueue:dispatch_get_main_queue()];
        } else {
            [self.chatroomViewModel setupWithRoomDataManager:self.roomDataManager];
        }

        self.backgroundColor = UIColor.clearColor;
        self.enableQuiz = NO;
        self.showPushView = NO;
        self.bottomToolBarVisible = YES;

        self.backgroundColor = UIColor.clearColor;
        [self addSubview:self.topBarMessageLabel];
        [self addSubview:self.messageView];
        [self addSubview:self.rewardDisplayView];
        [self addSubview:self.bottomToolView];
        [self addSubview:self.sidebarWidgetView];
        [self addSubview:self.cardMessageView];

        self.enableQuiz = [self plvlw_hasQuizMenuWithRoomData:roomData];
        if (self.videoType == PLVChannelVideoType_Live || self.enableQuiz) {
            [self.keyboardToolView addTextViewToParentView:self];
        }
        if (self.enableQuiz) {
            self.keyboardToolView.enableAskQuestion = self.enableQuiz;
            self.bottomToolView.enableAskQuestion = self.enableQuiz;
            [self addSubview:self.receiveAQMessageImgView];
        }

        for (PLVLiveVideoChannelMenu *menu in roomData.menuInfo.channelMenus) {
             if ([menu.menuType isEqualToString:@"buy"]) {
               self.bottomToolView.enableShoppingCart = YES;
            }
        }
        self.bottomToolView.enableLike = !roomData.sendLikeDisable;
        self.keyboardToolView.enableSendImage = !roomData.sendImageDisable;
        [self addObserver];
        [self setupBulletinTopView];
        // 设置回放按钮状态
        [self setupPlaybackButton];
        [self plvlw_applyPlaybackInputDisabledState];
    }
    return self;
}

- (void)layoutSubviews {
    [super layoutSubviews];

    CGFloat top = 8;
    CGFloat left = 12;
    CGFloat padding = 12;

    BOOL isVideoPortraitFullscreen = NO;
    if (!CGRectIsEmpty(self.displayContentRect)) {
        CGFloat rectWidth = CGRectGetWidth(self.displayContentRect);
        CGFloat rectHeight = CGRectGetHeight(self.displayContentRect);
        CGFloat rectOriginY = CGRectGetMinY(self.displayContentRect);
        CGFloat rectOriginX = CGRectGetMinX(self.displayContentRect);

        if (rectOriginX < 10 &&
            rectOriginY < 10 &&
            rectHeight > rectWidth) {
            isVideoPortraitFullscreen = YES;
        }
    }

    CGFloat contentStartTop = top;
    if (isVideoPortraitFullscreen) {
        contentStartTop = 90;
    }

    CGFloat bottomToolBarHeight = self.bottomToolBarVisible ? 36.0 : 0.0;
    CGRect keyboardViewRect = CGRectMake(left, self.bounds.size.height - bottomToolBarHeight, self.bounds.size.width - 2 * left, 36);
    self.bottomToolView.frame = keyboardViewRect;
    self.bottomToolView.hidden = !self.bottomToolBarVisible;
    [self.keyboardToolView updateTextViewFrame:keyboardViewRect];
    self.cardMessageView.frame = CGRectMake(self.bounds.size
                                            .width - padding - 104, CGRectGetMinY(keyboardViewRect) - padding - 204, 104, 204);
    CGFloat sideBarHeight = self.showPushView ? CGRectGetMinY(self.cardMessageView.frame) + self.pushView.visibleMinY - top - padding : CGRectGetMinY(keyboardViewRect) - top - padding;
    self.sidebarWidgetView.frame = CGRectMake(self.bounds.size.width - padding - 36, top, 36, sideBarHeight);

    CGRect referenceFrame = self.showPushView ? self.cardMessageView.frame : self.sidebarWidgetView.frame;
    CGFloat messageViewWidth = CGRectGetMinX(referenceFrame) - padding * 2;

    CGFloat bulletinTopViewHeight = 0;
    if (!self.bulletinTopView.hidden) {
        bulletinTopViewHeight = [self.bulletinTopView calculateHeightForWidth:messageViewWidth];
        CGRect bulletinFrame = CGRectMake(left, contentStartTop, messageViewWidth, bulletinTopViewHeight);
        self.bulletinTopView.frame = bulletinFrame;
    } else {
        CGRect bulletinFrame = self.bulletinTopView.frame;
        bulletinFrame.origin = CGPointMake(left, contentStartTop);
        bulletinFrame.size.width = messageViewWidth;
        self.bulletinTopView.frame = bulletinFrame;
    }

    CGFloat welcomeViewTop = contentStartTop;
    if (!self.bulletinTopView.hidden) {
        welcomeViewTop = contentStartTop + bulletinTopViewHeight + 4;
    }

    CGFloat topBarMessageLabelWidth = MIN(CGRectGetMinX(self.sidebarWidgetView.frame) - 12, [self.topBarMessageLabel.text boundingRectWithSize:CGSizeMake(CGFLOAT_MAX, 20) options:NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName: self.topBarMessageLabel.font} context:nil].size.width + 16);

    // 只有在topBarMessageLabel隐藏时才重新设置frame，避免在显示时被重置
    if (self.topBarMessageLabel.hidden) {
        self.topBarMessageLabel.frame = CGRectMake(-topBarMessageLabelWidth, welcomeViewTop, topBarMessageLabelWidth, 20);
        self.originWelcomeViewFrame = self.topBarMessageLabel.frame;
    } else {
        // 如果正在显示，只更新Y坐标，保持X坐标不变
        CGRect currentFrame = self.topBarMessageLabel.frame;
        self.topBarMessageLabel.frame = CGRectMake(currentFrame.origin.x, welcomeViewTop, currentFrame.size.width, currentFrame.size.height);
    }
    CGFloat contentStartY = CGRectGetMaxY(self.topBarMessageLabel.frame) + 4;

    self.rewardDisplayView.frame = CGRectMake(left, contentStartY, self.bounds.size.width - 2 * left, CGRectGetMinY(self.bottomToolView.frame) - contentStartY - 8);

    if (!self.keyboardToolView.keyboardActivated) {
        self.messageView.frame = CGRectMake(left, contentStartY, messageViewWidth, CGRectGetMinY(keyboardViewRect) - contentStartY - 12);
    }

    [self.messageView frameDidChange];

    [self bringSubviewToFront:self.bulletinTopView];
}

- (void)setupBulletinTopView {
    self.bulletinTopView = [[PLVLWBulletinTopView alloc] initWithFrame:CGRectZero];
    self.bulletinTopView.hidden = YES;
    __weak typeof(self) weakSelf = self;

    self.bulletinTopView.didTapBulletinContentBlock = ^(NSString *content) {
        weakSelf.bulletinDismissedByUser = YES;
        weakSelf.bulletinHiddenByAskMode = NO;
        if ([weakSelf.delegate respondsToSelector:@selector(chatroomView_didTapBulletinContentWithContent:)]) {
            [weakSelf.delegate chatroomView_didTapBulletinContentWithContent:content];
        }
    };

    self.bulletinTopView.didTapCloseButtonBlock = ^{
        weakSelf.bulletinDismissedByUser = YES;
        weakSelf.bulletinHiddenByAskMode = NO;
    };

    [self addSubview:self.bulletinTopView];
}

#pragma mark - Getter

- (PLVLWKeyboardToolView *)keyboardToolView {
    if (!_keyboardToolView) {
        _keyboardToolView = [[PLVLWKeyboardToolView alloc] init];
        _keyboardToolView.delegate = self;
        _keyboardToolView.messageView = self.messageView;
        [self plvlw_applyRoomDataConfigToKeyboardToolView];
    }
    return _keyboardToolView;
}

- (UILabel *)topBarMessageLabel {
    if (!_topBarMessageLabel) {
        _topBarMessageLabel = [[UILabel alloc] init];
        _topBarMessageLabel.text = @"小泡芙 正在去购买 秋冬外套";
        _topBarMessageLabel.textColor = UIColor.whiteColor;
        _topBarMessageLabel.font = [UIFont fontWithName:@"PingFangSC-Medium" size:14];
        _topBarMessageLabel.backgroundColor = UIColor.grayColor;
        _topBarMessageLabel.layer.masksToBounds = YES;
        _topBarMessageLabel.layer.cornerRadius = 10;
        _topBarMessageLabel.textAlignment = NSTextAlignmentCenter;
        _topBarMessageLabel.numberOfLines = 1;
        _topBarMessageLabel.hidden = YES;
    }
    return _topBarMessageLabel;
}

- (PLVLWChatroomMessageView *)messageView {
    if (!_messageView) {
        _messageView = [[PLVLWChatroomMessageView alloc] initWithRoomData:self.roomDataManager.roomData chatRoomViewModel:self.chatroomViewModel];
        _messageView.delegate = self;
    }
    return _messageView;
}

- (UIView *)cardMessageView {
    if (!_cardMessageView) {
        _cardMessageView = [[UIView alloc] init];
        _cardMessageView.backgroundColor = [UIColor clearColor];
    }
    return _cardMessageView;
}

- (PLVLWBottomToolAreaView *)bottomToolView {
    if (!_bottomToolView) {
        _bottomToolView = [[PLVLWBottomToolAreaView alloc] init];
        _bottomToolView.delegate = self;
        _bottomToolView.likeCount = self.roomDataManager.roomData.likeCount;
    }
    return _bottomToolView;
}

- (PLVLWSidebarWidgetView *)sidebarWidgetView {
    if (!_sidebarWidgetView) {
        _sidebarWidgetView = [[PLVLWSidebarWidgetView alloc] init];
        _sidebarWidgetView.delegate = self;
    }
    return _sidebarWidgetView;
}

- (PLVLWInteractMoreView *)interactMoreView {
    if (!_interactMoreView) {
        _interactMoreView = [[PLVLWInteractMoreView alloc] initWithSheetHeight:282 sheetLandscapeWidth:282];
        _interactMoreView.delegate = self;
    }
    return _interactMoreView;
}

- (UIView *)rewardDisplayView {
    if (!_rewardDisplayView) {
        _rewardDisplayView = [[UIView alloc] init];
    }
    return _rewardDisplayView;
}

- (PLVLWCommodityPushView *)pushView {
    if (!_pushView) {
        _pushView = [[PLVLWCommodityPushView alloc] initWithRoomData:self.roomDataManager.roomData];
        _pushView.delegate = self;
    }
    return _pushView;
}

- (PLVRewardDisplayManager *)rewardDisplayManager{
    if (!_rewardDisplayManager) {
        _rewardDisplayManager = [[PLVRewardDisplayManager alloc] init];
        _rewardDisplayManager.superView = self.rewardDisplayView;
    }
    return _rewardDisplayManager;
}

- (PLVChannelVideoType)videoType {
    return self.roomDataManager.roomData.videoType;
}

- (CGFloat)textViewAreaRectY {
    return CGRectGetHeight(self.bounds) - 36;
}

#pragma mark - Public Method

- (void)updateDuration:(NSTimeInterval)duration {
    [self.playbackViewModel updateDuration:duration];
}

- (void)playbackTimeChanged {
    [self.playbackViewModel playbakTimeChanged];
}

- (void)playbackVideoInfoDidUpdated {
    // 清理上一场的数据
    [self.playbackViewModel clear];
    self.playbackViewModel = nil;
    [self.messageView updatePlaybackViewModel:nil];

    PLVRoomData *roomData = self.roomDataManager.roomData;
    BOOL hasPlaybackSessionId = [PLVFdUtil checkStringUseable:roomData.playbackSessionId];
    if (self.videoType == PLVChannelVideoType_Playback && hasPlaybackSessionId) {
        BOOL isReplayMode = roomData.menuInfo.chatPlaybackEnabled;
        self.playbackViewModel = [[PLVLWChatroomPlaybackViewModel alloc] initWithChannelId:roomData.channelId sessionId:roomData.playbackSessionId videoId:roomData.playbackVideoInfo.fileId isReplayMode:isReplayMode];
        self.playbackViewModel.delegate = self;
        [self.playbackViewModel addUIDelegate:self delegateQueue:dispatch_get_main_queue()];
        [self.messageView updatePlaybackViewModel:self.playbackViewModel];
        if (!isReplayMode) {
            [self.playbackViewModel loadMoreMessages];
        }
    }
}

- (void)sendProductClickedEvent:(PLVCommodityModel *)model {
    [self.pushView sendProductClickedEvent:model];
}

- (void)setupLikeAnimationWithCount:(NSInteger)likeCount {
    if (likeCount < 0) {
        return;
    }

    if (likeCount > self.localLikeCount) { // 其他人的点赞
        NSUInteger addLikeCount = MIN(likeCount - self.bottomToolView.likeCount, 5); // 新增的点赞（最多显示5次点赞动画）
        CGFloat duration = addLikeCount > 1 ? 0.3 : 0.0; // 新增的点赞数量超过两个，设一个动画间隔
        __weak typeof(self) weakSelf = self;
        for (NSUInteger i = 1; i <= addLikeCount; i++) {
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(i * duration * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                [weakSelf likeAnimation];
            });
        }
    }
    self.bottomToolView.likeCount = likeCount; // 设置点赞数量
}

- (void)leaveLiveRoom {
    [self.sidebarWidgetView leaveLiveRoom];
    [self.interactMoreView leaveLiveRoom];
}

- (void)updateLotteryWidgetViewInfo:(NSArray *)dataArray {
    if ([PLVFdUtil checkArrayUseable:dataArray]) {
        [self.sidebarWidgetView updateLotteryWidgetInfo:dataArray.firstObject];
        [self.interactMoreView updateLotteryWidgetInfo:dataArray.firstObject];
    } else {
        [self.sidebarWidgetView hideLotteryWidget];
        [self.interactMoreView hideLotteryWidget];
    }
}


- (void)updateWelfareLotteryWidgetInfo:(NSDictionary *)dict {
    if ([PLVFdUtil checkDictionaryUseable:dict]) {
        [self.sidebarWidgetView updateWelfareLotteryWidgetInfo:dict];
        [self.interactMoreView updateWelfareLotteryWidgetInfo:dict];
    } else {
        [self.sidebarWidgetView hideWelfareLotteryWidget];
        [self.interactMoreView hideWelfareLotteryWidget];
    }
}

#pragma mark - Private Method

// 内联贝塞尔曲线计算方法
- (CGPoint)evaluateBezierAtTime:(CGFloat)t
                     startPoint:(CGPoint)startPoint
                       endPoint:(CGPoint)endPoint
                   controlPoint1:(CGPoint)controlPoint1
                   controlPoint2:(CGPoint)controlPoint2 {
    // 三次贝塞尔曲线公式: B(t) = (1-t)³P₀ + 3(1-t)²tP₁ + 3(1-t)t²P₂ + t³P₃
    CGFloat oneMinusT = 1.0 - t;
    CGFloat oneMinusTSquared = oneMinusT * oneMinusT;
    CGFloat oneMinusTCubed = oneMinusTSquared * oneMinusT;
    CGFloat tSquared = t * t;
    CGFloat tCubed = tSquared * t;

    CGPoint result;
    result.x = oneMinusTCubed * startPoint.x
             + 3 * oneMinusTSquared * t * controlPoint1.x
             + 3 * oneMinusT * tSquared * controlPoint2.x
             + tCubed * endPoint.x;

    result.y = oneMinusTCubed * startPoint.y
             + 3 * oneMinusTSquared * t * controlPoint1.y
             + 3 * oneMinusT * tSquared * controlPoint2.y
             + tCubed * endPoint.y;

    return result;
}

- (void)likeAnimation {
    CGRect originRect = [self.bottomToolView.likeCountLabel convertRect:self.bottomToolView.likeCountLabel.bounds toView:self];
    NSArray *imageNames = @[@"plvlw_chatroom_like_icon1",@"plvlw_chatroom_like_icon2",@"plvlw_chatroom_like_icon3",
          @"plvlw_chatroom_like_icon4",@"plvlw_chatroom_like_icon5",@"plvlw_chatroom_like_icon6",
          @"plvlw_chatroom_like_icon7",@"plvlw_chatroom_like_icon8",@"plvlw_chatroom_like_icon9",@"plvlw_chatroom_like_icon10"];
    NSString *imageName = imageNames[rand() % imageNames.count];
    UIImage *image = [PLVLWUtils imageForWatchResource:imageName];
    UIImageView *imageView = [[UIImageView alloc] initWithImage:image];

    // 随机缩放比例 (0.7-1.0)，类似Android实现
    CGFloat scale = (arc4random() % 4 + 7) / 10.0;
    CGFloat width = image.size.width * scale;
    CGFloat height = image.size.height * scale;
    imageView.frame = CGRectMake(originRect.origin.x + 3, originRect.origin.y, width, height);
    [self insertSubview:imageView aboveSubview:self.messageView];

    // 设置贝塞尔曲线路径点，保持原有终点逻辑
    CGPoint startPoint = CGPointMake(originRect.origin.x + 3, originRect.origin.y);

    // 控制点1：在起点附近，稍微向左上方偏移
    CGFloat control1X = originRect.origin.x + 3 - (arc4random() % 80) - 20; // 起点左侧20-100像素
    CGFloat control1Y = originRect.origin.y - (arc4random() % 100) - 30; // 起点上方30-130像素
    CGPoint controlPoint1 = CGPointMake(control1X, control1Y);

    // 控制点2：在终点附近，稍微向右上方偏移
    CGFloat finishX = originRect.origin.x - CGRectGetWidth(originRect) - round(arc4random() % 130);
    CGFloat finishY = originRect.origin.y - 200;
    CGFloat control2X = finishX + (arc4random() % 80) + 20; // 终点右侧20-100像素
    CGFloat control2Y = finishY - (arc4random() % 100) - 30; // 终点上方30-130像素
    CGPoint controlPoint2 = CGPointMake(control2X, control2Y);

    // 保持原有终点逻辑
    CGPoint endPoint = CGPointMake(finishX, finishY);

    // 创建贝塞尔曲线动画
    CAKeyframeAnimation *bezierAnimation = [CAKeyframeAnimation animationWithKeyPath:@"position"];
    bezierAnimation.duration = 2.0; // 与Android保持一致

    // 生成贝塞尔曲线路径上的关键点
    NSMutableArray *keyPoints = [NSMutableArray array];
    for (int i = 0; i <= 60; i++) { // 60个关键点，确保曲线平滑
        CGFloat t = i / 60.0;
        CGPoint point = [self evaluateBezierAtTime:t
                                        startPoint:startPoint
                                          endPoint:endPoint
                                      controlPoint1:controlPoint1
                                      controlPoint2:controlPoint2];
        [keyPoints addObject:[NSValue valueWithCGPoint:point]];
    }
    bezierAnimation.values = keyPoints;
    bezierAnimation.timingFunction = [CAMediaTimingFunction functionWithName:kCAMediaTimingFunctionLinear];

    // 缩放动画：从0.5到1.0，类似Android实现
    CAKeyframeAnimation *scaleAnimation = [CAKeyframeAnimation animationWithKeyPath:@"transform.scale"];
    scaleAnimation.duration = 2.0;
    scaleAnimation.values = @[@0.5, @0.7];
    scaleAnimation.timingFunction = [CAMediaTimingFunction functionWithName:kCAMediaTimingFunctionEaseOut];

    // 透明度动画：逐渐消失
    CAKeyframeAnimation *alphaAnimation = [CAKeyframeAnimation animationWithKeyPath:@"opacity"];
    alphaAnimation.duration = 2.0;
    alphaAnimation.values = @[@1.0, @0.3];
    alphaAnimation.timingFunction = [CAMediaTimingFunction functionWithName:kCAMediaTimingFunctionLinear];

    // 组合动画
    CAAnimationGroup *animationGroup = [CAAnimationGroup animation];
    animationGroup.animations = @[bezierAnimation, scaleAnimation, alphaAnimation];
    animationGroup.duration = 2.0;
    animationGroup.removedOnCompletion = NO;
    animationGroup.fillMode = kCAFillModeForwards;
    animationGroup.delegate = (id<CAAnimationDelegate>)self;

    [animationGroup setValue:imageView forKey:@"imageView"];

    [imageView.layer addAnimation:animationGroup forKey:@"like-particle-animation"];
}

#pragma mark - CAAnimationDelegate

- (void)animationDidStop:(CAAnimation *)anim finished:(BOOL)flag {
    if (flag) {
        UIImageView *imageView = [anim valueForKey:@"imageView"];
        if (imageView) {
            [imageView removeFromSuperview];
        }
    }
}

#pragma mark - NSNotification

- (void)addObserver {
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(gotChatroomFunction:)
                                                 name:PLVChatroomFunctionGotNotification
                                               object:nil];
}

- (void)removeObserver {
    [[NSNotificationCenter defaultCenter] removeObserver:self
                                                    name:PLVChatroomFunctionGotNotification
                                                  object:nil];
}

- (void)gotChatroomFunction:(NSNotification *)notification {
    self.bottomToolView.enableLike = !self.roomDataManager.roomData.sendLikeDisable;
    [self plvlw_applyRoomDataConfigToKeyboardToolView];
}

#pragma mark - Override

- (UIView *)hitTest:(CGPoint)point withEvent:(UIEvent *)event {
    for (NSInteger i = self.subviews.count - 1; i >= 0; i--) {
        UIView *childView = self.subviews[i];
        CGPoint childPoint = [self convertPoint:point toView:childView];
        UIView *fitView = [childView hitTest:childPoint withEvent:event];
        if (fitView == self.rewardDisplayView) {
            for (NSInteger j = self.messageView.subviews.count - 1; j >= 0; j--) {
                UIView *grandChildren = self.messageView.subviews[j];
                CGPoint grandChildrenPoint = [self convertPoint:point toView:grandChildren];
                fitView = [grandChildren hitTest:grandChildrenPoint withEvent:event];
                if (fitView) {
                    return fitView;
                }
            }
        } else if (fitView == self.cardMessageView) {
            for (NSInteger j = self.cardMessageView.subviews.count - 1; j >= 0; j--) {
                UIView *grandChildren = self.cardMessageView.subviews[j];
                CGPoint grandChildrenPoint = [self convertPoint:point toView:grandChildren];
                fitView = [grandChildren hitTest:grandChildrenPoint withEvent:event];
                if (fitView) {
                    return fitView;
                }
            }
            for (NSInteger j = self.messageView.subviews.count - 1; j >= 0; j--) {
                UIView *grandChildren = self.messageView.subviews[j];
                CGPoint grandChildrenPoint = [self convertPoint:point toView:grandChildren];
                fitView = [grandChildren hitTest:grandChildrenPoint withEvent:event];
                if (fitView) {
                    return fitView;
                }
            }
            for (NSInteger j = self.sidebarWidgetView.subviews.count - 1; j >= 0; j--) {
                UIView *grandChildren = self.sidebarWidgetView.subviews[j];
                CGPoint grandChildrenPoint = [self convertPoint:point toView:grandChildren];
                fitView = [grandChildren hitTest:grandChildrenPoint withEvent:event];
                if (fitView) {
                    return fitView;
                }
            }
        }
        if (fitView) {
            return fitView;
        }
    }

    return self;
}

#pragma mark - PLVRoomDataManagerProtocol

- (void)roomDataManager_didLikeCountChanged:(NSUInteger)likeCount {
    [self setupLikeAnimationWithCount:self.roomDataManager.roomData.likeCount];
}

- (void)roomDataManager_didMenuInfoChanged:(PLVLiveVideoChannelMenuInfo *)menuInfo {
    for (PLVLiveVideoChannelMenu *menu in menuInfo.channelMenus) {
        if ([menu.menuType isEqualToString:@"buy"]) {
            self.bottomToolView.enableShoppingCart = YES;
        }
    }

    // 房间信息变更时，重新检查并设置回放按钮状态
    [self setupPlaybackButton];

    [self plvlw_applyRoomDataConfigToKeyboardToolView];
}

- (void)roomDataManager_didPlaybackListEnableChanged:(BOOL)playbackListEnable {
    [self setupPlaybackButton];
}

#pragma mark - PLVLWChatroomViewModelProtocol
- (void)chatroomManager_didReceiveAnswerMessage {
    if (self.keyboardToolView.keyboardToolMode == PLVLWKeyboardToolModeNormal) {
        BOOL hiddenMessageImgView = NO;
        NSArray *dataArray = self.chatroomViewModel.privateChatArray;
        // 私聊消息 如果第一条为自己创建的本地消息
        if ([PLVFdUtil checkArrayUseable:dataArray] && dataArray.count == 1) {
            PLVChatModel *firstChatModel = dataArray.firstObject;
            if (![PLVFdUtil checkStringUseable:firstChatModel.user.userId]) {
                hiddenMessageImgView = YES;
            }
        }

        self.receiveAQMessageImgView.hidden = hiddenMessageImgView;
    }
}

- (void)chatroomManager_loadImageEmotionSuccess:(NSArray<NSDictionary *> *)dictArray {
    self.keyboardToolView.imageEmotions = dictArray;
}

- (void)chatroomManager_loadImageEmotionFailure {
    [PLVLWUtils showHUDWithTitle:PLVLocalizedString(@"图片表情数据获取失败") detail:@"" view:self];
}

- (void)chatroomManager_rewardSuccess:(NSDictionary *)modelDict {
    // 礼物动效在横屏由 PLVLWHomeView 统一渲染（且已做顶部/底部间距适配）
    BOOL fullscreen = [UIScreen mainScreen].bounds.size.width > [UIScreen mainScreen].bounds.size.height;
    if (fullscreen) {
        return;
    }
    NSInteger num = [modelDict[@"goodNum"] integerValue];
    NSString *unick = modelDict[@"unick"];
    PLVRewardGoodsModel *model = [PLVRewardGoodsModel modelWithSocketObject:modelDict];
    if (self.delegate && [self.delegate respondsToSelector:@selector(chatroomView_willShowInteractView)]) {
        [self.delegate chatroomView_willShowInteractView];
    }
    NSDictionary *rewardUser = PLV_SafeDictionaryForDictKey(modelDict, @"rewardUser");
    [self.rewardDisplayManager addGoodsShowWithModel:model goodsNum:num personName:unick
                                      userLevels:[PLVUserLevel levelsWithValue:rewardUser[@"userLevels"]]];
}

- (void)chatroomManager_loadRewardEnable:(BOOL)rewardEnable payWay:(NSString * _Nullable)payWay rewardModelArray:(NSArray *_Nullable)modelArray pointUnit:(NSString * _Nullable)pointUnit {
    self.bottomToolView.enableReward = rewardEnable;
    if (self.delegate && [self.delegate respondsToSelector:@selector(chatroomView_loadRewardEnable:payWay:rewardModelArray:pointUnit:)]) {
        dispatch_async(dispatch_get_main_queue(), ^{
            [self.delegate chatroomView_loadRewardEnable:rewardEnable payWay:payWay rewardModelArray:modelArray pointUnit:pointUnit];
        });
    }
}

- (void)chatroomManager_showDelayRedpackWithType:(PLVRedpackMessageType)type delayTime:(NSInteger)delayTime {
    if (type != PLVRedpackMessageTypeAliPassword) {
        return;
    }
    if (self.delegate && [self.delegate respondsToSelector:@selector(chatroomView_willShowInteractView)]) {
        [self.delegate chatroomView_willShowInteractView];
    }
    [self.sidebarWidgetView showWithRedpackMessageType:type delayTime:delayTime];
    [self.interactMoreView showWithRedpackMessageType:type delayTime:delayTime];

    if (self.delegate && [self.delegate respondsToSelector:@selector(chatroomView_showDelayRedpackWithType:delayTime:)]) {
        [self.delegate chatroomView_showDelayRedpackWithType:type delayTime:delayTime];
    }
}

- (void)chatroomManager_hideDelayRedpack {
    [self.sidebarWidgetView hideRedPacket];
    [self.interactMoreView hideRedPacket];
    if (self.delegate && [self.delegate respondsToSelector:@selector(chatroomView_hideDelayRedpack)]) {
        [self.delegate chatroomView_hideDelayRedpack];
    }
}

- (void)chatroomManager_didLoginRestrict {
    if (self.delegate && [self.delegate respondsToSelector:@selector(chatroomView_didLoginRestrict)]) {
        [self.delegate chatroomView_didLoginRestrict];
    }
}

- (void)chatroomManager_closeRoom:(BOOL)closeRoom {
    dispatch_async(dispatch_get_main_queue(), ^{
        if (self.videoType == PLVChannelVideoType_Playback) {
            [self plvlw_applyPlaybackInputDisabledState];
            return;
        }
        [self.bottomToolView changeCloseRoomStatus:closeRoom];
        self.keyboardToolView.enabledKeyboardTool = !closeRoom;
        [self.keyboardToolView changePlaceholderText:closeRoom ? PLVLocalizedString(@"聊天室已关闭") : PLVLocalizedString(@"聊一聊")];
    });
}

- (void)chatroomManager_focusMode:(BOOL)focusMode {
    dispatch_async(dispatch_get_main_queue(), ^{
        if (self.videoType == PLVChannelVideoType_Playback) {
            [self plvlw_applyPlaybackInputDisabledState];
            return;
        }
        self.keyboardToolView.enabledKeyboardTool = !focusMode;
        [self.keyboardToolView changePlaceholderText:focusMode ? PLVLocalizedString(@"当前为专注模式") : PLVLocalizedString(@"聊一聊")];
    });
}

- (void)chatroomManager_checkRedpackStateResult:(PLVRedpackState)state chatModel:(PLVChatModel *)model {
    if (self.delegate && [self.delegate respondsToSelector:@selector(chatroomView_checkRedpackStateResult:chatModel:)]) {
        [self.delegate chatroomView_checkRedpackStateResult:state chatModel:model];
    }
}

- (void)chatroomManager_startCardPush:(BOOL)start pushInfo:(NSDictionary *)pushDict {
    if (start && self.delegate && [self.delegate respondsToSelector:@selector(chatroomView_willShowInteractView)]) {
        [self.delegate chatroomView_willShowInteractView];
    }
    [self.sidebarWidgetView startCardPush:start cardPushInfo:pushDict];
    [self.interactMoreView startCardPush:start cardPushInfo:pushDict];
}


#pragma mark - PLVLWChatroomPlaybackDelegate
- (NSTimeInterval)currentPlaybackTimeForChatroomPlaybackViewModel:(PLVLWChatroomPlaybackViewModel *)viewModel {
    if (self.delegate &&
        [self.delegate respondsToSelector:@selector(chatroomView_currentPlaybackTime)]) {
        return [self.delegate chatroomView_currentPlaybackTime];
    }

    return 0;
}

- (void)didReceiveSpeakTopMessageChatModel:(PLVChatModel *)model
                            showPinMsgView:(BOOL)show
                 chatroomPlaybackViewModel:(PLVLWChatroomPlaybackViewModel *)viewModel {
    if (self.delegate &&
        [self.delegate respondsToSelector:@selector(chatroomView_receiveSpeakTopMessageChatModel:showPinMsgView:)]) {
        [self.delegate chatroomView_receiveSpeakTopMessageChatModel:model showPinMsgView:show];
    }
}

- (void)didReceiveDanmuContent:(NSString *)content chatroomPlaybackViewModel:(PLVLWChatroomPlaybackViewModel *)viewModel {
    if (self.delegate &&
        [self.delegate respondsToSelector:@selector(chatroomView_receivePlaybackDanmu:)]) {
        [self.delegate chatroomView_receivePlaybackDanmu:content];
    }
}

#pragma mark - PLVLWChatroomPlaybackViewModelDelegate
- (void)loadMessageInfoSuccess:(BOOL)success playbackViewModel:(PLVLWChatroomPlaybackViewModel *)viewModel {
    NSString *content = success ? PLVLocalizedString(@"聊天室重放功能已开启，将会显示历史消息") : PLVLocalizedString(@"回放消息正在准备中，可稍等刷新查看");
    [PLVLiveToast showToastWithMessage:content inView:self afterDelay:5.0];
}

#pragma mark 显示欢迎语
- (void)chatroomManager_loginUsers:(NSArray <PLVChatUser *> * _Nullable )userArray {
    if (!self.bottomToolBarVisible) {
        return;
    }

    NSString *string = @"";
    if (!userArray) {
        string = self.roomDataManager.roomData.roomUser.viewerName;
    }

    if (userArray && [userArray count] > 0) {
        if ([userArray count] >= 10) {
            NSMutableString *mutableString = [[NSMutableString alloc] init];
            for (int i = 0; i < 3; i++) {
                PLVChatUser *user = userArray[i];
                if (user.userName && user.userName.length > 0) {
                    [mutableString appendFormat:@"%@、", user.userName];
                }
            }
            if (mutableString.length > 1) {
                string = [[mutableString copy] substringToIndex:mutableString.length - 1];
                string = [NSString stringWithFormat:PLVLocalizedString(@"%@等%zd人"), string, [userArray count]];
            }
        } else {
            PLVChatUser *user = userArray[0];
            string = user.userName;
        }
    }

    if (string.length > 0) {
        NSString *welcomeMessage = [self createWelcomeMessageWithUserName:string];
        [self showWelcomeWithMessage:welcomeMessage];
    } else {
        // 即使没有用户名，也显示通用欢迎语
        NSString *welcomeMessage = PLVLocalizedString(@"欢迎进入直播间");
        [self showWelcomeWithMessage:welcomeMessage];
    }
}

- (NSString *)createWelcomeMessageWithUserName:(NSString *)userName {
    CGFloat availableWidth = CGRectGetMinX(self.sidebarWidgetView.frame) - 24; // 12px左右边距
    if (availableWidth <= 0) {
        availableWidth = self.bounds.size.width - 24; // 备用宽度：当前view宽度减去边距
    }

    NSString *baseWelcome = PLVLocalizedString(@"欢迎");
    NSString *suffix = PLVLocalizedString(@"进入直播间");

    UIFont *font = [UIFont fontWithName:@"PingFangSC-Medium" size:14];
    CGFloat baseWidth = [baseWelcome boundingRectWithSize:CGSizeMake(CGFLOAT_MAX, 20)
                                                   options:NSStringDrawingUsesLineFragmentOrigin
                                                attributes:@{NSFontAttributeName: font}
                                                   context:nil].size.width;
    CGFloat suffixWidth = [suffix boundingRectWithSize:CGSizeMake(CGFLOAT_MAX, 20)
                                                options:NSStringDrawingUsesLineFragmentOrigin
                                             attributes:@{NSFontAttributeName: font}
                                                context:nil].size.width;

    CGFloat reservedWidth = baseWidth + suffixWidth + 20; // 20px为空格和边距
    CGFloat userNameMaxWidth = availableWidth - reservedWidth;

    NSString *displayUserName = userName;

    if (userNameMaxWidth > 0) {
        CGFloat userNameWidth = [userName boundingRectWithSize:CGSizeMake(CGFLOAT_MAX, 20)
                                                       options:NSStringDrawingUsesLineFragmentOrigin
                                                    attributes:@{NSFontAttributeName: font}
                                                       context:nil].size.width;

        if (userNameWidth > userNameMaxWidth) {
            NSInteger maxLength = (NSInteger)(userName.length * userNameMaxWidth / userNameWidth);
            maxLength = MAX(1, maxLength - 1);

            if (maxLength < userName.length) {
                displayUserName = [[userName substringToIndex:maxLength] stringByAppendingString:@"..."];
            }
        }
    } else {
        if (userName.length > 3) {
            displayUserName = [[userName substringToIndex:3] stringByAppendingString:@"..."];
        }
    }

    NSString *welcomeMessage = [NSString stringWithFormat:@"%@ %@ %@", baseWelcome, displayUserName, suffix];

    return welcomeMessage;
}

- (void)showWelcomeWithMessage:(NSString *)welcomeMessage {
    if (!self.bottomToolBarVisible) {
        return;
    }

    [self plvlw_layoutSuperviewIfWidthInvalid];
    if (!self.topBarMessageLabel.hidden) {
        [self shutdownWelcomeView];
    }

    self.topBarMessageLabel.hidden = NO;
    CGFloat duration = 2.0;
    self.topBarMessageLabel.text = welcomeMessage;

    CGFloat top = 8;
    CGFloat left = 12;
    CGFloat padding = 12;

    BOOL isVideoPortraitFullscreen = NO;
    if (!CGRectIsEmpty(self.displayContentRect)) {
        CGFloat rectWidth = CGRectGetWidth(self.displayContentRect);
        CGFloat rectHeight = CGRectGetHeight(self.displayContentRect);
        CGFloat rectOriginY = CGRectGetMinY(self.displayContentRect);
        CGFloat rectOriginX = CGRectGetMinX(self.displayContentRect);

        if (rectOriginX < 10 &&
            rectOriginY < 10 &&
            rectHeight > rectWidth) {
            isVideoPortraitFullscreen = YES;
        }
    }

    CGFloat contentStartTop = top;
    if (isVideoPortraitFullscreen) {
        contentStartTop = 90;
    }

    CGFloat welcomeViewTop = contentStartTop;
    if (!self.bulletinTopView.hidden) {
        CGRect referenceFrame = self.showPushView ? self.cardMessageView.frame : self.sidebarWidgetView.frame;
        CGFloat messageViewWidth = CGRectGetMinX(referenceFrame) - padding * 2;
        CGFloat bulletinTopViewHeight = [self.bulletinTopView calculateHeightForWidth:messageViewWidth];
        welcomeViewTop = contentStartTop + bulletinTopViewHeight + 4;
    }

    CGFloat textWidth = [self.topBarMessageLabel.text boundingRectWithSize:CGSizeMake(CGFLOAT_MAX, 20) options:NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName: self.topBarMessageLabel.font} context:nil].size.width + 16;
    CGFloat minWidth = 100; // 最小宽度

    if (CGRectGetMinX(self.sidebarWidgetView.frame) <= 0) {
        // 使用备用宽度计算，最大宽度为当前view宽度减去边距
        CGFloat maxWidth = self.bounds.size.width - 24; // 当前view宽度减去边距
        CGFloat topBarMessageLabelWidth = MAX(minWidth, MIN(maxWidth, textWidth));
        self.topBarMessageLabel.frame = CGRectMake(-topBarMessageLabelWidth, welcomeViewTop, topBarMessageLabelWidth, 20);
    } else {
        // 最大宽度为侧边栏左侧位置减去边距
        CGFloat availableWidth = CGRectGetMinX(self.sidebarWidgetView.frame) - 12;
        CGFloat topBarMessageLabelWidth = MAX(minWidth, MIN(availableWidth, textWidth));
        self.topBarMessageLabel.frame = CGRectMake(-topBarMessageLabelWidth, welcomeViewTop, topBarMessageLabelWidth, 20);
    }

    self.originWelcomeViewFrame = self.topBarMessageLabel.frame;
    [UIView animateWithDuration:1.0 animations:^{
       CGRect newFrame = self.topBarMessageLabel.frame;
       newFrame.origin.x = 12;
       self.topBarMessageLabel.frame = newFrame;
    }];

    SEL shutdownWelcomeView = @selector(shutdownWelcomeView);
    [NSObject cancelPreviousPerformRequestsWithTarget:self selector:shutdownWelcomeView object:nil];
    [self performSelector:shutdownWelcomeView withObject:nil afterDelay:duration];
}

- (void)shutdownWelcomeView {
    self.topBarMessageLabel.hidden = YES;
    self.topBarMessageLabel.frame = self.originWelcomeViewFrame;
}

#pragma mark PLVSocketManagerProtocol

- (void)socketMananger_didReceiveEvent:(NSString *)event
                              subEvent:(NSString *)subEvent
                                  json:(NSString *)jsonString
                            jsonObject:(id)object {
    PLVRoomData *roomData = self.roomDataManager.roomData;
    if ([event isEqualToString:@"product"]) {
        if ([subEvent isEqualToString:@"PRODUCT_CLICK_TIMES"]) {
            NSDictionary *jsonDict = (NSDictionary *)object;
            if ([PLVFdUtil checkDictionaryUseable:jsonDict]) {
                [self.pushView updateProductClickTimes:jsonDict];
            }
        }
    }
}

- (void)socketMananger_didReceiveMessage:(NSString *)subEvent
                                    json:(NSString *)jsonString
                              jsonObject:(id)object {
    NSDictionary *jsonDict = (NSDictionary *)object;
    if (![jsonDict isKindOfClass:[NSDictionary class]]) {
        return;
    }

    if ([subEvent isEqualToString:@"BULLETIN"]) {
        plv_dispatch_main_async_safe(^{
            [self bulletinEvent:jsonDict];
        })
    } else if ([subEvent isEqualToString:@"PRODUCT_MESSAGE"]) {
        plv_dispatch_main_async_safe(^{
            [self productMessageEvent:jsonDict];
        })
    }
}

- (void)bulletinEvent:(NSDictionary *)jsonDict {
    if (self.videoType == PLVChannelVideoType_Playback) {
        self.latestBulletinContent = nil;
        self.bulletinDismissedByUser = NO;
        self.bulletinHiddenByAskMode = NO;
        self.bulletinTopView.hidden = YES;
        [self setNeedsLayout];
        return;
    }

    NSString *content = PLV_SafeStringForDictKey(jsonDict, @"content");
    BOOL isTop = PLV_SafeBoolForDictKey(jsonDict, @"isTop");

    if ([PLVFdUtil checkStringUseable:content] && isTop) {
        self.latestBulletinContent = content;
        self.bulletinDismissedByUser = NO;
        [self plvlw_updateBulletinVisibilityByMode];
    } else if (!isTop) {
        self.latestBulletinContent = nil;
        self.bulletinDismissedByUser = NO;
        self.bulletinHiddenByAskMode = NO;
        self.bulletinTopView.hidden = YES;
        [self setNeedsLayout];
        [self layoutIfNeeded];
    }
}

- (void)productMessageEvent:(NSDictionary *)jsonDict {
    NSInteger status = PLV_SafeIntegerForDictKey(jsonDict, @"status");
    if (status == 9) {
        NSDictionary *content = PLV_SafeDictionaryForDictKey(jsonDict, @"content");
        PLVCommodityModel *model = [PLVCommodityModel commodityModelWithDict:content];
        if (![PLVFdUtil checkStringUseable:model.productPushRule]) {
            return;
        }

        if (self.delegate && [self.delegate respondsToSelector:@selector(chatroomView_willShowInteractView)]) {
            [self.delegate chatroomView_willShowInteractView];
        }
        if ([model.productPushRule isEqualToString:@"smallCard"]) {
            [self.pushView setModel:model];
            [self.pushView reportTrackEvent];
            [self.pushView showOnView:self.cardMessageView initialFrame:self.cardMessageView.bounds];
        } else {
            [_pushView hide];
        }
    } else if (status == 3 || status == 2) { // 收到 删除/下架商品 消息时进行处理
        [ _pushView hide];
    } else if (status == 10) { // 收到 关闭商品列表 消息时进行处理
        NSDictionary *contentDict = PLV_SafeDictionaryForDictKey(jsonDict, @"content");
        NSString *enabledString = PLV_SafeStringForDictKey(contentDict, @"enabled");
        BOOL enabled = [enabledString isEqualToString:@"N"]?NO:YES;
        if (!enabled && _pushView) {
            [ _pushView hide];
        }

        // TODO: 更新商品库按钮
        self.bottomToolView.enableShoppingCart = NO;
    } else if (status == 5) { // 收到 商品信息变动 消息时进行处理
        NSDictionary *content = PLV_SafeDictionaryForDictKey(jsonDict, @"content");
        PLVCommodityModel *model = [PLVCommodityModel commodityModelWithDict:content];
        if (model.productId && self.pushView.model.productId && self.pushView.model.productId == model.productId) {
            [self.pushView setModel:model];
        }
    }
}

#pragma mark - PLVLWKeyboardToolViewDelegate
- (void)keyboardToolView:(PLVLWKeyboardToolView *)toolView popBoard:(BOOL)show {
    if (show) {
        [self.messageView forceHidePageControlView];
    } else {
        [self.messageView restorePageControlViewVisibility];
        [self setNeedsLayout];
        [self layoutIfNeeded];
    }
}

- (void)keyboardToolView:(PLVLWKeyboardToolView *)toolView sendText:(NSString *)text replyModel:(PLVChatModel *)replyModel {
    if (![PLVFdUtil checkStringUseable:text]) {
        return;
    }

    if (self.keyboardToolView.keyboardToolMode == PLVLWKeyboardToolModeNormal) {
        BOOL success = [self.chatroomViewModel sendSpeakMessage:text replyChatModel:replyModel];
        if (!success) {
            [PLVLWUtils showHUDWithTitle:PLVLocalizedString(@"消息发送失败") detail:@"" view:self];
        }
    } else if (self.keyboardToolView.keyboardToolMode == PLVLWKeyboardToolModeAskQuestion) {
        BOOL success = [self.chatroomViewModel sendQuesstionMessage:text];
        if (!success) {
            [PLVLWUtils showHUDWithTitle:PLVLocalizedString(@"消息发送失败") detail:@"" view:self];
        }
    }
}

- (void)keyboardToolView:(PLVLWKeyboardToolView *)toolView keyboardToolModeChanged:(PLVLWKeyboardToolMode)mode {
    if (mode == PLVLWKeyboardToolModeNormal &&
        self.messageView.messageViewType != PLVLWChatroomMessageViewTypeNormal) {
        [self.messageView switchMessageViewType:PLVLWChatroomMessageViewTypeNormal];
    } else if (mode == PLVLWKeyboardToolModeAskQuestion &&
               self.messageView.messageViewType != PLVLWChatroomMessageViewTypeAskQuestion) {
        [self.messageView switchMessageViewType:PLVLWChatroomMessageViewTypeAskQuestion];
    }
    [self.bottomToolView updateKeyboardToolMode:mode];
    self.receiveAQMessageImgView.hidden = YES;
    [self plvlw_updateBulletinVisibilityByMode];
}

- (void)keyboardToolView:(PLVLWKeyboardToolView *)toolView
      sendImageEmotionId:(NSString *)imageId
                imageUrl:(NSString *)imageUrl {
    BOOL success = [self.chatroomViewModel
                    sendImageEmotionId:imageId
                    imageUrl:imageUrl];
    if (!success) {
        [PLVLWUtils showHUDWithTitle:PLVLocalizedString(@"图片表情消息发送失败") detail:@"" view:self];
    }
}

- (void)keyboardToolViewWannaSendImage:(PLVLWKeyboardToolView *)toolView {
    if (self.delegate && [self.delegate respondsToSelector:@selector(chatroomView_wannaSendImage)]) {
        [self.delegate chatroomView_wannaSendImage];
    }
}

#pragma mark - PLVLWChatroomMessageViewDelegate

- (void)chatroomMessageView:(PLVLWChatroomMessageView *)messageView replyChatModel:(PLVChatModel *)replyModel {
    [self.keyboardToolView replyChatModel:replyModel];
}

- (void)chatroomMessageView:(PLVLWChatroomMessageView *)messageView messageViewTypeChanged:(PLVLWChatroomMessageViewType)type {
    if (type == PLVLWChatroomMessageViewTypeNormal && self.keyboardToolView.keyboardToolMode != PLVLWKeyboardToolModeNormal) {
        [self.keyboardToolView switchKeyboardToolMode:PLVLWKeyboardToolModeNormal];
        [self.bottomToolView updateKeyboardToolMode:PLVLWKeyboardToolModeNormal];
    } else if (type == PLVLWChatroomMessageViewTypeAskQuestion && self.keyboardToolView.keyboardToolMode != PLVLWKeyboardToolModeAskQuestion) {
        [self.keyboardToolView switchKeyboardToolMode:PLVLWKeyboardToolModeAskQuestion];
        [self.bottomToolView updateKeyboardToolMode:PLVLWKeyboardToolModeAskQuestion];
    }
    self.receiveAQMessageImgView.hidden = YES;
    [self plvlw_updateBulletinVisibilityByMode];
}

- (void)chatroomMessageView:(PLVLWChatroomMessageView *)messageView alertLongContentMessage:(PLVChatModel *)model {
    // TODO: 超长消息弹窗
    if (self.delegate &&
        [self.delegate respondsToSelector:@selector(chatroomView_alertLongContentMessage:)]) {
        [self.delegate chatroomView_alertLongContentMessage:model];
    }
}

- (void)chatroomMessageViewDidTapReward:(PLVLWChatroomMessageView *)messageView {
//    if (self.bottomToolView.enableReward) {
//        [self bottomToolAreaViewDidTapRewardButton:self.bottomToolView];
//    }
}

#pragma mark - PLVLWBottomToolAreaViewDelegate

- (void)bottomToolAreaViewDidTapChatButton:(PLVLWBottomToolAreaView *)bottomToolAreaView needShowEmoji:(BOOL)needShowEmoji {
    [self.keyboardToolView popBoardWithNeedShowEmoji:needShowEmoji];
}

- (void)bottomToolAreaView:(PLVLWBottomToolAreaView *)bottomToolAreaView didChangeKeyboardType:(PLVLWKeyboardToolMode)keyboardType {
    if (keyboardType == PLVLWKeyboardToolModeNormal &&
        self.messageView.messageViewType != PLVLWChatroomMessageViewTypeNormal) {
        [self.messageView switchMessageViewType:PLVLWChatroomMessageViewTypeNormal];
    } else if (keyboardType == PLVLWKeyboardToolModeAskQuestion &&
               self.messageView.messageViewType != PLVLWChatroomMessageViewTypeAskQuestion) {
        [self.messageView switchMessageViewType:PLVLWChatroomMessageViewTypeAskQuestion];
    }
    [self.keyboardToolView switchKeyboardToolMode:keyboardType];
    self.receiveAQMessageImgView.hidden = YES;
    [self plvlw_updateBulletinVisibilityByMode];
}

- (void)bottomToolAreaViewDidTapMoreButton:(PLVLWBottomToolAreaView *)bottomToolAreaView {
    if (self.delegate && [self.delegate respondsToSelector:@selector(chatroomView_openMore)]) {
        [self.delegate chatroomView_openMore];
    }
}

- (void)bottomToolAreaViewDidTapLinkMicButton:(PLVLWBottomToolAreaView *)bottomToolAreaView {
    [self handleLinkMicButtonTappedFromLandscape];
}

- (void)handleLinkMicButtonTappedFromLandscape {
    // 如果当前已连麦，通知 delegate 显示底部连麦控制视图
    if (self.currentLinkMicStatus == PLVLinkMicStatus_Joined) {
        if (self.delegate && [self.delegate respondsToSelector:@selector(chatroomView_requestShowLinkMicControlView)]) {
            [self.delegate chatroomView_requestShowLinkMicControlView];
        }
        return;
    }

    // 如果当前处于申请中状态，直接显示等待弹窗；
    // 讲师邀请上麦(Inviting) 场景下，使用邀请预览视图，不复用“申请连麦中”弹窗
    if (self.currentLinkMicStatus == PLVLinkMicStatus_Waiting ||
        self.currentLinkMicStatus == PLVLinkMicStatus_ResponseWaiting ||
        self.currentLinkMicStatus == PLVLinkMicStatus_Joining) {
        [self showLinkMicApplyingView];
        return;
    }

    // 否则显示连麦申请对话框
    UIWindow *window = [UIApplication sharedApplication].keyWindow;
    if (window) {
        [self.linkMicApplyDialogView showInView:window];
    } else {
        [self.linkMicApplyDialogView showInView:self.superview];
    }
}

- (void)bottomToolAreaViewDidTapRewardButton:(PLVLWBottomToolAreaView *)bottomToolAreaView {
    if (self.delegate && [self.delegate respondsToSelector:@selector(chatroomView_openReward)]) {
        [self.delegate chatroomView_openReward];
    }
}

- (void)bottomToolAreaViewDidTapLikeButton:(PLVLWBottomToolAreaView *)bottomToolAreaView {
    self.localLikeCount = [self.bottomToolView.likeCountLabel.text integerValue] + 1;
    [self.chatroomViewModel sendLike];
    [self likeAnimation];
}

- (void)bottomToolAreaViewDidTapShoppingCartButton:(PLVLWBottomToolAreaView *)bottomToolAreaView {
    if (self.delegate && [self.delegate respondsToSelector:@selector(chatroomView_openShoppingCart)]) {
        [self.delegate chatroomView_openShoppingCart];
    }
}

- (void)bottomToolAreaViewDidTapPlaybackButton:(PLVLWBottomToolAreaView *)bottomToolAreaView {
    if (!self.bottomToolView.enablePlayback) {
        return;
    }

    if (self.delegate && [self.delegate respondsToSelector:@selector(chatroomView_openPlayback)]) {
        [self.delegate chatroomView_openPlayback];
    }
}

#pragma mark - PLVLWCommodityPushViewDelegate

- (void)PLVLWCommodityPushViewDidClickCommodityDetail:(PLVCommodityModel *)commodity {
    if (self.delegate && [self.delegate respondsToSelector:@selector(chatroomView_didClickCommodityDetail:)]) {
        [self.delegate chatroomView_didClickCommodityDetail:commodity];
    }
}

- (void)PLVLWCommodityPushViewDidClickExplained:(PLVCommodityModel *)commodity {
    if (self.delegate) {
        [self.delegate chatroomView_didClickCommodityExplained:commodity];
    }
}

- (void)PLVLWCommodityPushViewDidShowJobDetail:(NSDictionary *)data {

}

/// 商品库小卡片显示隐藏回调
- (void)PLVLWCommodityPushViewDidShow:(BOOL)show {
    self.showPushView = show;
    // 更新聊天区和互动区布局
    CGFloat top = 8;
    CGFloat left = 12;
    CGFloat padding = 12;

    CGFloat bottomToolBarHeight = self.bottomToolBarVisible ? 36.0 : 0.0;
    CGRect keyboardViewRect = CGRectMake(left, self.bounds.size.height - bottomToolBarHeight, self.bounds.size.width - 2 * left, 36);
    CGFloat sideBarHeight = self.showPushView ? CGRectGetMinY(self.cardMessageView.frame) + self.pushView.visibleMinY - top - padding : CGRectGetMinY(keyboardViewRect) - top - padding;
    self.sidebarWidgetView.frame = CGRectMake(self.bounds.size.width - padding - 36, top, 36, sideBarHeight);

    if (!self.keyboardToolView.keyboardActivated) {
        CGRect referenceFrame = self.showPushView ? self.cardMessageView.frame : self.sidebarWidgetView.frame;
        CGFloat messageViewWidth = CGRectGetMinX(referenceFrame) - padding * 2;
        CGFloat contentStartY = CGRectGetMaxY(self.topBarMessageLabel.frame) + 4;
        if (!self.bulletinTopView.hidden) {
            CGFloat bulletinTopViewHeight = [self.bulletinTopView calculateHeightForWidth:messageViewWidth];
            CGRect bulletinFrame = CGRectMake(left, top, messageViewWidth, bulletinTopViewHeight);
            self.bulletinTopView.frame = bulletinFrame;
        }
        self.messageView.frame = CGRectMake(left, contentStartY, messageViewWidth, CGRectGetMinY(keyboardViewRect) - contentStartY - 12);
    }

    [self.messageView frameDidChange];
}

#pragma mark - PLVLWSidebarWidgetViewDelegate

/// 点击卡片推送触发
- (void)PLVLWSidebarWidgetViewDidTapCardPush:(PLVLWSidebarWidgetView *)widgetView needOpenInteract:(NSDictionary *)dict {
    if (self.delegate && [self.delegate respondsToSelector:@selector(chatroomView_needOpenInteract:)]) {
        [self.delegate chatroomView_needOpenInteract:dict];
    }
}

/// 点击红包挂件触发
- (void)PLVLWSidebarWidgetViewDidTapRedPacket:(PLVLWSidebarWidgetView *)widgetView {

}

/// 点击抽奖挂件触发
- (void)PLVLWSidebarWidgetViewDidTapLottery:(PLVLWSidebarWidgetView *)widgetView eventName:(NSString *)eventName {
    if (self.delegate && [self.delegate respondsToSelector:@selector(chatroomView_emitInteractEvent:)]) {
        [self.delegate chatroomView_emitInteractEvent:eventName];
    }
}

/// 点击福利抽奖挂件触发
- (void)PLVLWSidebarWidgetViewDidTapWelfareLottery:(PLVLWSidebarWidgetView *)widgetView {
    if (self.delegate && [self.delegate respondsToSelector:@selector(chatroomView_wannaShowWelfareLottery)]) {
        [self.delegate chatroomView_wannaShowWelfareLottery];
    }
}

/// 点击问卷抽奖挂件触发
- (void)PLVLWSidebarWidgetViewDidTapQuestionnaire:(PLVLWSidebarWidgetView *)widgetView eventName:(NSString *)eventName {
    if (self.delegate && [self.delegate respondsToSelector:@selector(chatroomView_emitInteractEvent:)]) {
        [self.delegate chatroomView_emitInteractEvent:eventName];
    }
}

- (void)PLVLWSidebarWidgetViewDidTapMore:(PLVLWSidebarWidgetView *)widgetView {
    [self.interactMoreView showInView:self.superview];
}

#pragma mark PLVLWInteractMoreViewDelegate

/// 点击卡片推送触发
- (void)PLVLWInteractMoreViewDidTapCardPush:(PLVLWInteractMoreView *)moreView needOpenInteract:(NSDictionary *)dict {
    if (self.delegate && [self.delegate respondsToSelector:@selector(chatroomView_needOpenInteract:)]) {
        [self.delegate chatroomView_needOpenInteract:dict];
    }
}

/// 点击红包挂件触发
- (void)PLVLWInteractMoreViewDidTapRedPacket:(PLVLWInteractMoreView *)widgmoreViewetView {

}

/// 点击抽奖挂件触发
- (void)PLVLWInteractMoreViewDidTapLottery:(PLVLWInteractMoreView *)moreView eventName:(NSString *)eventName {
    if (self.delegate && [self.delegate respondsToSelector:@selector(chatroomView_emitInteractEvent:)]) {
        [self.delegate chatroomView_emitInteractEvent:eventName];
    }
}

/// 点击福利抽奖挂件触发
- (void)PLVLWInteractMoreViewDidTapWelfareLottery:(PLVLWInteractMoreView *)moreView {
    if (self.delegate && [self.delegate respondsToSelector:@selector(chatroomView_wannaShowWelfareLottery)]) {
        [self.delegate chatroomView_wannaShowWelfareLottery];
    }
}

/// 点击问卷抽奖挂件触发
- (void)PLVLWInteractMoreViewDidTapQuestionnaire:(PLVLWInteractMoreView *)moreView eventName:(NSString *)eventName {
    if (self.delegate && [self.delegate respondsToSelector:@selector(chatroomView_emitInteractEvent:)]) {
        [self.delegate chatroomView_emitInteractEvent:eventName];
    }
}

#pragma mark - 公告相关

- (void)showBulletinWithContent:(NSString *)content {
    if (self.videoType == PLVChannelVideoType_Playback) {
        self.bulletinTopView.hidden = YES;
        return;
    }

    [self plvlw_layoutSuperviewIfWidthInvalid];
    [self.bulletinTopView showBulletinWithContent:content];
}

- (void)plvlw_updateBulletinVisibilityByMode {
    if (self.videoType == PLVChannelVideoType_Playback) {
        self.bulletinTopView.hidden = YES;
        self.bulletinHiddenByAskMode = NO;
        [self setNeedsLayout];
        return;
    }

    // 判定策略：
    // - 只要 keyboardMode 或 messageViewType 任一为提问，就隐藏公告（避免提问页误显示公告）
    // - 仅当两者都回到 normal，才恢复公告（避免切换瞬态抖动）
    BOOL askMode = (self.keyboardToolView.keyboardToolMode == PLVLWKeyboardToolModeAskQuestion ||
                    self.messageView.messageViewType == PLVLWChatroomMessageViewTypeAskQuestion);
    if (askMode) {
        if (!self.bulletinTopView.hidden) {
            self.bulletinTopView.hidden = YES;
            self.bulletinHiddenByAskMode = YES;
            [self setNeedsLayout];
        }
        return;
    }

    if (self.bulletinHiddenByAskMode && !self.bulletinDismissedByUser &&
        [PLVFdUtil checkStringUseable:self.latestBulletinContent]) {
        self.bulletinHiddenByAskMode = NO;
        // 仅由提问模式临时隐藏时，切回聊天直接恢复可见，避免重复 show 触发额外刷新造成列表漂移。
        if (self.bulletinTopView.hidden) {
            self.bulletinTopView.hidden = NO;
            [self setNeedsLayout];
        }
    }
}

- (void)updateDisplayContentRect:(CGRect)displayContentRect {
    BOOL rectChanged = !CGRectEqualToRect(self.displayContentRect, displayContentRect);
    if (rectChanged) {
        self.displayContentRect = displayContentRect;
        [self setNeedsLayout];
        [self layoutIfNeeded];
    }
}

- (void)setBottomToolBarVisible:(BOOL)visible {
    if (_bottomToolBarVisible == visible) {
        return;
    }
    _bottomToolBarVisible = visible;
    self.bottomToolView.hidden = !visible;
    self.sidebarWidgetView.hidden = !visible;
    if (!visible) {
        [self.interactMoreView dismiss];
    }
    if (!visible) {
        [NSObject cancelPreviousPerformRequestsWithTarget:self selector:@selector(shutdownWelcomeView) object:nil];
        [self shutdownWelcomeView];
    }
    [self setNeedsLayout];
}

- (void)updateLinkMicButtonStatus:(PLVLinkMicStatus)linkMicStatus {
    // 保存当前连麦状态
    self.currentLinkMicStatus = linkMicStatus;

    if (self.bottomToolView && [self.bottomToolView respondsToSelector:@selector(updateLinkMicButtonStatus:)]) {
        [self.bottomToolView updateLinkMicButtonStatus:linkMicStatus];
    }

    // 根据连麦状态管理申请中等待弹窗
    // 讲师邀请上麦(Inviting) 时，使用邀请预览视图，不再展示“申请连麦中”弹窗
    if (linkMicStatus == PLVLinkMicStatus_Waiting ||
        linkMicStatus == PLVLinkMicStatus_ResponseWaiting ||
        linkMicStatus == PLVLinkMicStatus_Joining) {
        // 申请中相关状态：显示等待弹窗
        [self showLinkMicApplyingView];
    } else {
        // 其他状态（包含 Inviting）：隐藏等待弹窗
        [self hideLinkMicApplyingView];
    }
}

- (void)requestJoinLinkMic {
    if (self.delegate && [self.delegate respondsToSelector:@selector(chatroomView_requestJoinLinkMic)]) {
        [self.delegate chatroomView_requestJoinLinkMic];
    }
}

#pragma mark - PLVLWLinkMicApplyDialogViewDelegate

- (void)linkMicApplyDialogViewDidTapApply:(PLVLWLinkMicApplyDialogView *)dialogView {
    [self requestJoinLinkMic];
    // 显示申请中等待弹窗
    [self showLinkMicApplyingView];
}

- (void)linkMicApplyDialogViewDidTapCancel:(PLVLWLinkMicApplyDialogView *)dialogView {
    // 取消操作，无需处理
}

#pragma mark - Getter

- (PLVLWLinkMicApplyDialogView *)linkMicApplyDialogView {
    if (!_linkMicApplyDialogView) {
        _linkMicApplyDialogView = [[PLVLWLinkMicApplyDialogView alloc] init];
        _linkMicApplyDialogView.delegate = self;
    }
    return _linkMicApplyDialogView;
}

- (PLVLWLinkMicApplyingView *)linkMicApplyingView {
    if (!_linkMicApplyingView) {
        _linkMicApplyingView = [[PLVLWLinkMicApplyingView alloc] init];
        _linkMicApplyingView.delegate = self;
    }
    return _linkMicApplyingView;
}

#pragma mark - Private Methods

- (void)setupPlaybackButton {
    BOOL isPlaybackMode = (self.roomDataManager.roomData.videoType == PLVChannelVideoType_Playback);
    self.bottomToolView.enablePlayback = (self.isPortraitMode &&
                                          isPlaybackMode &&
                                          self.roomDataManager.roomData.playbackListEnable);
}

#pragma mark - PLVLWLinkMicApplyingViewDelegate

- (void)linkMicApplyingViewDidTapCancel:(PLVLWLinkMicApplyingView *)applyingView {
    // 取消连麦申请
    if (self.delegate && [self.delegate respondsToSelector:@selector(chatroomView_cancelRequestJoinLinkMic)]) {
        [self.delegate chatroomView_cancelRequestJoinLinkMic];
    }
}

- (void)linkMicApplyingViewDidTapClose:(PLVLWLinkMicApplyingView *)applyingView {
    // 仅关闭弹窗，不取消申请
}

#pragma mark - Private Methods

- (void)showLinkMicApplyingView {
    // 更新头像
    NSString *localAvatar = self.roomDataManager.roomData.roomUser.viewerAvatar;
    NSString *teacherAvatar = self.roomDataManager.roomData.menuInfo.coverImage;
    [self.linkMicApplyingView updateLocalAvatar:localAvatar teacherAvatar:teacherAvatar];

    // 显示弹窗
    UIWindow *window = [UIApplication sharedApplication].keyWindow;
    if (window) {
        [self.linkMicApplyingView showInView:window];
    } else {
        [self.linkMicApplyingView showInView:self.superview];
    }
}

- (void)hideLinkMicApplyingView {
    [self.linkMicApplyingView dismiss];
}

@end
