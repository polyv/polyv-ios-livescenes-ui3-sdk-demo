//
//  PLVLWMoreView.h
//  PolyvLiveScenesDemo
//
//  Created by polyv on 2025/2/18.
//  Copyright © 2025 PLV. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "PLVLWMoreModel.h"
#import "PLVLWMoreMenuItem.h"
#import "PLVLWBottomSheet.h"

NS_ASSUME_NONNULL_BEGIN

@class PLVLWMoreView;

@protocol PLVLWMoreViewDelegate <NSObject>

@optional
/// 点击只看主持人
- (void)moreViewDidTapOnlyTeacher:(PLVLWMoreView *)moreView didSelectItem:(PLVLWMoreMenuItem *)item;

/// 点击公告
- (void)moreViewDidTapBulletin:(PLVLWMoreView *)moreView;

/// 点击分享
- (void)moreViewDidTapShare:(PLVLWMoreView *)moreView;

/// 点击提现
- (void)moreViewDidTapWithdraw:(PLVLWMoreView *)moreView;

/// 点击画中画
- (void)moreViewDidTapPIP:(PLVLWMoreView *)moreView;

/// 点击播放设置
- (void)moreViewDidTapPipSetting:(PLVLWMoreView *)moreView;

/// 点击积分记录
- (void)moreViewDidTapPoints:(PLVLWMoreView *)moreView;

/// 点击举报
- (void)moreViewDidTapReport:(PLVLWMoreView *)moreView;

/// 点击音频播放
- (void)moreViewDidTapAudioPlay:(PLVLWMoreView *)moreView;

/// 清晰度切换
- (void)moreView:(PLVLWMoreView *)moreView didSelectRate:(NSString *)rate index:(NSInteger)index;

/// 播放速率切换
- (void)moreView:(PLVLWMoreView *)moreView didSelectPlayRate:(NSString *)playRate;

/// 线路切换
- (void)moreView:(PLVLWMoreView *)moreView didSelectRoute:(NSString *)route index:(NSInteger)index;

/// 语言切换
- (void)moreView:(PLVLWMoreView *)moreView didSelectLanguage:(NSString *)language;

@end

@interface PLVLWMoreView : UIView

@property (nonatomic, weak) id<PLVLWMoreViewDelegate> delegate;
@property (nonatomic, strong) PLVLWMoreModel *moreModel;

/// 显示清晰度选项
- (void)showQualityView;

/// 显示线路选项
- (void)showLineView;

/// 显示播放速率
- (void)showPlayRateView;

/// 默认显示更多 面板
- (void)show;

@end

NS_ASSUME_NONNULL_END
