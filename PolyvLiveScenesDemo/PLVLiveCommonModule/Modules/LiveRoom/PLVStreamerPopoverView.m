//
//  PLVStreamerPopoverView.m
//  PolyvLiveScenesDemo
//
//  Created by Sakya on 2024/5/13.
//  Copyright © 2024 PLV. All rights reserved.
//

#import "PLVStreamerPopoverView.h"
#import "PLVRoomData.h"
#import <PLVLiveScenesSDK/PLVLiveScenesSDK.h>

@interface PLVStreamerPopoverView()

#pragma mark UI
@property (nonatomic, strong) PLVStreamerInteractGenericView *interactView;
@property (nonatomic, strong) PLVStreamerInteractGenericView *luckyBagInteractView;

@property (nonatomic, weak) PLVRoomData *roomData;

@end

@implementation PLVStreamerPopoverView

#pragma mark - init
- (instancetype)initWithRoomData:(PLVRoomData *)roomData {
    self = [super init];
    if (self) {
        self.backgroundColor = [UIColor clearColor];
        self.roomData = roomData;

        [self setupUI];
    }
    return self;
}

- (void)setupUI {
    [self addSubview:self.interactView];
    [self addSubview:self.luckyBagInteractView];
}

#pragma mark - layout
- (void)layoutSubviews {
    [super layoutSubviews];
    self.interactView.frame = self.bounds;
    self.luckyBagInteractView.frame = self.bounds;
}

#pragma mark - [ Override ]

- (UIView *)hitTest:(CGPoint)point withEvent:(UIEvent *)event {
    UIView *hitView = [super hitTest:point withEvent:event];
    if (hitView == self){
        return nil;
    }
    return hitView;
}

#pragma mark - [ Private Method ]

#pragma mark Getter
- (PLVStreamerInteractGenericView *)interactView {
    if (!_interactView) {
        _interactView = [[PLVStreamerInteractGenericView alloc] initWithRoomData:self.roomData];
        _interactView.autoresizingMask = UIViewAutoresizingFlexibleHeight | UIViewAutoresizingFlexibleWidth;
        [_interactView loadInteractWebView];
    }
    return _interactView;
}

- (PLVStreamerInteractGenericView *)luckyBagInteractView {
    if (!_luckyBagInteractView) {
        _luckyBagInteractView = [[PLVStreamerInteractGenericView alloc] initWithRoomData:self.roomData webViewURLString:PLVLiveConstantsStreamerLuckyBagWebViewURL];
        _luckyBagInteractView.autoresizingMask = UIViewAutoresizingFlexibleHeight | UIViewAutoresizingFlexibleWidth;
        [_luckyBagInteractView loadInteractWebView];
    }
    return _luckyBagInteractView;
}

@end
