//
//  PLVLWMediaStageView.m
//  PolyvLiveScenesDemo
//
//  Created by Codex on 2026/5/8.
//  Copyright © 2026 PLV. All rights reserved.
//

#import "PLVLWMediaStageView.h"

#import "PLVDocumentView.h"
#import "PLVLWChatroomViewModel.h"
#import "PLVLWMediaView.h"
#import "PLVLWUtils.h"

#import <PLVFoundationSDK/PLVColorUtil.h>

@interface PLVLWMediaStageView ()

@property (nonatomic, strong) PLVRoomData *roomData;
@property (nonatomic, strong) PLVLWChatroomViewModel *chatViewModel;
@property (nonatomic, assign) BOOL portrait;
@property (nonatomic, strong) PLVLWMediaView *mediaView;
@property (nonatomic, strong, nullable) PLVDocumentView *pptView;
@property (nonatomic, strong) PLVLWLinkMicAreaView *linkMicAreaView;
@property (nonatomic, strong) PLVLWMediaFloatView *floatView;
@property (nonatomic, weak) id<PLVLWPlayerViewControllerProtocol> playerDelegate;
@property (nonatomic, weak) id<PLVLWLinkMicAreaViewDelegate> linkMicAreaViewDelegate;
@property (nonatomic, weak) id<PLVLWMediaFloatViewDelegate> floatViewDelegate;
@property (nonatomic, weak) id<PLVDocumentViewDelegate> documentViewDelegate;

@end

@implementation PLVLWMediaStageView

- (instancetype)initWithRoomData:(PLVRoomData *)roomData
                    chatViewModel:(PLVLWChatroomViewModel *)chatViewModel
                       isPortrait:(BOOL)isPortrait {
    self = [super initWithFrame:CGRectZero];
    if (self) {
        _roomData = roomData;
        _chatViewModel = chatViewModel;
        _portrait = isPortrait;
        self.backgroundColor = [UIColor clearColor];
    }
    return self;
}

- (void)setupWithPlayerDelegate:(id<PLVLWPlayerViewControllerProtocol>)playerDelegate
        linkMicAreaViewDelegate:(id<PLVLWLinkMicAreaViewDelegate>)linkMicAreaViewDelegate
              floatViewDelegate:(id<PLVLWMediaFloatViewDelegate>)floatViewDelegate
           documentViewDelegate:(id<PLVDocumentViewDelegate>)documentViewDelegate {
    self.playerDelegate = playerDelegate;
    self.linkMicAreaViewDelegate = linkMicAreaViewDelegate;
    self.floatViewDelegate = floatViewDelegate;
    self.documentViewDelegate = documentViewDelegate;

    if (_mediaView) {
        _mediaView.player.delegate = playerDelegate;
    }
    if (_linkMicAreaView) {
        _linkMicAreaView.delegate = linkMicAreaViewDelegate;
    }
    if (_floatView) {
        _floatView.delegate = floatViewDelegate;
    }
    if (_pptView) {
        _pptView.delegate = documentViewDelegate;
    }
}

- (void)installInitialSubviews {
    if (!self.mediaView.superview) {
        [self addSubview:self.mediaView];
    }
    if (!self.linkMicAreaView.superview) {
        [self addSubview:self.linkMicAreaView];
    }
}

- (void)destroyPPTView {
    if (_pptView) {
        [_pptView destroy];
        [_pptView removeFromSuperview];
        _pptView = nil;
    }
}

- (BOOL)pptViewCreated {
    return _pptView != nil;
}

- (BOOL)floatViewCreated {
    return _floatView != nil;
}

- (BOOL)linkMicAreaViewCreated {
    return _linkMicAreaView != nil;
}

#pragma mark - Content Routing

- (UIView *)currentMainContentView {
    return [self.mediaView.player currentContentViewForExchange];
}

- (void)displayContentViewOnMain:(UIView *)contentView {
    if (!contentView) {
        return;
    }
    [self.mediaView.player displayContentView:contentView];
}

