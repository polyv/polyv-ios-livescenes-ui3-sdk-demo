//
//  PLVLWDescViewController.m
//  PolyvLiveScenesDemo
//
//  Created by polyv on 2024/12/18.
//  Copyright © 2024 PLV. All rights reserved.
//

#import "PLVLWDescViewController.h"

#import "PLVLWDescBottomView.h"
#import <PLVLiveScenesSDK/PLVLiveVideoChannelMenuInfo.h>

static CGFloat const kTopBottomSpacing = 16.0;
static CGFloat const kHorizontalMargin = 16.0;

@interface PLVLWDescViewController ()

@property (nonatomic, strong) PLVLiveVideoChannelMenuInfo *channelInfo;
@property (nonatomic, copy) NSString *content;
@property (nonatomic, assign) BOOL isPortraitMode;

@property (nonatomic, strong) UIScrollView *scrollView;
@property (nonatomic, strong) PLVLWDescTopView *topView;
@property (nonatomic, strong) PLVLWDescBottomView *bottomView;

/// WebView 内容高度，未加载完成时为 0
@property (nonatomic, assign) CGFloat webContentHeight;

@end

@implementation PLVLWDescViewController

#pragma mark - Life Cycle

- (instancetype)initWithChannelInfo:(PLVLiveVideoChannelMenuInfo *)channelInfo content:(NSString *)content {
    return [self initWithChannelInfo:channelInfo content:content isPortraitMode:YES];
}

- (instancetype)initWithChannelInfo:(PLVLiveVideoChannelMenuInfo *)channelInfo content:(NSString *)content isPortraitMode:(BOOL)isPortraitMode {
    self = [super init];
    if (self) {
        _channelInfo = channelInfo;
        _content = content;
        _isPortraitMode = isPortraitMode;
    }
    return self;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor clearColor];

    [self.view addSubview:self.scrollView];
    [self.scrollView addSubview:self.topView];
    [self.scrollView addSubview:self.bottomView];

    __weak typeof(self) weakSelf = self;
    self.bottomView.contentHeightDidChangeBlock = ^(CGFloat contentHeight) {
        weakSelf.webContentHeight = contentHeight;
        [weakSelf.view setNeedsLayout];
        [weakSelf.view layoutIfNeeded];
    };
}

- (void)viewWillLayoutSubviews {
    [super viewWillLayoutSubviews];

    CGFloat width = self.view.bounds.size.width;
    CGFloat topViewWidth = width - kHorizontalMargin * 2;
    CGFloat topViewHeight = [PLVLWDescTopView getViewHeight:topViewWidth channelInfo:self.channelInfo];

    self.scrollView.frame = self.view.bounds;

    self.topView.frame = CGRectMake(kHorizontalMargin, 0, topViewWidth, topViewHeight);
    CGFloat bottomOriginY = CGRectGetMaxY(self.topView.frame) + kTopBottomSpacing;
    CGFloat bottomHeight = self.webContentHeight > 0 ? self.webContentHeight : (self.view.bounds.size.height - bottomOriginY);
    self.bottomView.frame = CGRectMake(0, bottomOriginY, width, bottomHeight);

    [self updateScrollContentSize];
}

- (void)updateScrollContentSize {
    CGFloat contentHeight = CGRectGetMaxY(self.topView.frame) + kTopBottomSpacing + self.webContentHeight;
    if (self.webContentHeight <= 0) {
        contentHeight = self.scrollView.bounds.size.height;
    }
    self.scrollView.contentSize = CGSizeMake(self.scrollView.bounds.size.width, contentHeight);
}

#pragma mark - Getter & Setter

- (UIScrollView *)scrollView {
    if (!_scrollView) {
        _scrollView = [[UIScrollView alloc] init];
        _scrollView.showsVerticalScrollIndicator = YES;
        _scrollView.showsHorizontalScrollIndicator = NO;
        _scrollView.alwaysBounceVertical = YES;
        _scrollView.backgroundColor = [UIColor clearColor];
    }
    return _scrollView;
}

- (PLVLWDescTopView *)topView {
    if (!_topView) {
        _topView = [[PLVLWDescTopView alloc] init];
        _topView.isPortraitMode = self.isPortraitMode;
        _topView.channelInfo = self.channelInfo;
    }
    return _topView;
}

- (PLVLWDescBottomView *)bottomView {
    if (!_bottomView) {
        _bottomView = [[PLVLWDescBottomView alloc] init];
        _bottomView.content = self.content;
    }
    return _bottomView;
}

#pragma mark - Public Method

- (void)updateLiveStatus:(PLVLWLiveStatus)liveStatus {
    if (liveStatus == PLVLWLiveStatusEnd &&
        self.topView.status == PLVLWLiveStatusWaiting) {
        liveStatus = PLVLWLiveStatusWaiting;
    } else if (liveStatus == PLVLWLiveStatusEnd && self.topView.status == PLVLWLiveStatusUnStart) {
        liveStatus = PLVLWLiveStatusUnStart;
    }
    self.topView.status = liveStatus;
}


@end
