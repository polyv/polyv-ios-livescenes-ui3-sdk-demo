//
//  PLVLWMediaView.m
//  PolyvLiveScenesDemo
//
//  Created by polyv on 2025/1/22.
//  Copyright © 2025 PLV. All rights reserved.
//

#import "PLVLWMediaView.h"
#import "PLVLWPlayerViewController.h"

#import "PLVWatermarkView.h"
#import "PLVLiveMarqueeView.h"
#import "PLVDanmu.h"
#import "PLVLWSkinView.h"

#import "PLVLWChatroomViewModel.h"
#import "PLVEmoticonManager.h"

#import <PLVLiveScenesSDK/PLVLiveScenesSDK.h>

@interface PLVLWMediaView()<
PLVLWChatroomViewModelProtocol,
PLVDanMuDelegate>

#pragma mark - 布局管理

@property (nonatomic, assign) BOOL isPortrait; // 竖屏布局

#pragma mark - 播放器模块
@property (nonatomic, strong) PLVLWPlayerViewController *player; // Player view controller

#pragma mark - UI小部件（跑马灯，弹幕，水印）
@property (nonatomic, strong) PLVLiveMarqueeView *marqueeView; // Marquee view
@property (nonatomic, strong) PLVDanMu *danmuView;
@property (nonatomic, strong) PLVWatermarkView *waterMarkView; // Watermark view

#pragma mark - 房间数据
@property (nonatomic, strong) PLVRoomData *roomData;
@property (nonatomic, strong) PLVLWChatroomViewModel *chatViewModel;

@end

@implementation PLVLWMediaView

#pragma mark -- life cycle
-(void)layoutSubviews {
    [super layoutSubviews];

    [self updateUI];
}

- (instancetype)initWithRoomData:(PLVRoomData *)roomData chatViewModel:(nonnull PLVLWChatroomViewModel *)chatViewModel isPortrait:(BOOL)portrait{
    if (self = [super init]){
        _roomData = roomData;
        _isPortrait = portrait;
        _chatViewModel = chatViewModel;

        // 监听消息
        [self.chatViewModel addDelegate:self delegateQueue:dispatch_get_main_queue()];

        [self setupUI];
    }

    return self;
}

- (void)setupUI {
    // 添加播放器视图
    [self addSubview:self.player.view];
    // 添加弹幕视图
    [self addSubview:self.danmuView];
}

- (void)updateUI {
    BOOL fullscreen = [UIScreen mainScreen].bounds.size.width > [UIScreen mainScreen].bounds.size.height;
    self.player.view.frame = self.bounds;
    if (fullscreen){
        // 需要调用resetFrame 否则航道显示不对
        self.danmuView.frame = self.bounds;
        [self.danmuView resetFrame:self.bounds];
    }
    else{
        self.danmuView.frame = self.player.displayContentRect;
        [self.danmuView resetFrame: self.player.displayContentRect];
    }
}

#pragma mark - Getter & Setter


- (PLVLWPlayerViewController *)player {
    if (!_player) {
        _player = [[PLVLWPlayerViewController alloc] initWithRoomData:self.roomData];
        _player.isPortrait = self.isPortrait;
        __weak typeof(self) weakSelf = self;
        _player.updateDisplayContentRect = ^(CGRect rect) {
            // 竖屏全屏 隐藏皮肤控制器
            if (weakSelf.isPortrait && rect.size.width < rect.size.height) {
            } else {
                if (weakSelf.updateSkinRect){
                    weakSelf.updateSkinRect(rect);
                }
            }
            // 传递 displayContentRect
            if (weakSelf.updateDisplayContentRect) {
                weakSelf.updateDisplayContentRect(rect);
            }
        };
        // 监听视频尺寸变化
        _player.videoSizeChanged = ^(CGSize videoSize) {
            if (weakSelf.videoSizeChanged) {
                weakSelf.videoSizeChanged(videoSize);
            }
        };
    }
    return _player;
}

- (PLVDanMu *)danmuView{
    if (!_danmuView){
        _danmuView = [[PLVDanMu alloc] init];
        _danmuView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
        _danmuView.delegate = self;
    }
    return _danmuView;
}

#pragma mark -- Public

- (void)changeVid:(NSString *)vid {
    if (self.player && [PLVFdUtil checkStringUseable:vid]) {
        [self.player changeVid:vid];
    }
}

#pragma mark Danmu
- (void)showDanmu:(BOOL)show {
    self.danmuView.hidden = !show;
}

- (void)insertDanmu:(NSString *)danmu {
    UIFont *font = [UIFont systemFontOfSize:14];
    NSShadow *shadow = [NSShadow new];
    shadow.shadowOffset = CGSizeMake(1, 1);
    shadow.shadowColor = PLV_UIColorFromRGB(@"#333333");
    NSDictionary *dict = @{NSFontAttributeName:font,
                           NSForegroundColorAttributeName:[UIColor whiteColor],
                           NSShadowAttributeName:shadow};
    NSAttributedString *attString = [[NSAttributedString alloc] initWithString:danmu attributes:dict];
    NSMutableAttributedString *muString = [[PLVEmoticonManager sharedManager] converEmoticonTextToEmotionFormatText:attString font:font];
    [self.danmuView insertDML:muString];
}

/// 读取弹幕速度数据
//- (NSNumber *)getCacheDanmuSpeed {
//    NSNumber *speed = [[NSUserDefaults standardUserDefaults] objectForKey:kUserDefaultDanmuSpeed];
//    NSNumber *barrageSpeed = [NSNumber numberWithFloat:self.roomData.channelInfo.barrageSpeed];
//    if (!speed) {
//        speed = barrageSpeed ? : @20;
//    }
//    return speed;
//}

#pragma mark - PLVDanMuDelegate

- (CGFloat)plvDanMuGetSpeed:(PLVDanMu *)danmuView {
    // 从本地缓存或默认设置获取弹幕速度
    CGFloat defaultSpeed = 20.0f;
    NSNumber *speedNumber = [[NSUserDefaults standardUserDefaults] objectForKey:@"PLVDanmuSpeed"];

    if (self.roomData.channelInfo.barrageSpeed > 0) {
        defaultSpeed = self.roomData.channelInfo.barrageSpeed;
    }

    if (speedNumber) {
        return [speedNumber floatValue];
    } else {
        return defaultSpeed;
    }
}

#pragma mark - PLVLWChatroomViewModelProtocol

- (void)chatroomManager_danmu:(NSString * )content {
    [self insertDanmu:content];
}

@end
