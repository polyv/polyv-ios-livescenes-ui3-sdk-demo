//
//  PLVLWMediaFloatView.h
//  PolyvLiveScenesDemo
//
//  Created by Cursor AI on 2026/2/10.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@class PLVLWMediaFloatView;

@protocol PLVLWMediaFloatViewDelegate <NSObject>

/// 悬浮小窗被点击，请求与主画面交换内容
///
/// @param floatView 悬浮小窗本身
/// @param externalView 当前小窗中正在显示的视图
///
/// @return 主画面当前显示的视图，将显示到小窗中
- (UIView *)plvLWMediaFloatView:(PLVLWMediaFloatView *)floatView
 wantExchangeWithExternalView:(UIView *)externalView;

@end

/// LW 场景专用连麦小窗视图（正方形，可拖动）
@interface PLVLWMediaFloatView : UIView

@property (nonatomic, weak, nullable) id<PLVLWMediaFloatViewDelegate> delegate;

/// 承载外部内容视图的容器
@property (nonatomic, strong, readonly) UIView *contentContainerView;

/// 当前小窗中正在显示的内容视图（用于横竖屏切换时 floatView ↔ windowView 第一个 cell 的互搬）
@property (nonatomic, weak, readonly, nullable) UIView *currentDisplayedContentView;

/// 当前是否处于放大状态
@property (nonatomic, assign, readonly, getter=isEnlarged) BOOL enlarged;

/// 可拖动范围（相对于 superview 的坐标系，默认 CGRectZero 表示不限制）
@property (nonatomic, assign) CGRect draggableBounds;

/// 将当前 frame 约束到 draggableBounds 内，避免横竖屏或尺寸变化后小窗移出画面（借鉴 LC 思路，LW 采用约束而非每次重置位置以保留用户拖拽）
- (void)constrainFrameToDraggableBounds;

/// 显示外部内容视图（会替换之前的内容）
- (void)displayContentView:(UIView *)contentView;
/// 与 displayContentView: 行为一致，保留以兼容现有调用
- (void)displayExternalView:(UIView *)externalView;

/// 设置昵称文案
- (void)setNicknameLabalWithText:(NSString *)nicknameText;
/// 设置麦克风状态图标（开 / 关）
- (void)setMicStateImagesOpen:(nullable UIImage *)openImage closed:(nullable UIImage *)closedImage;
/// 更新麦克风状态显示
- (void)setMicOpen:(BOOL)open;

/// 设置小窗显隐
- (void)setFloatViewVisible:(BOOL)visible animated:(BOOL)animated;

/// 切换放大 / 缩小状态
- (void)toggleEnlarged;

/// 触发一次主/小窗视图交换（与点击小窗效果一致，用于程序化对齐主屏与主讲期望）
- (void)triggerViewExchangeEvent;

@end

NS_ASSUME_NONNULL_END
