//
//  PLVLWChatroomMessageView.m
//  PolyvLiveScenesDemo
//
//  Created by Dhan on 2024/12/23.
//  Copyright © 2024 PLV. All rights reserved.
//

#import "PLVLWChatroomMessageView.h"
#import "PLVLWChatroomViewModel.h"
#import "PLVLWChatroomPlaybackViewModel.h"
#import "PLVLWChatroomAQMessageView.h"
#import "PLVLWChatCell.h"
#import "PLVLWLocalSystemMessageCell.h"
#import "PLVLWQuoteChatCell.h"
#import "PLVLWLongContentChatCell.h"
#import "PLVLWNewMessageView.h"
#import "PLVLWUtils.h"
#import "PLVLiveToast.h"
#import "PLVRoomData.h"
#import "PLVMultiLanguageManager.h"
#import <MJRefresh/MJRefresh.h>

static NSString *const PLVLWKEYPATH_CONTENTSIZE = @"contentSize";
static CGFloat KPLVLWPageControlWidth = 38.0;

@interface PLVLWChatroomMessageView ()<
UITableViewDelegate,
UITableViewDataSource,
UIScrollViewDelegate,
PLVLWChatroomViewModelProtocol,
PLVLWChatroomPlaybackViewModelDelegate
>

#pragma mark 数据

/// 数据源数目
@property (nonatomic, assign, readonly) NSInteger dataCount;

/// 聊天室是否处于聊天回放状态，默认为NO
@property (nonatomic, assign) BOOL playbackEnable;

/// 聊天重放viewModel
@property (nonatomic, strong) PLVLWChatroomPlaybackViewModel *playbackViewModel;

@property (nonatomic, assign) BOOL observingTableView;

@property (nonatomic, assign) PLVLWChatroomMessageViewType messageViewType;

/// 是否启用提问功能
@property (nonatomic, assign) BOOL enableQuiz;

/// 是否被外部强制隐藏pageControlView
@property (nonatomic, assign) BOOL pageControlViewForceHidden;

#pragma mark 业务数据

@property (nonatomic, weak) PLVRoomData *roomData;

@property (nonatomic, weak) PLVLWChatroomViewModel *chatroomViewModel;

#pragma mark UI

@property (nonatomic, strong) UIView *tableViewBackgroundView;

@property (nonatomic, strong) UIScrollView *scrollView;

@property (nonatomic, strong) CAGradientLayer *gradientLayer;

@property (nonatomic, strong) UITableView *tableView;

@property (nonatomic, strong) PLVLWChatroomAQMessageView *privateChatMessageView;
@property (nonatomic, strong) PLVLWNewMessageView *receiveNewMessageView;

/// 新消息数量计数
@property (nonatomic, assign) NSUInteger newMessageCount;

@property (nonatomic, strong) UIView *pageControlView;

@property (nonatomic, strong) CALayer *leftBackgroundLayer;

@property (nonatomic, strong) CALayer *rightBackgroundLayer;

@property (nonatomic, strong) CALayer *leftFillLayer;

@property (nonatomic, strong) CALayer *rightFillLayer;

@end

@implementation PLVLWChatroomMessageView

#pragma mark - [ Life Cycle ]

- (void)dealloc {
    [self removeObserveTableView];
}

- (BOOL)plvlw_hasQuizMenuWithRoomData:(PLVRoomData *)roomData {
    for (PLVLiveVideoChannelMenu *menu in roomData.menuInfo.channelMenus) {
        if ([menu.menuType isEqualToString:@"quiz"]) {
            return YES;
        }
    }
    return NO;
}

- (instancetype)initWithRoomData:(PLVRoomData *)roomData chatRoomViewModel:(PLVLWChatroomViewModel *)viewModel {
    self = [super init];
    if (self) {
        self.roomData = roomData;
        self.chatroomViewModel = viewModel;

        PLVRoomData *roomData = self.roomData;
        self.playbackEnable = roomData.videoType == PLVChannelVideoType_Playback;
        self.enableQuiz = [self plvlw_hasQuizMenuWithRoomData:roomData];
        if (!self.playbackEnable) {
            [self.chatroomViewModel addDelegate:self delegateQueue:dispatch_get_main_queue()];
        }

        [self addSubview:self.scrollView];
        [self.scrollView addSubview:self.tableViewBackgroundView];
        if (self.enableQuiz) {
            [self addSubview:self.pageControlView];
            [self.scrollView addSubview:self.privateChatMessageView];
            [self createPageControlView];
        }
        [self.tableViewBackgroundView addSubview:self.tableView];
        [self.tableViewBackgroundView addSubview:self.receiveNewMessageView];
        self.tableViewBackgroundView.layer.mask = self.gradientLayer;
        [self observeTableView];
    }
    return self;
}

