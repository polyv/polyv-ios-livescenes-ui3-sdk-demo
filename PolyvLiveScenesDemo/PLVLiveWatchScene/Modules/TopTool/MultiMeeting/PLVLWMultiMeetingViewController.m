//
//  PLVLWMultiMeetingViewController.m
//  PolyvLiveScenesDemo
//
//  Created by polyv on 2024/12/19.
//  Copyright © 2024 PLV. All rights reserved.
//

#import "PLVLWMultiMeetingViewController.h"

#import "PLVLWMultiMeetingViewCell.h"
#import "PLVRoomData.h"
#import "PLVMultiLanguageManager.h"
#import "PLVMultiMeetingManager.h"

#import <PLVLiveScenesSDK/PLVLiveScenesSDK.h>

static const CGFloat kPLVLWMultiMeetingCardHeight = 58;
static const CGFloat kPLVLWMultiMeetingCellSpacing = 16;
static const CGFloat kPLVLWMultiMeetingRowHeight = 58 + 16;

@interface PLVLWMultiMeetingViewController () <UITableViewDelegate,UITableViewDataSource>

/// UI
@property (nonatomic, strong) UITableView *tableView;
@property (nonatomic, strong) UIView *tableHeaderContainerView;
@property (nonatomic, strong) UILabel *countLabel;

/// 功能
@property (nonatomic, strong) NSTimer *timer;

/// 数据
@property (nonatomic, strong) NSArray <PLVMultiMeetingModel *> *multiMeetings;
@property (nonatomic, assign) NSTimeInterval lastUpdateTime;
@property (nonatomic, assign) NSInteger currentPlayIndex;
@property (nonatomic, copy) NSString *channelId;
@property (nonatomic, copy) NSString *mainChannelId;

@property (nonatomic, weak) PLVRoomData *roomData;

@end

@implementation PLVLWMultiMeetingViewController

#pragma mark - Life Cycle

- (void)viewDidLoad {
    [super viewDidLoad];

    self.view.backgroundColor = [UIColor whiteColor];
    [self.view addSubview:self.tableView];
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    self.tableView.frame = self.view.bounds;

    if (self.tableView.tableHeaderView) {
        CGFloat headerHeight = CGRectGetHeight(self.tableView.tableHeaderView.frame);
        self.tableHeaderContainerView.frame = CGRectMake(0, 0, CGRectGetWidth(self.tableView.bounds), headerHeight);
        self.countLabel.frame = CGRectMake(16, 0, CGRectGetWidth(self.tableView.bounds) - 32, headerHeight);
        self.tableView.tableHeaderView = self.tableHeaderContainerView;
    }
}

- (void)dealloc {
    if (_timer) {
        [_timer invalidate];
        _timer = nil;
    }
}

- (instancetype)initWithRoomData:(PLVRoomData *)roomData {
    self = [super init];
    if (self) {
        _currentPlayIndex = 0;
        _lastUpdateTime = 0;
        _multiMeetings = @[];

        self.roomData = roomData;
    }
    return self;
}


- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];

    [self refreshMultiMeetings];
    [self startTimer];
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];

    [self stopTimer];
}

#pragma mark - Getter & Setter

- (UITableView *)tableView {
    if (!_tableView) {
        _tableView = [[UITableView alloc] initWithFrame:CGRectZero style:UITableViewStylePlain];
        _tableView.dataSource = self;
        _tableView.delegate = self;
        _tableView.backgroundColor = [UIColor whiteColor];
        _tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
        _tableView.tableHeaderView = [self buildTableHeaderView];
        _tableView.tableFooterView = [[UIView alloc] initWithFrame:CGRectZero];
        if (@available(iOS 15.0, *)) {
            _tableView.sectionHeaderTopPadding = 0;
        }
        [_tableView registerClass:[PLVLWMultiMeetingViewCell class] forCellReuseIdentifier:@"PLVLWMultiMeetingViewCell"];
    }
    return _tableView;
}

- (UILabel *)countLabel {
    if (!_countLabel) {
        _countLabel = [[UILabel alloc] initWithFrame:CGRectZero];
        _countLabel.textAlignment = NSTextAlignmentLeft;
        _countLabel.backgroundColor = [UIColor clearColor];
        _countLabel.textColor = PLV_UIColorFromRGBA(@"000000", 0.6);
        _countLabel.font = [UIFont fontWithName:@"PingFangSC-Medium" size:12];
        _countLabel.text = [NSString stringWithFormat:@"%@：%ld", PLVLocalizedString(@"会场直播间"), (long)self.multiMeetings.count];
    }
    return _countLabel;
}

- (NSString *)mainChannelId {
    return self.roomData.menuInfo.mainChannelId;
}

- (NSString *)channelId {
    return self.roomData.channelId;
}

#pragma mark - Private Methods

- (UIView *)buildTableHeaderView {
    CGFloat headerHeight = 44;
    self.tableHeaderContainerView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 0, headerHeight)];

    UILabel *label = self.countLabel;
    label.frame = CGRectMake(16, 0, 0, headerHeight);
    [self.tableHeaderContainerView addSubview:label];

    return self.tableHeaderContainerView;
}

- (void)updateCountLabel {
    self.countLabel.text = [NSString stringWithFormat:@"%@：%ld", PLVLocalizedString(@"会场直播间"), (long)self.multiMeetings.count];
}

