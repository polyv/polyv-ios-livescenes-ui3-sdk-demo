//
//  PLVLWPlaybackListViewController.m
//  PolyvLiveScenesDemo
//
//  Created by polyv on 2024/12/19.
//  Copyright © 2024 PLV. All rights reserved.
//

#import "PLVLWPlaybackListViewController.h"

#import "PLVLWPlaybackListViewCell.h"
#import "PLVLWPlaybackListEmptyView.h"
#import "PLVRoomDataManager.h"
#import <MJRefresh/MJRefresh.h>

@interface PLVLWPlaybackListViewController () <UITableViewDelegate,UITableViewDataSource,PLVRoomDataManagerProtocol>

@property (nonatomic, strong) NSMutableArray<PLVPlaybackVideoModel *> *playbackVideos;
@property (nonatomic, assign) NSInteger currentPlayIndex;
@property (nonatomic, strong) UITableView *tableView;
@property (nonatomic, assign) NSInteger nextPageNumber;

#pragma mark -- 业务数据
@property (nonatomic, weak) PLVRoomDataManager *roomDataManager;

@end

@implementation PLVLWPlaybackListViewController

#pragma mark - Life Cycle

- (instancetype)initWithRoomDataManager:(PLVRoomDataManager *)roomDataManager {
    self = [super init];
    if (self) {
        self.roomDataManager = roomDataManager;
        [self.roomDataManager addDelegate:self delegateQueue:dispatch_get_main_queue()];
        _nextPageNumber = 1;
        _playbackVideos = [[NSMutableArray alloc] init];
        dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
            [self requestDataWithPageNumber:0];
        });
        self.view = self.tableView;//解决滑不到底部的问题
        self.tableView.mj_footer.hidden = YES;
    }
    return self;
}

#pragma mark - Getter & Setter

- (UITableView *)tableView {
    if (!_tableView) {
        _tableView = [[UITableView alloc] initWithFrame:self.view.frame];
        _tableView.dataSource = self;
        _tableView.delegate = self;
        _tableView.backgroundColor = PLV_UIColorFromRGB(@"#202127");
        _tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
        _tableView.tableFooterView = [UIView new];
        _tableView.tableHeaderView = [UIView new];

        __weak typeof(self) weakSelf = self;
        MJRefreshNormalHeader *mjHeader = [MJRefreshNormalHeader headerWithRefreshingBlock:^{
            [weakSelf requestDataWithPageNumber:0 pageSize:weakSelf.nextPageNumber * 10];
            [weakSelf.tableView.mj_header endRefreshing];
        }];
        mjHeader.lastUpdatedTimeLabel.hidden = YES;
        mjHeader.stateLabel.hidden = YES;
        [mjHeader.loadingView setActivityIndicatorViewStyle:UIActivityIndicatorViewStyleWhite];

        _tableView.mj_header = mjHeader;

        MJRefreshAutoNormalFooter *mjFooter = [MJRefreshAutoNormalFooter footerWithRefreshingBlock:^{
            [weakSelf requestDataWithPageNumber:weakSelf.nextPageNumber];
            [weakSelf.tableView.mj_footer endRefreshing];
        }];
        mjFooter.stateLabel.hidden = YES;
        [mjFooter.loadingView setActivityIndicatorViewStyle:UIActivityIndicatorViewStyleWhite];
        _tableView.mj_footer = mjFooter;
        [_tableView registerClass:[PLVLWPlaybackListViewCell class] forCellReuseIdentifier:@"PLVLWPlaybackListViewCell"];
    }
    return _tableView;
}

- (PLVLWPlaybackListEmptyView *)emptyView {
    PLVLWPlaybackListEmptyView *emptyView = [[PLVLWPlaybackListEmptyView alloc] initWithFrame:self.tableView.frame];
    return emptyView;
}

#pragma mark - Private Method

