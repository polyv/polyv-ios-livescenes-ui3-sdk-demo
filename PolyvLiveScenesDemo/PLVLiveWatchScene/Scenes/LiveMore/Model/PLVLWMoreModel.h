//
//  PLVLWMoreModel.h
//  PolyvLiveScenesDemo
//
//  Created by polyv on 2025/2/20.
//  Copyright © 2025 PLV. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface PLVLWMoreModel : NSObject

/// 线路数量
@property (nonatomic, assign) NSInteger routesCount;
/// 清晰度数组
@property (nonatomic, copy) NSArray<NSString *> *codeRatesOptions;
/// 当前清晰度（用于切换面板默认选中）
@property (nonatomic, copy) NSString *selectedCodeRate;

/// 是否直播中
@property (nonatomic, assign) BOOL isLive;

/// 是否回放
@property (nonatomic, assign) BOOL isPlayback;

/// 是否正在播放片头广告
@property (nonatomic, assign) BOOL advertPlaying;

/// 是否只看讲师
@property (nonatomic, assign) BOOL onlyTeacher;


@end

NS_ASSUME_NONNULL_END
