//
//  PLVLWLinkMicPreviewView.h
//  PolyvLiveScenesDemo
//
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(NSUInteger, PLVLWCancelLinkMicInvitationReason) {
    PLVLWCancelLinkMicInvitationReason_Manual = 1,      // 主动手动取消连麦邀请
    PLVLWCancelLinkMicInvitationReason_Timeout = 2,     // 超时取消连麦邀请
    PLVLWCancelLinkMicInvitationReason_Permissions = 3, // 未授权音视频权限连麦邀请
};

@class PLVLWLinkMicPreviewView;

@protocol PLVLWLinkMicPreviewViewDelegate <NSObject>

/// 同意 连麦邀请
/// @param linkMicPreView 邀请连麦的预览视图
- (void)plvLWLinkMicPreviewViewAcceptLinkMicInvitation:(PLVLWLinkMicPreviewView *)linkMicPreView;

/// 取消 连麦邀请
/// @param linkMicPreView 邀请连麦的预览视图
/// @param reason 连麦邀请取消的原因
- (void)plvLWLinkMicPreviewView:(PLVLWLinkMicPreviewView *)linkMicPreView
   cancelLinkMicInvitationReason:(PLVLWCancelLinkMicInvitationReason)reason;

/// 需要获取 连麦邀请 剩余的等待时间
/// @param linkMicPreView 邀请连麦的预览视图
/// @param callback 获取剩余时间的回调
- (void)plvLWLinkMicPreviewView:(PLVLWLinkMicPreviewView *)linkMicPreView
                 inviteLinkMicTTL:(void (^)(NSInteger ttl))callback;

@end

/// 邀请连麦预览视图模块（LW 场景）
@interface PLVLWLinkMicPreviewView : UIView

@property (nonatomic, weak) id <PLVLWLinkMicPreviewViewDelegate> delegate;
/// 当前频道是否只开启音频连麦
@property (nonatomic, assign) BOOL isOnlyAudio;
/// 摄像头是否已打开
@property (nonatomic, assign, readonly) BOOL cameraOpen;
/// 麦克风是否已打开
@property (nonatomic, assign, readonly) BOOL micOpen;

/// 是否显示邀请连麦预览视图
/// @param show 是否显示  YES 显示，NO 关闭
- (void)showLinkMicPreviewView:(BOOL)show;

@end

NS_ASSUME_NONNULL_END