- (void)layoutSubviews {
    [super layoutSubviews];

    CGSize scrollViewContentSize = CGSizeMake(CGRectGetWidth(self.bounds), CGRectGetHeight(self.scrollView.bounds));
    CGFloat scrollViewHeight = self.bounds.size.height;
    CGFloat scrollViewWidth = self.bounds.size.width;
    if (self.enableQuiz) {
        self.pageControlView.frame = CGRectMake(0, CGRectGetHeight(self.bounds) - 4, KPLVLWPageControlWidth * 2 + 4, 4);
        scrollViewHeight -= (self.pageControlView.frame.size.height + 8);
        self.leftBackgroundLayer.frame = CGRectMake(0, 0, KPLVLWPageControlWidth, CGRectGetHeight(self.pageControlView.bounds));
        self.rightBackgroundLayer.frame = CGRectMake(CGRectGetMaxX(self.leftBackgroundLayer.frame) + 4, 0, KPLVLWPageControlWidth, CGRectGetHeight(self.pageControlView.bounds));
        [self updatePageControlFrame];
        self.privateChatMessageView.frame = CGRectMake(scrollViewWidth, 0, scrollViewWidth, scrollViewHeight);
        scrollViewContentSize = CGSizeMake(scrollViewWidth * 2, scrollViewHeight);
    }
    self.scrollView.frame = CGRectMake(0, 0, self.bounds.size.width, scrollViewHeight);
    self.tableViewBackgroundView.frame = CGRectMake(0, 0, self.scrollView.bounds.size.width, self.scrollView.bounds.size.height);
    self.tableView.frame = self.tableViewBackgroundView.bounds;
    self.gradientLayer.frame = self.tableViewBackgroundView.bounds;
    self.scrollView.contentSize = scrollViewContentSize;
    self.receiveNewMessageView.frame = CGRectMake(0, CGRectGetHeight(self.tableViewBackgroundView.frame) - 25, 86, 25);
    self.chatroomViewModel.tableViewWidth = self.tableView.frame.size.width;
}

#pragma mark - [ Public Method ]

- (void)switchMessageViewType:(PLVLWChatroomMessageViewType)type {
    _messageViewType = type;
    CGFloat contentOffsetX = (type == PLVLWChatroomMessageViewTypeAskQuestion ? CGRectGetWidth(self.scrollView.bounds) : 0);
    [self.scrollView setContentOffset:CGPointMake(contentOffsetX, 0) animated:YES];
}

- (void)updatePlaybackViewModel:(PLVLWChatroomPlaybackViewModel *)playbackViewModel {
    self.playbackViewModel = playbackViewModel;
    self.playbackEnable = self.roomData.videoType == PLVChannelVideoType_Playback;
    [self.playbackViewModel addUIDelegate:self delegateQueue:dispatch_get_main_queue()];
}

- (void)frameDidChange {
    CGFloat newWidth = self.bounds.size.width;
    CGFloat oldWidth = self.chatroomViewModel.tableViewWidth;

    if (!self.observingTableView && CGRectGetHeight(self.tableViewBackgroundView.bounds) > 0) {
        [self observeTableView];
    }

    if (fabs(newWidth - oldWidth) < 0.5 && oldWidth > 0) {
        return;
    }

    self.chatroomViewModel.tableViewWidth = newWidth;

    [self setNeedsLayout];
    [self layoutIfNeeded];

    NSArray *chatArray = self.playbackEnable ? self.playbackViewModel.chatArray : [self.chatroomViewModel chatArray];
    for (PLVChatModel *model in chatArray) {
        model.cellHeightForV = 0.0;
    }

    [self.tableView reloadData];
    [self.tableView layoutIfNeeded];

    CGFloat offsetY = self.tableView.contentSize.height - self.tableView.bounds.size.height;
    offsetY = MAX(0, offsetY);
    [self.tableView setContentOffset:CGPointMake(0.0, offsetY) animated:NO];

    [self.receiveNewMessageView hidden];
}

