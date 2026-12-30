//
//  PLVLWKeyboardTextView.h
//  PolyvLiveScenesDemo
//
//  Created by Dhan on 2024/12/26.
//  Copyright © 2024 PLV. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

static NSInteger PLVLWKeyboardMaxTextLength = 200;

@interface PLVLWKeyboardTextView : UITextView

@property (nonatomic, assign, readonly) BOOL isInPlaceholder;

@property (nonatomic, strong, readonly) NSAttributedString *emptyContent;

- (void)changePlaceholderText:(NSString *)text;

- (void)setupWithFrame:(CGRect)frame;

- (void)startEdit;

- (void)endEdit;

- (void)clearText;

- (void)attributedTextDidChange;

- (UIColor *)editingTextColor;

- (NSString *)plvTextForRange:(NSRange)range;

- (void)replaceCharactersInRange:(NSRange)range withAttributedString:(NSAttributedString *)attrStr;

- (NSAttributedString *)convertTextWithEmoji:(NSString *)text;

@end

NS_ASSUME_NONNULL_END
