//
//  PLVLWRoomViewController.m
//  PolyvLiveScenesDemo
//
//  Created by polyv on 2024/12/13.
//  Copyright © 2024 PLV. All rights reserved.
//

#import "PLVLWRoomViewController.h"
#import "PLVLWRoomView.h"
#import "PLVRoomDataEngine.h"
#import "PLVRoomData.h"
#import "PLVLivePictureInPictureRestoreManager.h"
#import "PLVLiveScenesSDK/PLVLiveScenesSDK.h"

@interface PLVLWRoomViewController ()

@property (nonatomic, strong) PLVLWRoomView *roomView;
@property (nonatomic, copy) NSString *channelId;
@property (nonatomic, assign) PLVLWRoomViewShowMode showMode;
@property (nonatomic, assign) BOOL exiting;

@end

@implementation PLVLWRoomViewController

#pragma mark - Private

- (void)plv_prepareRestoreForActivePipIfNeeded {
    if (![PLVLivePictureInPictureManager sharedInstance].pictureInPictureActive) {
        return;
    }
    UIViewController *holdingViewController = self;
    BOOL restoreWithPresent = (holdingViewController && !holdingViewController.navigationController);
    [PLVLivePictureInPictureManager sharedInstance].restoreDelegate = [PLVLivePictureInPictureRestoreManager sharedInstance];
    [PLVLivePictureInPictureRestoreManager sharedInstance].holdingViewController = holdingViewController;
    [PLVLivePictureInPictureRestoreManager sharedInstance].restoreWithPresent = restoreWithPresent;
}

- (void)plv_exitWithCleanAndClose {
    [self plv_prepareRestoreForActivePipIfNeeded];
    if ([self.roomView respondsToSelector:@selector(exitClean)]) {
        [self.roomView performSelector:@selector(exitClean)];
    }
    UIViewController *presenting = self.presentingViewController;
    UINavigationController *nav = self.navigationController;
    if (presenting) {
        [self dismissViewControllerAnimated:NO completion:nil];
    } else if (nav.presentingViewController) {
        [nav dismissViewControllerAnimated:NO completion:nil];
    } else if (nav) {
        [nav popViewControllerAnimated:NO];
    }
}

- (instancetype)initWithChannelId:(NSString *)channelId{
    if (self = [super init]){
        self.channelId = channelId;
        if (@available(iOS 15.0, *)) {
            [PLVLivePictureInPictureManager sharedInstance].pictureInPictureMode = PLVLivePictureInPictureMode_IJKPlayer;
        } else {
            [PLVLivePictureInPictureManager sharedInstance].pictureInPictureMode = PLVLivePictureInPictureMode_AVPlayer;
        }
    }

    return self;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    [self.view addSubview:self.roomView];

    self.roomView.frame = self.view.bounds;
}

- (void)viewWillLayoutSubviews{
    [super viewWillLayoutSubviews];
    self.roomView.frame = self.view.bounds;
}

#pragma mark --getter
- (PLVLWRoomView *)roomView{
    if (!_roomView){
        _roomView = [[PLVLWRoomView alloc] initWithChannelId:self.channelId liveRoom:self showMode:self.showMode];
    }
    return _roomView;
}

- (PLVLWRoomViewShowMode)showMode{
    if (self.isPortraitLayout){
        return PLVLWRoomViewShowModePortrait;
    }

    return PLVLWRoomViewShowModeLandscape;
}

#pragma mark - Public Methods

- (void)exitCleanCurrentLiveController {
    if (self.exiting) {
        [self plv_exitWithCleanAndClose];
        return;
    }
    self.exiting = YES;

    [self.roomView exitCurrentLiveRoom];
}

@end
