//
//  PLVLWNewMessageView.m
//  PolyvLiveScenesDemo
//
//  Created by Dhan on 2024/12/25.
//  Copyright © 2024 PLV. All rights reserved.
//

#import "PLVLWNewMessageView.h"
#import "PLVLWUtils.h"
#import "PLVMultiLanguageManager.h"
#import <PLVFoundationSDK/PLVColorUtil.h>

@interface PLVLWNewMessageView ()

@property (nonatomic, assign) NSUInteger messageCount;

@property (nonatomic, strong) UILabel *label;

@property (nonatomic, strong) NSAttributedString *attachmentString;

@end

@implementation PLVLWNewMessageView

#pragma mark - Life Cycle

- (instancetype)init {
    self = [super init];
    if (self) {
        self.backgroundColor = [PLVColorUtil colorFromHexString:@"#3F76FC"];
        self.layer.cornerRadius = 12.5;
        self.layer.masksToBounds = YES;

        [self addSubview:self.label];
        UITapGestureRecognizer *tapGesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapAction:)];
        [self addGestureRecognizer:tapGesture];
    }
    return self;
}

- (void)layoutSubviews {
    self.label.frame = self.bounds;
}

#pragma mark - Getter & Setter

- (UILabel *)label {
    if (!_label) {
        _label = [[UILabel alloc] init];
        _label.textColor = [UIColor whiteColor];
        _label.font = [UIFont fontWithName:@"PingFangSC-Regular" size:12];
        _label.textAlignment = NSTextAlignmentCenter;
        _label.attributedText = [self labelText];
    }
    return _label;
}

- (NSAttributedString *)attachmentString {
    if (!_attachmentString) {
        UIImage *image = [PLVLWUtils imageForWatchResource:@"plvlw_newmessage_arrow_icon"];
        NSTextAttachment *attachment = [[NSTextAttachment alloc] init];
        [attachment setImage:image];
        attachment.bounds = CGRectMake(0, -1, 12, 12);
        _attachmentString = [NSAttributedString attributedStringWithAttachment:attachment];
    }
    return _attachmentString;
}

#pragma mark - Public

- (void)updateMessageCount:(NSUInteger)count {
    self.messageCount = count;
    NSAttributedString *attributedString = [self labelText];
    self.label.attributedText = attributedString;
    CGSize stringSize = [attributedString boundingRectWithSize:CGSizeMake(100, 25) options:0 context:nil].size;
    CGRect rect = self.frame;
    rect.size.width = stringSize.width + 8 * 2;
    self.frame = rect;
}

- (void)show {
    if (self.hidden == NO) {
        return;
    }
    self.hidden = NO;
}

- (void)hidden {
    if (self.hidden) {
        return;
    }
    self.hidden = YES;
    [self updateMessageCount:0];
}

#pragma mark - Private

- (NSAttributedString *)labelText {
    NSMutableAttributedString *muString = [[NSMutableAttributedString alloc] init];

    NSString *string = [NSString stringWithFormat:PLVLocalizedString(@"%zd条新消息 "), self.messageCount];
    if (self.messageCount > 999) {
        string = PLVLocalizedString(@"999+条新消息 ");
    }
    NSAttributedString *attributedString = [[NSAttributedString alloc] initWithString:string];

    [muString appendAttributedString:attributedString];
    [muString appendAttributedString:self.attachmentString];
    return [muString copy];
}

#pragma mark - Action
- (void)tapAction:(UIGestureRecognizer *)gestureRecognizer {
    [self hidden];
    _tapActionHandler ? _tapActionHandler() : nil;
}
@end