#pragma mark - [ Private Methods ]
- (void)createPageControlView {
    self.leftBackgroundLayer = [CALayer layer];
    self.leftBackgroundLayer.backgroundColor = [UIColor colorWithWhite:1 alpha:0.5].CGColor;
    self.leftBackgroundLayer.cornerRadius = 2.0;
    self.leftBackgroundLayer.masksToBounds = YES;

    self.rightBackgroundLayer = [CALayer layer];
    self.rightBackgroundLayer.backgroundColor = [UIColor colorWithWhite:1 alpha:0.5].CGColor;
    self.rightBackgroundLayer.cornerRadius = 2.0;
    self.rightBackgroundLayer.masksToBounds = YES;

    self.leftFillLayer = [CALayer layer];
    self.leftFillLayer.backgroundColor = [UIColor whiteColor].CGColor;
    self.leftFillLayer.cornerRadius = 2.0;

    self.rightFillLayer = [CALayer layer];
    self.rightFillLayer.backgroundColor = [UIColor whiteColor].CGColor;
    self.rightFillLayer.cornerRadius = 2.0;

    [self.pageControlView.layer addSublayer:self.leftBackgroundLayer];
    [self.pageControlView.layer addSublayer:self.rightBackgroundLayer];
    [self.leftBackgroundLayer addSublayer:self.leftFillLayer];
    [self.rightBackgroundLayer addSublayer:self.rightFillLayer];
}

// 点击超长文本消息(超过200字符）的【复制】按钮时调用
- (void)pasteFullContentWithModel:(PLVChatModel *)model {
    if ([model isOverLenMsg] && ![PLVFdUtil checkStringUseable:model.overLenContent]) {
        if (!self.playbackEnable) { // 重放时接口返回的消息包含全部文本，不存在超长问题
            [self.chatroomViewModel.presenter overLengthSpeakMessageWithMsgId:model.msgId callback:^(NSString * _Nullable content) {
                if (content) {
                    model.overLenContent = content;
                    [UIPasteboard generalPasteboard].string = content;
                    [PLVLiveToast showToastWithMessage:PLVLocalizedString(@"复制成功") inView:self.superview afterDelay:3.0];
                }
            }];
        }
    } else {
        NSString *pasteString = [model isOverLenMsg] ? model.overLenContent : model.content;
        if (pasteString) {
            [UIPasteboard generalPasteboard].string = pasteString;
            [PLVLiveToast showToastWithMessage:PLVLocalizedString(@"复制成功") inView:self.superview afterDelay:3.0];
        }
    }
}

- (void)didTapRedpackWithModel:(PLVChatModel *)model {
    if (![model.message isKindOfClass:[PLVRedpackMessage class]]) {
        return;
    }
    [self.chatroomViewModel checkRedpackStateWithChatModel:model];
}

- (void)didTapRewardWithModel:(PLVChatModel *)model {
    if (![model.message isKindOfClass:[PLVRewardMessage class]]) {
        return;
    }
    if (self.delegate && [self.delegate respondsToSelector:@selector(chatroomMessageViewDidTapReward:)]) {
        [self.delegate chatroomMessageViewDidTapReward:self];
    }
}

// 点击超长文本消息(超过500字符）的【更多】按钮时调用
- (void)alertToShowFullContentWithModel:(PLVChatModel *)model {
    __weak typeof(self) weakSelf = self;
    if ([model isOverLenMsg] && ![PLVFdUtil checkStringUseable:model.overLenContent]) {
        if (!self.playbackEnable) { // 重放时接口返回的消息包含全部文本，不存在超长问题
            [self.chatroomViewModel.presenter overLengthSpeakMessageWithMsgId:model.msgId callback:^(NSString * _Nullable content) {
                if (content) {
                    model.overLenContent = content;
                    [weakSelf notifyDelegateToAlertChatModel:model];
                }
            }];
        }
    } else {
        NSString *content = [model isOverLenMsg] ? model.overLenContent : model.content;
        if (content) {
            [self notifyDelegateToAlertChatModel:model];
        }
    }
}

