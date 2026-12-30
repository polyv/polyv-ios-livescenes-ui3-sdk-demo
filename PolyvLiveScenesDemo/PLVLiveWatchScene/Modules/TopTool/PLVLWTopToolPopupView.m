//
//  PLVLWTopToolPopupView.m
//  PolyvLiveScenesDemo
//
//  Created by polyv on 2025/1/8.
//  Copyright © 2025 PLV. All rights reserved.
//

#import "PLVLWTopToolPopupView.h"
#import "PLVLWTopToolPopupContentView.h"
#import "PLVRoomData.h"

@interface PLVLWTopToolPopupView ()

@property (nonatomic, strong) UIView *gestureView;
@property (nonatomic, strong) PLVLWTopToolPopupContentView *contentView;
@property (nonatomic, weak) PLVRoomData *roomData;
@property (nonatomic, assign) BOOL isPortraitMode;
@end

@implementation PLVLWTopToolPopupView

#pragma mark -- lifecycle
- (void)layoutSubviews {
    [super layoutSubviews];

    CGFloat start_y = 300;
    CGFloat start_x = 0;
    CGFloat width = self.bounds.size.width;
    CGFloat height = self.bounds.size.height;
    BOOL fullScreen = UIScreen.mainScreen.bounds.size.width > UIScreen.mainScreen.bounds.size.height;
    if (fullScreen) {
        width = height;
        start_x = self.bounds.size.width - width;
        start_y = 0;
    }
    self.contentView.frame = CGRectMake(start_x, start_y, self.bounds.size.width, self.bounds.size.height - start_y);
    self.gestureView.frame = self.bounds;
}

#pragma mark init --
- (instancetype)initWithRoomData:(PLVRoomData *)roomData {
    return [self initWithRoomData:roomData isPortraitMode:YES];
}

- (instancetype)initWithRoomData:(PLVRoomData *)roomData isPortraitMode:(BOOL)isPortraitMode {
    if (self = [super init]) {
        _roomData = roomData;
        _isPortraitMode = isPortraitMode;

        [self setupUI];
    }
    return self;
}

- (void)setupUI{
    [self addSubview:self.gestureView];
    [self addSubview:self.contentView];
}

- (PLVLWTopToolPopupContentView *)contentView {
    if (!_contentView) {
        _contentView = [[PLVLWTopToolPopupContentView alloc] initWithRoomData:self.roomData isPortraitMode:self.isPortraitMode];
    }
    return _contentView;
}

- (UIView *)gestureView {
    if (!_gestureView) {
        _gestureView = [[UIView alloc] initWithFrame:self.bounds];
        _gestureView.backgroundColor = [UIColor clearColor];
        UITapGestureRecognizer *tapGesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(handleTapGesture:)];
        [_gestureView addGestureRecognizer:tapGesture];
    }
    return _gestureView;
}

- (void)handleTapGesture:(UITapGestureRecognizer *)gesture {
    [self removeFromSuperview];
}

- (void)showViewWithContentType:(NSInteger)contentType{
    // 确保UI操作在主线程执行
    if (![NSThread isMainThread]) {
        dispatch_async(dispatch_get_main_queue(), ^{
            [self showViewWithContentType:contentType];
        });
        return;
    }

    [self.contentView showWithType:contentType];
}

- (void)updateLiveStatus:(PLVLWLiveStatus)liveStatus {
    [self.contentView updateLiveStatus:liveStatus];
}

@end
