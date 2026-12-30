//
//  PLVLWDocumentPageTool.m
//  PolyvLiveScenesDemo
//
//  Created by Cursor AI on 2026/5/5.
//  Copyright © 2026 PLV. All rights reserved.
//

#import "PLVLWDocumentPageTool.h"
#import "../../../../Resource/PLVLWUtils.h"

@interface PLVLWDocumentPageTool ()

@property (nonatomic, strong) UIButton *previousButton;
@property (nonatomic, strong) UIButton *nextButton;
@property (nonatomic, strong) UIButton *pageNumButton;

@property (nonatomic, assign) CGFloat viewWidth;
@property (nonatomic, assign) NSUInteger currentPageNumber;
@property (nonatomic, assign) NSUInteger totalPageNumber;
@property (nonatomic, assign) NSUInteger maxNextPageNumber;
@property (nonatomic, assign) CGFloat pageNumLabelWidth;
@property (nonatomic, assign) BOOL mainSpeakerPPTOnMain;

@end

@implementation PLVLWDocumentPageTool

#pragma mark - Life Cycle

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.hidden = YES;
        self.backgroundColor = [UIColor colorWithWhite:0 alpha:0.5];
        self.layer.cornerRadius = 18.0;
        self.layer.masksToBounds = YES;

        [self addSubview:self.previousButton];
        [self addSubview:self.pageNumButton];
        [self addSubview:self.nextButton];
    }
    return self;
}

- (void)layoutSubviews {
    [super layoutSubviews];

    CGFloat buttonWidth = 20.0;
    CGFloat padding = 8.0;
    CGFloat labelHeight = 17.0;
    CGFloat viewHeight = CGRectGetHeight(self.bounds);

    self.previousButton.frame = CGRectMake(padding,
                                           (viewHeight - buttonWidth) / 2.0,
                                           buttonWidth,
                                           buttonWidth);
    self.pageNumButton.frame = CGRectMake(CGRectGetMaxX(self.previousButton.frame) + padding,
                                          (viewHeight - labelHeight) / 2.0,
                                          self.pageNumLabelWidth,
                                          labelHeight);
    self.nextButton.frame = CGRectMake(CGRectGetMaxX(self.pageNumButton.frame) + padding,
                                       (viewHeight - buttonWidth) / 2.0,
                                       buttonWidth,
                                       buttonWidth);
}

#pragma mark - Public

- (void)setupPageNumber:(NSUInteger)pageNumber totalPage:(NSUInteger)totalPage maxNextNumber:(NSUInteger)maxNextNumber {
    self.currentPageNumber = pageNumber + 1;
    self.totalPageNumber = totalPage;
    self.maxNextPageNumber = maxNextNumber + 1;

    self.hidden = !(self.mainSpeakerPPTOnMain && totalPage > 0);
    self.previousButton.enabled = self.currentPageNumber > 1;
    self.nextButton.enabled = self.currentPageNumber < self.maxNextPageNumber;

    [self setupPageNum:self.currentPageNumber totalNum:totalPage];
    [self setNeedsLayout];
    [self.superview setNeedsLayout];
}

- (void)setupMainSpeakerPPTOnMain:(BOOL)mainSpeakerPPTOnMain {
    self.mainSpeakerPPTOnMain = mainSpeakerPPTOnMain;
    self.hidden = !(mainSpeakerPPTOnMain && self.totalPageNumber > 0);
}

#pragma mark - Private

- (void)setupPageNum:(NSUInteger)currentNum totalNum:(NSUInteger)totalNum {
    CGFloat buttonWidth = 20.0;
    CGFloat padding = 8.0;
    NSString *pageNumString = [NSString stringWithFormat:@"%zd/%zd", currentNum, totalNum];
    NSAttributedString *attr = [[NSAttributedString alloc] initWithString:pageNumString
                                                               attributes:@{NSFontAttributeName: [UIFont systemFontOfSize:12.0]}];
    CGFloat pageNumWidth = [attr boundingRectWithSize:CGSizeMake(CGFLOAT_MAX, CGFLOAT_MAX)
                                              options:NSStringDrawingUsesLineFragmentOrigin | NSStringDrawingUsesFontLeading
                                              context:nil].size.width;
    self.pageNumLabelWidth = pageNumWidth + 16.0;
    self.viewWidth = buttonWidth * 2 + self.pageNumLabelWidth + padding * 4;
    [self.pageNumButton setTitle:pageNumString forState:UIControlStateNormal];
}

#pragma mark - Event

- (void)previousButtonAction {
    if (self.currentPageNumber <= 1) {
        self.previousButton.enabled = NO;
        return;
    }

    if (self.delegate &&
        [self.delegate respondsToSelector:@selector(documentPageTool:didChangePageWithType:)]) {
        [self.delegate documentPageTool:self didChangePageWithType:PLVChangePPTPageTypePreviousStep];
    }
}

- (void)nextButtonAction {
    if (self.currentPageNumber >= self.maxNextPageNumber) {
        self.nextButton.enabled = NO;
        return;
    }

    if (self.delegate &&
        [self.delegate respondsToSelector:@selector(documentPageTool:didChangePageWithType:)]) {
        [self.delegate documentPageTool:self didChangePageWithType:PLVChangePPTPageTypeNextStep];
    }
}

- (void)pageNumButtonAction {
    if (self.delegate &&
        [self.delegate respondsToSelector:@selector(documentPageTool:didChangePageWithType:)]) {
        [self.delegate documentPageTool:self didChangePageWithType:PLVChangePPTPageTypePPTBtnBack];
    }
}

#pragma mark - Getter

- (UIButton *)previousButton {
    if (!_previousButton) {
        _previousButton = [UIButton buttonWithType:UIButtonTypeCustom];
        [_previousButton setImage:[PLVLWUtils imageForWatchResource:@"plvlw_media_skin_ppt_previous"] forState:UIControlStateNormal];
        [_previousButton setImage:[PLVLWUtils imageForWatchResource:@"plvlw_media_skin_ppt_previous_disable"] forState:UIControlStateDisabled];
        [_previousButton addTarget:self action:@selector(previousButtonAction) forControlEvents:UIControlEventTouchUpInside];
    }
    return _previousButton;
}

- (UIButton *)nextButton {
    if (!_nextButton) {
        _nextButton = [UIButton buttonWithType:UIButtonTypeCustom];
        [_nextButton setImage:[PLVLWUtils imageForWatchResource:@"plvlw_media_skin_ppt_next"] forState:UIControlStateNormal];
        [_nextButton setImage:[PLVLWUtils imageForWatchResource:@"plvlw_media_skin_ppt_next_disable"] forState:UIControlStateDisabled];
        [_nextButton addTarget:self action:@selector(nextButtonAction) forControlEvents:UIControlEventTouchUpInside];
    }
    return _nextButton;
}

- (UIButton *)pageNumButton {
    if (!_pageNumButton) {
        _pageNumButton = [UIButton buttonWithType:UIButtonTypeCustom];
        _pageNumButton.titleLabel.textColor = [UIColor whiteColor];
        _pageNumButton.titleLabel.font = [UIFont systemFontOfSize:14.0];
        _pageNumButton.titleLabel.textAlignment = NSTextAlignmentCenter;
        [_pageNumButton addTarget:self action:@selector(pageNumButtonAction) forControlEvents:UIControlEventTouchUpInside];
    }
    return _pageNumButton;
}

@end
