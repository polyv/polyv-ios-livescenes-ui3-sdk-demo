//
//  PLVLWPlaybackSheetView.m
//  PolyvLiveScenesDemo
//
//  Created by polyv on 2025/5/9.
//  Copyright © 2025 PLV. All rights reserved.
//

#import "PLVLWPlaybackSheetView.h"
#import "PLVTabPageController.h"
#import "PLVLWSectionViewController.h"
#import "PLVLWPlaybackListViewController.h"
#import "PLVRoomDataManager.h"

@interface PLVLWPlaybackSheetView ()

@property (nonatomic, strong) PLVTabPageController *tabController;
@property (nonatomic, strong) PLVLWSectionViewController *sectionVC;
@property (nonatomic, strong) PLVLWPlaybackListViewController *listVC;

@property (nonatomic, weak) PLVRoomDataManager *roomDataManager;


@end

@implementation PLVLWPlaybackSheetView

#pragma mark - [ Life Cycle ]

- (instancetype)initWithSheetHeight:(CGFloat)sheetHeight roomDataManager:(nonnull PLVRoomDataManager *)roomDataManager{
    if (self = [super initWithSheetHeight:sheetHeight]){
        self.roomDataManager = roomDataManager;
        [self setupSubUI];
    }
    return self;
}

- (void)layoutSubviews{
    [super layoutSubviews];

    self.tabController.view.frame = self.contentView.bounds;
}

#pragma mark - [ Private Methods ]

- (void)setupSubUI{
    BOOL enableSection = self.roomDataManager.roomData.sectionEnable;
    if (enableSection) {
        [self.tabController setTitles:@[@"章节",@"往期"] controllers:@[self.sectionVC, self.listVC]];
    } else {
        [self.tabController setTitles:@[@"往期"] controllers:@[self.listVC]];
    }

    [self.contentView addSubview:self.tabController.view];
}

#pragma mark - [ Getter ]

- (PLVLWPlaybackListViewController *)listVC {
    if (!_listVC) {
        _listVC = [[PLVLWPlaybackListViewController alloc] initWithRoomDataManager:self.roomDataManager];
        _listVC.title = @"回放列表";
    }
    return _listVC;
}

- (PLVLWSectionViewController *)sectionVC {
    if (!_sectionVC) {
        _sectionVC = [[PLVLWSectionViewController alloc] initWithRoomDataManager:self.roomDataManager];
        _sectionVC.title = @"回放章节";
    }
    return _sectionVC;
}

- (PLVTabPageController *)tabController {
    if (!_tabController) {
        _tabController = [[PLVTabPageController alloc] init];
    }
    return _tabController;
}

@end
