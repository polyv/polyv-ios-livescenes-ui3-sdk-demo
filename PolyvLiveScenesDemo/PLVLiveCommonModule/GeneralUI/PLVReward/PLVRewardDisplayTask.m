//
//  PLVRewardDisplayTask.m
//  PolyvLiveScenesDemo
//
//  Created by Lincal on 2019/12/8.
//  Copyright © 2019 polyv. All rights reserved.
//

#import "PLVRewardDisplayTask.h"
#import "PLVRewardDisplayView.h"

@interface PLVRewardDisplayTask ()

/// 所分配的下标(默认-1，表示未分配)
@property (nonatomic, assign) NSInteger index;

@end

@implementation PLVRewardDisplayTask

@synthesize executing = _executing;
@synthesize finished = _finished;

- (void)dealloc{
    if (self.willDeallocBlock) {self.willDeallocBlock(self.index);}
}

- (instancetype)init{
    if (self = [super init]) {
        self.index = -1;
    }
    return self;
}

- (void)start{
    if (!self.isExecuting) self.executing = YES;
    __weak typeof(self) weakSelf = self;
    dispatch_async(dispatch_get_main_queue(), ^{
        [weakSelf showDisplayView];
    });
}

- (void)setFinished:(BOOL)finished {
    [self willChangeValueForKey:@"isFinished"];
    _finished = finished;
    [self didChangeValueForKey:@"isFinished"];
}

- (void)setExecuting:(BOOL)executing {
    [self willChangeValueForKey:@"isExecuting"];
    _executing = executing;
    [self didChangeValueForKey:@"isExecuting"];
}

- (void)showDisplayView{
    if (self.willShowBlock) {
        NSInteger index = self.willShowBlock(self.model);
        if (index < 0) { return; }
        self.index = index;
    }else{
        return;
    }
    CGFloat displayViewWidth = PLVDisplayViewWidth;
    CGFloat displayViewHeight = PLVLWDisplayViewHeight;
    CGFloat safeLeft = 0;
    if (@available(iOS 11.0, *)) {
        safeLeft = self.superView.safeAreaInsets.left;
        if (safeLeft <= 0.0 && self.superView.window) {
            safeLeft = self.superView.window.safeAreaInsets.left;
        }
    }
    float x = - displayViewWidth;
    float y = 0;
    BOOL isInterfaceLandscape = NO;
    if (@available(iOS 13.0, *)) {
        UIInterfaceOrientation orientation = self.superView.window.windowScene.interfaceOrientation;
        isInterfaceLandscape = UIInterfaceOrientationIsLandscape(orientation);
    } else {
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
        isInterfaceLandscape = UIInterfaceOrientationIsLandscape([UIApplication sharedApplication].statusBarOrientation);
#pragma clang diagnostic pop
    }
    // 限制：仅 LW 横屏皮肤（PLVLWHomeSkinContainer.rewardDisplayContainerView）启用 bottomBar+40 逻辑
    BOOL enableLWLandscapeLayout = (self.superView.tag == 983041); // 0x0F0001
    if (isInterfaceLandscape && enableLWLandscapeLayout) {
        // 新版观看场景：横屏时横幅从底部工具栏上方开始排列
        // 期望：横幅底部距离 bottomBarTop 固定 40
        const CGFloat bottomToolBarHeight = 90.0;
        const CGFloat bottomSpacing = 40.0;
        const CGFloat railSpacing = 4.0;
        CGFloat bottomBarTop = CGRectGetHeight(self.superView.bounds) - bottomToolBarHeight;
        CGFloat baseY = bottomBarTop - bottomSpacing - displayViewHeight; // index=0 的 y
        y = baseY - (displayViewHeight + railSpacing) * self.index;
        // 刘海屏横屏：横幅避开左侧安全区
        x = safeLeft - displayViewWidth;
    } else {
        static const CGFloat kPLVLWRewardRailSpacing = 4.0;
        y = (displayViewHeight + kPLVLWRewardRailSpacing) * self.index;
    }
    CGRect originRect = CGRectMake(x, y, displayViewWidth, displayViewHeight);
    CGFloat finalX = (isInterfaceLandscape && enableLWLandscapeLayout) ? safeLeft : 0;
    CGRect finalRect = CGRectMake(finalX, y, displayViewWidth, displayViewHeight);

    __weak typeof(self) weakSelf = self;

    PLVRewardDisplayView * view = [PLVRewardDisplayView displayViewWithModel:self.model goodsNum:self.goodsNum personName:self.personName personAvatar:nil];
    [view updateUserLevels:self.userLevels personName:self.personName];
    view.willRemoveBlock = ^{
        if (weakSelf.isExecuting) weakSelf.executing = NO;
        if (!weakSelf.isFinished) weakSelf.finished = YES;
    };
    view.frame = originRect;
    [self.superView addSubview:view];

    [UIView animateWithDuration:0.33 delay:0 options:UIViewAnimationOptionCurveEaseInOut animations:^{
        view.frame = finalRect;
    } completion:^(BOOL finished) {
        [view showNumAnimation];
    }];
}

@end