- (void)notifyDelegateToAlertChatModel:(PLVChatModel *)model {
    if (self.delegate && [self.delegate respondsToSelector:@selector(chatroomMessageView:alertLongContentMessage:)]) {
        [self.delegate chatroomMessageView:self alertLongContentMessage:model];
    }
}

- (void)scrollsToBottom {
    CGFloat offsetY = self.tableView.contentSize.height - self.tableView.bounds.size.height;
    offsetY = MAX(0, offsetY);
    [self.tableView setContentOffset:CGPointMake(0.0, offsetY) animated:YES];
}

- (void)trackLogAction {
    NSMutableArray *muArray = [[NSMutableArray alloc] initWithCapacity:self.tableView.indexPathsForVisibleRows.count];
    for (NSIndexPath *indexPath in self.tableView.indexPathsForVisibleRows) {
        CGRect cellRect = [self.tableView rectForRowAtIndexPath:indexPath];
        if (cellRect.origin.y + 28.0 >= self.tableView.contentOffset.y &&
            cellRect.origin.y + cellRect.size.height - 28.0 <= self.tableView.contentOffset.y + self.tableView.frame.size.height) {
            PLVChatModel *model = [self modelAtIndexPath:indexPath];
            id message = model.message;
            if (message &&
                [message isKindOfClass:[PLVRedpackMessage class]]) {
                PLVRedpackMessage *redpackMessage = (PLVRedpackMessage *)message;
                [muArray addObject:redpackMessage];
            }
        }
    }

    NSArray *currentVisibleRedpackMessages = [muArray copy];
    if ([currentVisibleRedpackMessages count] > 0) {
        [self trackLog:currentVisibleRedpackMessages];
    }
}

- (void)trackLog:(NSArray <PLVRedpackMessage *> *)redpackMessages {
    NSTimeInterval interval = [[NSDate date] timeIntervalSince1970];
    NSMutableArray *muArray = [[NSMutableArray alloc] initWithCapacity:redpackMessages.count];
    for (PLVRedpackMessage *redpackMessage in redpackMessages) {
        NSString *repackTypeString = (redpackMessage.type == PLVRedpackMessageTypeAliPassword) ? @"alipay_password_official_normal" : @"";
        NSDictionary *eventInfo = @{
            @"repackType": repackTypeString,
            @"redpackId" : redpackMessage.redpackId,
            @"exposureTime" : @(lround(interval))
        };
        [muArray addObject:eventInfo];
    }

    [[PLVWLogReporterManager sharedManager] reportTrackWithEventId:@"user_read_redpack" eventType:@"show" specInformationArray:[muArray copy]];
}

- (void)updatePageControlFrame {
    CGFloat contentOffsetX = self.scrollView.contentOffset.x;
    CGFloat scrollViewWidth = self.scrollView.bounds.size.width;
    if (contentOffsetX < 0 || contentOffsetX > scrollViewWidth || scrollViewWidth == 0) {
        return;
    }

    CGFloat scrollScale = contentOffsetX/scrollViewWidth;
    self.leftFillLayer.frame = CGRectMake(KPLVLWPageControlWidth * scrollScale, 0, KPLVLWPageControlWidth, CGRectGetHeight(self.pageControlView.bounds));
    self.rightFillLayer.frame = CGRectMake(KPLVLWPageControlWidth * (scrollScale - 1), 0, KPLVLWPageControlWidth, CGRectGetHeight(self.pageControlView.bounds));
}

#pragma mark Getter
- (UIView *)tableViewBackgroundView {
    if (!_tableViewBackgroundView) {
        _tableViewBackgroundView = [[UIView alloc] init];
    }
    return _tableViewBackgroundView;
}

- (UIScrollView *)scrollView {
    if (!_scrollView) {
        _scrollView = [[UIScrollView alloc] init];
        _scrollView.delegate = self;
        _scrollView.pagingEnabled = YES;
        _scrollView.showsHorizontalScrollIndicator = NO;
        _scrollView.showsVerticalScrollIndicator = NO;
    }
    return _scrollView;
}

- (CAGradientLayer *)gradientLayer {
    if (!_gradientLayer) {
        _gradientLayer = [CAGradientLayer layer];
        _gradientLayer.startPoint = CGPointMake(0, 0);
        _gradientLayer.endPoint = CGPointMake(0, 0.1);
        _gradientLayer.colors = @[(__bridge id)[UIColor.clearColor colorWithAlphaComponent:0].CGColor, (__bridge id)[UIColor.clearColor colorWithAlphaComponent:1.0].CGColor];
        _gradientLayer.locations = @[@(0), @(1.0)];
        _gradientLayer.rasterizationScale = UIScreen.mainScreen.scale;
    }
    return _gradientLayer;
}