- (void)restorePlayerDisplayViewOnMain {
    [self.mediaView.player displayContentView:self.mediaView.player.displayView];
}

- (UIView *)playerDisplayView {
    return self.mediaView.player.displayView;
}

- (UIView *)takeLinkMicExtraExternalView {
    UIView *externalView = self.linkMicAreaView.extraExternalView;
    self.linkMicAreaView.extraExternalView = nil;
    return externalView;
}

- (void)applyLinkMicExtraExternalView:(UIView *)externalView {
    self.linkMicAreaView.extraExternalView = externalView;
}

- (void)displayContentViewOnFloat:(UIView *)contentView {
    if (!contentView) {
        return;
    }
    [self.floatView displayExternalView:contentView];
}

- (void)setFloatViewVisible:(BOOL)visible animated:(BOOL)animated {
    [self.floatView setFloatViewVisible:visible animated:animated];
}

- (void)setPPTUserInteractionEnabled:(BOOL)enabled {
    if (_pptView) {
        _pptView.userInteractionEnabled = enabled;
    }
}

- (BOOL)isPPTView:(UIView *)view {
    return view && _pptView && view == _pptView;
}

#pragma mark - Getter

- (PLVLWMediaView *)mediaView {
    if (!_mediaView) {
        _mediaView = [[PLVLWMediaView alloc] initWithRoomData:self.roomData
                                                chatViewModel:self.chatViewModel
                                                   isPortrait:self.portrait];
        __weak typeof(self) weakSelf = self;
        _mediaView.updateSkinRect = ^(CGRect rect) {
            if (weakSelf.updateSkinRect) {
                weakSelf.updateSkinRect(rect);
            }
        };
        _mediaView.updateDisplayContentRect = ^(CGRect rect) {
            if (weakSelf.updateDisplayContentRect) {
                weakSelf.updateDisplayContentRect(rect);
            }
        };
        _mediaView.videoSizeChanged = ^(CGSize videoSize) {
            if (weakSelf.videoSizeChanged) {
                weakSelf.videoSizeChanged(videoSize);
            }
        };
        _mediaView.player.delegate = self.playerDelegate;
    }
    return _mediaView;
}

- (PLVLWLinkMicAreaView *)linkMicAreaView {
    if (!_linkMicAreaView) {
        _linkMicAreaView = [[PLVLWLinkMicAreaView alloc] initWithRoomData:self.roomData];
        _linkMicAreaView.delegate = self.linkMicAreaViewDelegate;
    }
    return _linkMicAreaView;
}

- (PLVLWMediaFloatView *)floatView {
    if (!_floatView) {
        _floatView = [[PLVLWMediaFloatView alloc] init];
        _floatView.delegate = self.floatViewDelegate;
    }
    return _floatView;
}

- (PLVDocumentView *)pptView {
    if (!_pptView && self.roomData.channelType != PLVChannelTypeAlone) {
        _pptView = [[PLVDocumentView alloc] initWithScene:PLVDocumentViewSceneCloudClass roomData:self.roomData];
        _pptView.delegate = self.documentViewDelegate;
        _pptView.backgroundColor = [PLVColorUtil colorFromHexString:@"#2B3045"];
        UIImage *pptBgImage = [PLVLWUtils imageForWatchResource:@"plvlw_media_ppt_placeholder"];
        if (pptBgImage) {
            [_pptView setBackgroudImage:pptBgImage widthScale:180.0 / 375.0];
        }
        [_pptView loadRequestWitParamString:@"hasPageBtn=0&useVisibleControl=true"];
        [_pptView openChangePPTPermission];
        if (self.roomData.videoType == PLVChannelVideoType_Playback) {
            __weak typeof(self) weakSelf = self;
            dispatch_async(dispatch_get_main_queue(), ^{
                if (weakSelf.pptViewDidRequestPlaybackStart) {
                    weakSelf.pptViewDidRequestPlaybackStart();
                }
            });
        }
    }
    return _pptView;
}

@end
