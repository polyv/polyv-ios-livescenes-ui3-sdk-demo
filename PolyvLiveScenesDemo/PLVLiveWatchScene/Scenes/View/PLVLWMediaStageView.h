//
//  PLVLWMediaStageView.h
//  PolyvLiveScenesDemo
//
//  Created by Codex on 2026/5/8.
//  Copyright © 2026 PLV. All rights reserved.
//

#import <UIKit/UIKit.h>

#import "PLVRoomData.h"
#import "PLVLWPlayerViewController.h"
#import "PLVLWLinkMicAreaView.h"
#import "PLVLWMediaFloatView.h"

NS_ASSUME_NONNULL_BEGIN

@class PLVLWChatroomViewModel;
@class PLVLWMediaView;
@class PLVDocumentView;
@protocol PLVDocumentViewDelegate;

/// LiveWatch 媒体舞台层，统一持有播放器、文档、连麦窗口、小窗等画面组件。
/// @note 负责媒体子组件初始化和挂载，不负责三分屏/连麦交换策略。
@interface PLVLWMediaStageView : UIView

@property (nonatomic, strong, readonly) PLVLWMediaView *mediaView;
@property (nonatomic, strong, readonly, nullable) PLVDocumentView *pptView;
@property (nonatomic, strong, readonly) PLVLWLinkMicAreaView *linkMicAreaView;
@property (nonatomic, strong, readonly) PLVLWMediaFloatView *floatView;

@property (nonatomic, assign, readonly) BOOL pptViewCreated;
@property (nonatomic, assign, readonly) BOOL floatViewCreated;
@property (nonatomic, assign, readonly) BOOL linkMicAreaViewCreated;

@property (nonatomic, copy, nullable) void (^updateSkinRect)(CGRect rect);
@property (nonatomic, copy, nullable) void (^updateDisplayContentRect)(CGRect rect);
@property (nonatomic, copy, nullable) void (^videoSizeChanged)(CGSize videoSize);
@property (nonatomic, copy, nullable) void (^pptViewDidRequestPlaybackStart)(void);

- (instancetype)initWithRoomData:(PLVRoomData *)roomData
                    chatViewModel:(PLVLWChatroomViewModel *)chatViewModel
                       isPortrait:(BOOL)isPortrait;

- (instancetype)init NS_UNAVAILABLE;
- (instancetype)initWithFrame:(CGRect)frame NS_UNAVAILABLE;

- (void)setupWithPlayerDelegate:(id<PLVLWPlayerViewControllerProtocol>)playerDelegate
          linkMicAreaViewDelegate:(id<PLVLWLinkMicAreaViewDelegate>)linkMicAreaViewDelegate
                floatViewDelegate:(id<PLVLWMediaFloatViewDelegate>)floatViewDelegate
             documentViewDelegate:(id<PLVDocumentViewDelegate>)documentViewDelegate;

- (void)installInitialSubviews;
- (void)destroyPPTView;

- (UIView * _Nullable)currentMainContentView;
- (void)displayContentViewOnMain:(UIView *)contentView;
- (void)restorePlayerDisplayViewOnMain;
- (UIView *)playerDisplayView;

- (UIView * _Nullable)takeLinkMicExtraExternalView;
- (void)applyLinkMicExtraExternalView:(UIView * _Nullable)externalView;

- (void)displayContentViewOnFloat:(UIView *)contentView;
- (void)setFloatViewVisible:(BOOL)visible animated:(BOOL)animated;
- (void)setPPTUserInteractionEnabled:(BOOL)enabled;
- (BOOL)isPPTView:(UIView * _Nullable)view;

@end

NS_ASSUME_NONNULL_END
