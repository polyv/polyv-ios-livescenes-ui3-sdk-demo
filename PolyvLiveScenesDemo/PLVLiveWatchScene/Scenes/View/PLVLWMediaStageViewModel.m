//
//  PLVLWMediaStageViewModel.m
//  PolyvLiveScenesDemo
//
//  Created by Codex on 2026/5/8.
//  Copyright © 2026 PLV. All rights reserved.
//

#import "PLVLWMediaStageViewModel.h"

static CGFloat const kPLVLWLinkMicAreaWidthPad = 140.0;
static CGFloat const kPLVLWLinkMicAreaWidthPhone = 110.0;
static CGFloat const kPLVLWLinkMicAreaPaddingPad = 16.0;
static CGFloat const kPLVLWLinkMicAreaPaddingPhone = 8.0;
static CGFloat const kPLVLWLinkMicAreaPortraitHeight = 98.0;
static CGFloat const kPLVLWLinkMicAreaIPhoneXExtraRightPadding = 8.0;

@implementation PLVLWRoomStageContext
@end

@implementation PLVLWMediaStageGeometryDecision
@end

@implementation PLVLWMediaStageRoutingDecision
@end

@implementation PLVLWMediaStageViewModel

- (BOOL)isThreeScreenModeWithChannelType:(PLVChannelType)channelType {
    return channelType == PLVChannelTypePPT;
}

- (BOOL)pptOnMainSiteWithCurrentContentView:(UIView *)currentContentView
                                    pptView:(UIView *)pptView {
    return currentContentView && currentContentView == pptView;
}

- (BOOL)shouldShowLinkMicAreaViewWithFullScreen:(BOOL)fullScreen
                                threeScreenMode:(BOOL)threeScreenMode
                                      inRTCRoom:(BOOL)inRTCRoom
                                   rtcUserCount:(NSInteger)rtcUserCount {
    (void)fullScreen;
    NSInteger totalViewCount = [self totalViewCountWithThreeScreenMode:threeScreenMode rtcUserCount:rtcUserCount];
    NSInteger thresholdCount = threeScreenMode ? totalViewCount : rtcUserCount;
    return inRTCRoom && thresholdCount > 2;
}

- (BOOL)shouldShowFloatViewWithFullScreen:(BOOL)fullScreen
                          threeScreenMode:(BOOL)threeScreenMode
                                inRTCRoom:(BOOL)inRTCRoom
                                inLinkMic:(BOOL)inLinkMic
                             rtcUserCount:(NSInteger)rtcUserCount
                    channelLiveOrPlayback:(BOOL)channelLiveOrPlayback {
    if (threeScreenMode) {
        if (!inRTCRoom && channelLiveOrPlayback) {
            return YES;
        }
        if (inLinkMic && channelLiveOrPlayback) {
            return YES;
        }
        return NO;
    }

    if (!inLinkMic) {
        return NO;
    }
    if (rtcUserCount <= 2) {
        return YES;
    }
    return !fullScreen;
}

- (BOOL)shouldHideFloatViewInLandscapeWithFullScreen:(BOOL)fullScreen
                                     threeScreenMode:(BOOL)threeScreenMode
                                           inRTCRoom:(BOOL)inRTCRoom
                                        rtcUserCount:(NSInteger)rtcUserCount {
    if (!fullScreen || !inRTCRoom) {
        return NO;
    }
    if (threeScreenMode) {
        return NO;
    }
    NSInteger totalViewCount = [self totalViewCountWithThreeScreenMode:threeScreenMode rtcUserCount:rtcUserCount];
    NSInteger thresholdCount = threeScreenMode ? totalViewCount : rtcUserCount;
    return thresholdCount > 2;
}

- (UIView *)extraExternalViewForThreeScreenMode:(BOOL)threeScreenMode
                                      inLinkMic:(BOOL)inLinkMic
                                      pptOnMain:(BOOL)pptOnMain
                                        pptView:(UIView *)pptView {
    if (!threeScreenMode || !inLinkMic) {
        return nil;
    }
    return pptOnMain ? nil : pptView;
}