- (PLVLWNewMessageView *)receiveNewMessageView {
    if (!_receiveNewMessageView) {
        _receiveNewMessageView = [[PLVLWNewMessageView alloc] init];
        _receiveNewMessageView.hidden = YES;
        __weak typeof(self) weakSelf = self;
        _receiveNewMessageView.tapActionHandler = ^{
            [weakSelf scrollsToBottom];
            weakSelf.newMessageCount = 0;
        };
    }
    return _receiveNewMessageView;
}

- (UIView *)pageControlView {
    if (!_pageControlView) {
        _pageControlView = [[UIView alloc] init];
    }
    return _pageControlView;
}

- (UITableView *)tableView {
    if (!_tableView) {
        _tableView = [self createTableView];
        MJRefreshNormalHeader *refreshHeader = [MJRefreshNormalHeader headerWithRefreshingTarget:self refreshingAction:@selector(refreshAction:)];
        refreshHeader.lastUpdatedTimeLabel.hidden = YES;
        refreshHeader.stateLabel.hidden = YES;
        [refreshHeader.loadingView setActivityIndicatorViewStyle:UIActivityIndicatorViewStyleWhite];
        _tableView.mj_header = refreshHeader;
    }
    return _tableView;
}

- (PLVLWChatroomAQMessageView *)privateChatMessageView {
    if (!_privateChatMessageView) {
        _privateChatMessageView = [[PLVLWChatroomAQMessageView alloc] initWithChatRoomViewModel:self.chatroomViewModel
                                                                                       roomData:self.roomData];
    }
    return _privateChatMessageView;
}

- (UITableView *)createTableView {
    UITableView *tableView = [[UITableView alloc] init];
    tableView.backgroundColor = [UIColor clearColor];
    tableView.allowsSelection =  NO;
    tableView.showsVerticalScrollIndicator = NO;
    tableView.showsHorizontalScrollIndicator = NO;
    tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    tableView.delegate = self;
    tableView.dataSource = self;
    tableView.estimatedRowHeight = 0;
    tableView.estimatedSectionFooterHeight = 0;
    tableView.estimatedSectionHeaderHeight = 0;
    return tableView;
}

- (NSInteger)dataCount {
    NSInteger count = 0;
    if (self.playbackEnable) {
        count = [self.playbackViewModel.chatArray count];
    } else {
        count = [[self.chatroomViewModel chatArray] count];
    }
    return count;
}


