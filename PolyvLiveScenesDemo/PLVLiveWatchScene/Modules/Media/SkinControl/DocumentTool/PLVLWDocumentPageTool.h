//
//  PLVLWDocumentPageTool.h
//  PolyvLiveScenesDemo
//
//  Created by Cursor AI on 2026/5/5.
//  Copyright © 2026 PLV. All rights reserved.
//

#import <UIKit/UIKit.h>
#import <PLVLiveScenesSDK/PLVLiveScenesSDK.h>

NS_ASSUME_NONNULL_BEGIN

@class PLVLWDocumentPageTool;

@protocol PLVLWDocumentPageToolDelegate <NSObject>

- (void)documentPageTool:(PLVLWDocumentPageTool *)documentPageTool didChangePageWithType:(PLVChangePPTPageType)type;

@end

/// 观看场景 PPT 翻页工具
@interface PLVLWDocumentPageTool : UIView

@property (nonatomic, weak) id<PLVLWDocumentPageToolDelegate> delegate;

/// 视图当前宽度，动态计算后的结果
@property (nonatomic, assign, readonly) CGFloat viewWidth;

/// 更新文档页码
- (void)setupPageNumber:(NSUInteger)pageNumber totalPage:(NSUInteger)totalPage maxNextNumber:(NSUInteger)maxNextNumber;

/// 设置 PPT 是否在主屏
- (void)setupMainSpeakerPPTOnMain:(BOOL)mainSpeakerPPTOnMain;

@end

NS_ASSUME_NONNULL_END