- (NSArray <PLVMultiMeetingModel *>*) sortedMultiMeetings:(NSArray <PLVMultiMeetingModel *>*)multiMeetings {
    if (![PLVFdUtil checkArrayUseable:multiMeetings] || multiMeetings.count <= 1) {
        return multiMeetings;
    }

    PLVMultiMeetingModel *firstModel = (PLVMultiMeetingModel *)[multiMeetings firstObject]; //首个元素为主会场，不参与排序

    NSMutableArray<PLVMultiMeetingModel *> *sortableModels = [NSMutableArray arrayWithArray:[multiMeetings subarrayWithRange:NSMakeRange(1, multiMeetings.count - 1)]];
    NSArray<NSNumber *> *statusOrder = @[
           @(PLVMultiMeetingLiveStatus_Live),
           @(PLVMultiMeetingLiveStatus_UnStart),
           @(PLVMultiMeetingLiveStatus_Waiting),
           @(PLVMultiMeetingLiveStatus_Playback),
           @(PLVMultiMeetingLiveStatus_End)
       ];

    [sortableModels sortUsingComparator:^NSComparisonResult(PLVMultiMeetingModel *model1, PLVMultiMeetingModel *model2) {
            NSInteger index1 = [statusOrder indexOfObject:@(model1.liveStatusType)];
            NSInteger index2 = [statusOrder indexOfObject:@(model2.liveStatusType)];
            return [@(index1) compare:@(index2)];
        }];

    [sortableModels insertObject:firstModel atIndex:0];

    return [sortableModels copy];
}

- (void)refreshMultiMeetings {
    if ([[NSDate date] timeIntervalSince1970] - self.lastUpdateTime < 60) {
        return;
    }

    __weak typeof(self) weakSelf = self;
    if (![PLVFdUtil checkArrayUseable:self.multiMeetings]) {
        [PLVLiveVideoAPI requestMultiMeetingListWithChannelId:self.channelId mainChannelId:self.mainChannelId pageNumber:1 pageSize:61 success:^(NSDictionary * _Nonnull multiMeetingList) {
            if ([PLVFdUtil checkDictionaryUseable:multiMeetingList]) {
                NSArray *channels = PLV_SafeArraryForDictKey(multiMeetingList, @"contents");
                NSMutableArray *multiMeetingModels = [NSMutableArray array];
                for (NSDictionary *dict in channels) {
                    PLVMultiMeetingModel *model = [[PLVMultiMeetingModel alloc] initWithDictionary:dict];
                    if (model) {
                        [multiMeetingModels addObject:model];
                    }
                }
                weakSelf.multiMeetings = [multiMeetingModels copy];
                [weakSelf updateCountLabel];
                [weakSelf.tableView reloadData];
            }
        } failure:nil];
    } else {
        [PLVLiveVideoAPI requestMultiMeetingLiveStatusWithMainChannelId:self.mainChannelId success:^(NSArray * _Nonnull multiMeetingLiveStatusList) {
            if (![PLVFdUtil checkArrayUseable:multiMeetingLiveStatusList]) {
                for (NSDictionary *dict in multiMeetingLiveStatusList) {
                    for (PLVMultiMeetingModel *model in weakSelf.multiMeetings) {
                        if ([model.channelId isEqualToString:PLV_SafeStringForDictKey(dict, @"channelId")]) {
                            model.liveStatus = PLV_SafeStringForDictKey(dict, @"liveStatus");
                            model.liveStatusDesc = PLV_SafeStringForDictKey(dict, @"liveStatusDesc");
                            break;
                        }
                    }
                }
                if ([self.roomData.menuInfo.multiMeetingOrderType isEqualToString:@"liveStatus"]) {
                    // 按直播状态重新排序
                    weakSelf.multiMeetings = [weakSelf sortedMultiMeetings:weakSelf.multiMeetings];
                }
                [weakSelf updateCountLabel];
                [weakSelf.tableView reloadData];
            }
        } failure:nil];
    }

    self.lastUpdateTime = [[NSDate date] timeIntervalSince1970];
}

#pragma mark Timer

- (void)startTimer {
    [self stopTimer]; // 防止重复启动
    self.timer = [NSTimer scheduledTimerWithTimeInterval:10.0 target:self selector:@selector(refreshMultiMeetings) userInfo:nil repeats:YES];
}

- (void)stopTimer {
    if (self.timer) {
        [self.timer invalidate];
        self.timer = nil;
    }
}

#pragma mark - UITableView DataSource

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.multiMeetings.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    PLVLWMultiMeetingViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"PLVLWMultiMeetingViewCell" forIndexPath:indexPath];
    PLVMultiMeetingModel *model = self.multiMeetings[indexPath.row];
    if ([model.channelId isEqualToString:self.mainChannelId]) {
        model.multiMeetingName = [NSString stringWithFormat:@"[%@] %@",PLVLocalizedString(@"主会场"), model.multiMeetingName];
    }
    cell.index = indexPath.row + 1;
    cell.model = model;
    // 默认选中状态
    if ([model.channelId isEqualToString:self.roomData.channelId]) {
        self.currentPlayIndex = indexPath.row;
        [tableView selectRowAtIndexPath:indexPath animated:NO scrollPosition:UITableViewScrollPositionNone];
    }
    return cell;
}

#pragma mark - UITableView Delegat

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    (void)indexPath;
    return kPLVLWMultiMeetingRowHeight;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(nonnull NSIndexPath *)indexPath {
    if (indexPath.row == self.currentPlayIndex) {
        return;
    } else {
        PLVMultiMeetingModel *model = self.multiMeetings[indexPath.row];
        if (![PLVFdUtil checkStringUseable:model.channelId]) {
            return;
        }
        [[PLVMultiMeetingManager sharedManager] jumpToMultiMeeting:model.channelId isPlayback:[model.liveStatus isEqualToString:@"playback"]];
    }
}

@end