#pragma mark - UITableView DataSource

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 1;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.dataCount;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.row >= self.dataCount) {
        return [UITableViewCell new];
    }

    PLVChatModel *model = [self modelAtIndexPath:indexPath];
    BOOL quoteReplyEnabled = self.roomData.menuInfo.quoteReplyEnabled && !self.playbackEnable;

    // 使用 viewModel 中记录的宽度或 bounds.width（确保使用最新的宽度）
    // tableView.frame.size.width 可能在 layoutSubviews 完成前还未更新
    CGFloat cellWidth = (self.chatroomViewModel.tableViewWidth > 0) ? self.chatroomViewModel.tableViewWidth : self.bounds.size.width;

    __weak typeof(self) weakSelf = self;
    if ([PLVLWLocalSystemMessageCell isModelValid:model]) {
        static NSString *identifier = @"PLVLWLocalSystemMessageCell";
        PLVLWLocalSystemMessageCell *cell = [tableView dequeueReusableCellWithIdentifier:identifier];
        if (!cell) {
            cell = [[PLVLWLocalSystemMessageCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:identifier];
        }
        [cell updateWithModel:model cellWidth:cellWidth];
        return cell;
    }
    if ([PLVLWChatCell isModelValid:model]) {
        static NSString *normalCellIdentify = @"normalCellIdentify";
        PLVLWChatCell *cell = (PLVLWChatCell *)[tableView dequeueReusableCellWithIdentifier:normalCellIdentify];
        if (!cell) {
            cell = [[PLVLWChatCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:normalCellIdentify];
            cell.quoteReplyEnabled = quoteReplyEnabled;
        }
        [cell updateWithModel:model cellWidth:cellWidth viewerId:self.roomData.roomUser.viewerId];
        [cell setReplyHandler:^(PLVChatModel *model) {
            [weakSelf didTapReplyMenuItemWithModel:model];
        }];
        [cell setRedpackTapHandler:^(PLVChatModel * _Nonnull model) {
            [weakSelf didTapRedpackWithModel:model];
        }];
        [cell setRewardTapHandler:^(PLVChatModel * _Nonnull model) {
            [weakSelf didTapRewardWithModel:model];
        }];
        return cell;
    } else if ([PLVLWQuoteChatCell isModelValid:model]) {
        static NSString *quoteCellIdentify = @"quoteCellIdentify";
        PLVLWQuoteChatCell *cell = (PLVLWQuoteChatCell *)[tableView dequeueReusableCellWithIdentifier:quoteCellIdentify];
        if (!cell) {
            cell = [[PLVLWQuoteChatCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:quoteCellIdentify];
            cell.quoteReplyEnabled = quoteReplyEnabled;
        }
        [cell updateWithModel:model cellWidth:cellWidth];
        [cell setReplyHandler:^(PLVChatModel *model) {
            [weakSelf didTapReplyMenuItemWithModel:model];
        }];
        return cell;
    } else if ([PLVLWLongContentChatCell isModelValid:model]) {
        static NSString *LongContentMessageCellIdentify = @"PLVLWLongContentMessageCell";
        PLVLWLongContentChatCell *cell = (PLVLWLongContentChatCell *)[tableView dequeueReusableCellWithIdentifier:LongContentMessageCellIdentify];
        if (!cell) {
            cell = [[PLVLWLongContentChatCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:LongContentMessageCellIdentify];
            cell.quoteReplyEnabled = quoteReplyEnabled;
        }
        [cell updateWithModel:model cellWidth:cellWidth];
        [cell setReplyHandler:^(PLVChatModel *model) {
            [weakSelf didTapReplyMenuItemWithModel:model];
        }];
        [cell setCopButtonHandler:^{
            [weakSelf pasteFullContentWithModel:model];
        }];
        [cell setFoldButtonHandler:^{
            [weakSelf alertToShowFullContentWithModel:model];
        }];
        return cell;
    } else {
        static NSString *cellIdentify = @"cellIdentify";
        UITableViewCell *cell = (UITableViewCell *)[tableView dequeueReusableCellWithIdentifier:cellIdentify];
        if (!cell) {
            cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:cellIdentify];
        }
        return cell;
    }
}

#pragma mark - UITableView Delegate

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.row >= self.dataCount) {
        return 0;
    }

    PLVChatModel *model = [self modelAtIndexPath:indexPath];
    // 使用 bounds.width 或 viewModel 中记录的宽度（确保使用最新的宽度）
    // tableView.frame.size.width 可能在 layoutSubviews 完成前还未更新
    CGFloat currentWidth = (self.chatroomViewModel.tableViewWidth > 0) ? self.chatroomViewModel.tableViewWidth : self.bounds.size.width;
    CGFloat cellHeight = 0;

    if ([PLVLWLocalSystemMessageCell isModelValid:model]) {
        return [PLVLWLocalSystemMessageCell cellHeightWithModel:model cellWidth:currentWidth];
    }
    if ([PLVLWChatCell isModelValid:model]) {
        if (model.cellHeightForV == 0.0) {
            model.cellHeightForV = [PLVLWChatCell cellHeightWithModel:model cellWidth:currentWidth viewerId:self.roomData.roomUser.viewerId];
        }
        cellHeight = model.cellHeightForV;
    } else if ([PLVLWQuoteChatCell isModelValid:model]) {
        if (model.cellHeightForV == 0.0) {
            model.cellHeightForV = [PLVLWQuoteChatCell cellHeightWithModel:model cellWidth:currentWidth];
        }
        cellHeight = model.cellHeightForV;
    } else if ([PLVLWLongContentChatCell isModelValid:model]) {
        if (model.cellHeightForV == 0.0) {
            model.cellHeightForV = [PLVLWLongContentChatCell cellHeightWithModel:model cellWidth:currentWidth];
        }
        cellHeight = model.cellHeightForV;
    }
    return cellHeight;
}