- (void)requestDataWithPageNumber:(NSUInteger)pageNumber{
    [self requestDataWithPageNumber:pageNumber pageSize:10];
}

- (void)requestDataWithPageNumber:(NSUInteger)pageNumber pageSize:(NSUInteger)pageSize {
    __weak typeof(self) weakSelf = self;
    PLVRoomData *roomData = self.roomDataManager.roomData;
    PLVLiveVideoConfig *liveConfig = [PLVLiveVideoConfig sharedInstance];
    NSString *listType = roomData.vodList ? @"vod" : @"playback";
    [PLVLiveVideoAPI requestPlaybackListWithChannelId:roomData.channelId listType:listType page:pageNumber pageSize:pageSize appId:liveConfig.appId appSecret:liveConfig.appSecret completion:^(PLVPlaybackListModel * _Nonnull playbackList, NSError * _Nonnull error) {
        if (!error && playbackList) {
            if (playbackList.firstPage) {
                [weakSelf.playbackVideos removeAllObjects];
            }
            [weakSelf.playbackVideos addObjectsFromArray:playbackList.contents];
            weakSelf.tableView.mj_footer.hidden = playbackList.lastPage;
            weakSelf.nextPageNumber = playbackList.nextPageNumber;
            playbackList.contents = weakSelf.playbackVideos;
            weakSelf.roomDataManager.roomData.playbackList = playbackList;
        } else {
            if (pageNumber == 0) {
                [weakSelf.playbackVideos setArray:playbackList.contents];
            }
        }
        dispatch_async(dispatch_get_main_queue(), ^{
            [weakSelf.tableView reloadData];
            weakSelf.tableView.backgroundView = weakSelf.playbackVideos.count ? nil : [weakSelf emptyView];
        });
    }];
}

- (void)selectPlaybackListAtIndexPath:(NSInteger)index {
    if (![self.playbackVideos[self.currentPlayIndex].videoPoolId isEqualToString: self.playbackVideos[index].videoPoolId]) {
        self.currentPlayIndex = index;
        PLVRoomData *roomData = self.roomDataManager.roomData;
        PLVPlaybackVideoModel *videoModel = self.playbackVideos[index];
        roomData.videoId = videoModel.videoId;
        roomData.vid = videoModel.videoPoolId;
        roomData.playbackSessionId = videoModel.channelSessionId;
    }
}

#pragma mark - UITableView DataSource

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    if (!self.playbackVideos) {
        return 0;
    }
    NSInteger number = self.playbackVideos.count;
    return number;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    PLVLWPlaybackListViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"PLVLWPlaybackListViewCell" forIndexPath:indexPath];
    cell.playbackVideo = self.playbackVideos[indexPath.row];
    //默认选中状态
    if ([self.roomDataManager.roomData.vid isEqualToString:self.playbackVideos[indexPath.row].videoPoolId]) {
        self.currentPlayIndex = indexPath.row;
        self.roomDataManager.roomData.videoId = self.playbackVideos[indexPath.row].videoId;
        [tableView selectRowAtIndexPath:indexPath animated:NO scrollPosition:UITableViewScrollPositionTop];
    };
    cell.backgroundColor = self.tableView.backgroundColor;
    return cell;
}

#pragma mark - UITableView Delegate

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 92;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [self selectPlaybackListAtIndexPath:indexPath.row];
}

#pragma mark - PLVRoomDataManagerProtocol

- (void)roomDataManager_didVidChanged:(NSString *)vid {
    if ([self.playbackVideos count]) {
        for (int i = 0; i < self.playbackVideos.count; i++) {
            if ([vid isEqualToString:self.playbackVideos[i].videoPoolId]) {
                [self.tableView selectRowAtIndexPath:[NSIndexPath indexPathForRow:i inSection:0] animated:NO scrollPosition:UITableViewScrollPositionNone];
                self.currentPlayIndex = i;
                break;
            }
        }
    }
}

@end