- (UIView *)floatContentViewForThreeScreenWithoutLinkMicWithPPTView:(UIView *)pptView
                                                  playerDisplayView:(UIView *)playerDisplayView
                                                    currentMainView:(UIView *)currentMainView
                                            viewFromWindowFirstCell:(UIView *)viewFromWindowFirstCell {
    if (viewFromWindowFirstCell) {
        return viewFromWindowFirstCell;
    }
    if (currentMainView == pptView) {
        return playerDisplayView;
    }
    return pptView;
}

- (BOOL)shouldProtectLocalFloatExchangeWithInLinkMic:(BOOL)inLinkMic
                              currentFloatUserIsLocal:(BOOL)currentFloatUserIsLocal {
    return inLinkMic && currentFloatUserIsLocal;
}

- (PLVLWMediaStageGeometryDecision *)geometryDecisionWithContext:(PLVLWRoomStageContext *)context {
    PLVLWMediaStageGeometryDecision *decision = [[PLVLWMediaStageGeometryDecision alloc] init];
    decision.showLinkMicAreaView = [self shouldShowLinkMicAreaViewWithFullScreen:context.fullScreen
                                                                   threeScreenMode:context.threeScreenMode
                                                                         inRTCRoom:context.inRTCRoom
                                                                      rtcUserCount:context.rtcUserCount];
    if (!decision.showLinkMicAreaView) {
        decision.linkMicAreaHeight = 0;
        decision.linkMicAreaWidth = 0;
        decision.mediaRightAreaWidth = 0;
    } else if (context.fullScreen) {
        CGFloat commonPadding = context.isPad ? kPLVLWLinkMicAreaPaddingPad : kPLVLWLinkMicAreaPaddingPhone;
        CGFloat width = (context.isPad ? kPLVLWLinkMicAreaWidthPad : kPLVLWLinkMicAreaWidthPhone) + context.safeAreaRight + commonPadding;
        if (context.iPhoneXSeries) {
            width += kPLVLWLinkMicAreaIPhoneXExtraRightPadding;
        }
        decision.linkMicAreaHeight = 0;
        decision.linkMicAreaWidth = width;
        decision.mediaRightAreaWidth = width;
    } else {
        decision.linkMicAreaHeight = kPLVLWLinkMicAreaPortraitHeight;
        decision.linkMicAreaWidth = 0;
        decision.mediaRightAreaWidth = 0;
    }
    decision.shouldReloadLinkMicWindows = decision.showLinkMicAreaView || (!context.fullScreen && context.inLinkMic);
    return decision;
}

- (PLVLWMediaStageRoutingDecision *)routingDecisionWithContext:(PLVLWRoomStageContext *)context {
    PLVLWMediaStageRoutingDecision *decision = [[PLVLWMediaStageRoutingDecision alloc] init];
    decision.showFloatView = [self shouldShowFloatViewWithFullScreen:context.fullScreen
                                                      threeScreenMode:context.threeScreenMode
                                                            inRTCRoom:context.inRTCRoom
                                                            inLinkMic:context.inLinkMic
                                                         rtcUserCount:context.rtcUserCount
                                                channelLiveOrPlayback:context.channelLiveOrPlayback];
    decision.hideFloatViewInLandscape = [self shouldHideFloatViewInLandscapeWithFullScreen:context.fullScreen
                                                                             threeScreenMode:context.threeScreenMode
                                                                                   inRTCRoom:context.inRTCRoom
                                                                                rtcUserCount:context.rtcUserCount];
    decision.extraExternalView = [self extraExternalViewForThreeScreenMode:context.threeScreenMode
                                                                  inLinkMic:context.inLinkMic
                                                                  pptOnMain:context.pptOnMain
                                                                    pptView:context.pptView];
    return decision;
}

#pragma mark - Private

- (NSInteger)totalViewCountWithThreeScreenMode:(BOOL)threeScreenMode
                                  rtcUserCount:(NSInteger)rtcUserCount {
    NSInteger baseViewCount = threeScreenMode ? 1 : 0;
    return baseViewCount + rtcUserCount;
}

@end