// 根据indexPath得到数据模型
- (PLVChatModel *)modelAtIndexPath:(NSIndexPath *)indexPath {
    PLVChatModel *model = nil;
    if (self.playbackEnable && [PLVFdUtil checkArrayUseable:self.playbackViewModel.chatArray]) {
        model = self.playbackViewModel.chatArray[indexPath.row];
    } else if ([PLVFdUtil checkArrayUseable:[self.chatroomViewModel chatArray]]) {
        model = [self.chatroomViewModel chatArray][indexPath.row];
    }
    return model;
}

- (void)didTapReplyMenuItemWithModel:(PLVChatModel *)model {
    if (self.delegate && [self.delegate respondsToSelector:@selector(chatroomMessageView:replyChatModel:)]) {
        [self.delegate chatroomMessageView:self replyChatModel:model];
    }
}

#pragma mark - KVO
- (void)observeTableView {
    if (!self.observingTableView) {
        self.observingTableView = YES;
        [self.tableView addObserver:self forKeyPath:PLVLWKEYPATH_CONTENTSIZE options:NSKeyValueObservingOptionNew context:nil];
    }
}

- (void)removeObserveTableView {
    if (self.observingTableView) {
        self.observingTableView = NO;
        [self.tableView removeObserver:self forKeyPath:PLVLWKEYPATH_CONTENTSIZE];
    }
}

- (void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary<NSKeyValueChangeKey,id> *)change context:(void *)context {
    if ([object isKindOfClass:UITableView.class] && [keyPath isEqualToString:PLVLWKEYPATH_CONTENTSIZE]) {
        CGFloat contentHeight = self.tableView.contentSize.height;
        if (contentHeight < CGRectGetHeight(self.tableViewBackgroundView.bounds)) {
            [UIView animateWithDuration:0.2 animations:^{
                CGRect newFrame = CGRectMake(0, CGRectGetHeight (self.tableViewBackgroundView.bounds)-contentHeight, CGRectGetWidth(self.tableViewBackgroundView.bounds), contentHeight);
                self.tableView.frame = newFrame;
                [self scrollViewDidScroll:self.tableView];
            }];
        } else if (CGRectGetHeight(self.tableViewBackgroundView.bounds) > 0) {
            self.tableView.scrollEnabled = YES;
            self.tableView.frame = self.tableViewBackgroundView.bounds;
            [self removeObserveTableView];
        }
    }
}

#pragma mark - UIScrollViewDelegate
- (void)scrollViewDidScroll:(UIScrollView *)scrollView {
    if ([scrollView isKindOfClass:UITableView.class]) {
        [NSObject cancelPreviousPerformRequestsWithTarget:self selector:@selector(trackLogAction) object:nil];
        [self performSelector:@selector(trackLogAction) withObject:nil afterDelay:1];

        CGFloat height = scrollView.frame.size.height;
        CGFloat contentOffsetY = scrollView.contentOffset.y;
        CGFloat bottomOffset = scrollView.contentSize.height - contentOffsetY;
        if (bottomOffset <= height + 5) { // 增加5px的容错范围
            // 在最底部或接近底部，隐藏新消息提示
            [self.receiveNewMessageView hidden];
        }

        return;
    }

    [self updatePageControlFrame];
}

- (void)scrollViewDidEndDecelerating:(UIScrollView *)scrollView {
    CGFloat scrollScale = scrollView.contentOffset.x/self.scrollView.bounds.size.width;
    if (scrollScale == 0) {
        self.messageViewType = PLVLWChatroomMessageViewTypeNormal;
    } else if (scrollScale == 1) {
        self.messageViewType = PLVLWChatroomMessageViewTypeAskQuestion;
    }
    if (self.delegate && [self.delegate respondsToSelector:@selector(chatroomMessageView:messageViewTypeChanged:)]) {
        [self.delegate chatroomMessageView:self messageViewTypeChanged:self.messageViewType];
    }
}

#pragma mark - PLVLWChatroomViewModelProtocol
#pragma mark 公聊
- (void)chatroomManager_didSendMessage:(PLVChatModel *)model {
    [self.tableView reloadData];
    [self scrollsToBottom];
}

- (void)chatroomManager_didReceiveMessages {
    // 如果距离底部5内都算底部
    BOOL isBottom = (self.tableView.contentSize.height
                     - self.tableView.contentOffset.y
                     - self.tableView.bounds.size.height) <= 5;

    [self.tableView reloadData];
    if (@available(iOS 13.0, *)) {
        [[UIMenuController sharedMenuController] hideMenu];
    } else {
        [[UIMenuController sharedMenuController]  setMenuVisible:NO];
    }

    if (isBottom) { // tableview显示在最底部
        [self.receiveNewMessageView hidden];
        [self scrollsToBottom];
    } else {
        // 增加新消息计数并显示未读消息提示
        [self addNewMessageCount];
    }
}

- (void)chatroomManager_didMessageDeleted {
    [self.tableView reloadData];
    if (@available(iOS 13.0, *)) {
        [[UIMenuController sharedMenuController] hideMenu];
    } else {
        [[UIMenuController sharedMenuController]  setMenuVisible:NO];
    }
}

- (void)chatroomManager_didMessageCountLimitedAutoDeleted {
    [self.tableView reloadData];
    if (!self.tableView.mj_header.superview) {
        MJRefreshNormalHeader *refreshHeader = [MJRefreshNormalHeader headerWithRefreshingTarget:self refreshingAction:@selector(refreshAction:)];
        refreshHeader.lastUpdatedTimeLabel.hidden = YES;
        refreshHeader.stateLabel.hidden = YES;
        [refreshHeader.loadingView setActivityIndicatorViewStyle:UIActivityIndicatorViewStyleWhite];
        self.tableView.mj_header = refreshHeader;
    }
}

- (void)chatroomManager_didSendProhibitMessage {
    [self.tableView reloadData];
}

- (void)chatroomManager_loadHistorySuccess:(BOOL)noMore firstTime:(BOOL)first {
    [self.tableView.mj_header endRefreshing];
    [self.tableView reloadData];

    if (noMore) {
        [self.tableView.mj_header removeFromSuperview];
    }
    if (first) {
        [self scrollsToBottom];
    } else {
        [self.tableView scrollsToTop];
    }
}

- (void)chatroomManager_loadHistoryFailure {
    [self.tableView.mj_header endRefreshing];
    [PLVLWUtils showHUDWithTitle:PLVLocalizedString(@"聊天记录获取失败") detail:@"" view:self];
}

#pragma mark - PLVLWChatroomPlaybackViewModelDelegate
- (void)clearMessageForPlaybackViewModel:(PLVLWChatroomPlaybackViewModel *)viewModel {
    [self.tableView reloadData];
}

- (void)didReceiveNewMessagesForChatroomPlaybackViewModel:(PLVLWChatroomPlaybackViewModel *)viewModel {
    // 如果距离底部5内都算底部
    BOOL isBottom = (self.tableView.contentSize.height
                     - self.tableView.contentOffset.y
                     - self.tableView.bounds.size.height) <= 5;

    [self.tableView reloadData];

    if (isBottom) { // tableview显示在最底部
        [self.receiveNewMessageView hidden];
        [self scrollsToBottom];
    } else {
        // 增加新消息计数并显示未读消息提示
        [self addNewMessageCount];
    }
}

- (void)didMessagesRefreshedForChatroomPlaybackViewModel:(PLVLWChatroomPlaybackViewModel *)viewModel {
    [self.tableView reloadData];
    [self.receiveNewMessageView hidden];
    [self scrollsToBottom];
}

- (void)didLoadMoreHistoryMessagesForChatroomPlaybackViewModel:(PLVLWChatroomPlaybackViewModel *)viewModel {
    [self.tableView.mj_header endRefreshing];
    [self.tableView reloadData];
}

#pragma mark - Public

- (void)addNewMessageCount {
    self.newMessageCount++;
    [self.receiveNewMessageView updateMessageCount:self.newMessageCount];
    [self.receiveNewMessageView show];
}

#pragma mark - Action
- (void)refreshAction:(MJRefreshNormalHeader *)refreshHeader {
    if (self.playbackEnable) {
        [self.playbackViewModel loadMoreMessages];
    } else {
        [self.chatroomViewModel loadHistory];
    }
}

#pragma mark - PageControlView Control

- (void)forceHidePageControlView {
    if (self.enableQuiz) {
        self.pageControlView.hidden = YES;
    }
}

- (void)restorePageControlViewVisibility {
    self.pageControlView.hidden = !self.enableQuiz;
}


@end
