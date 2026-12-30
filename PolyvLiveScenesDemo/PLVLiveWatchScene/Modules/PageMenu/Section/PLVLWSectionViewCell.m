//
//  PLVLWSectionViewCell.m
//  PolyvLiveScenesDemo
//
//  Created by polyv on 2024/12/19.
//  Copyright © 2024 PLV. All rights reserved.
//

#import "PLVLWSectionViewCell.h"
#import <PLVFoundationSDK/PLVFoundationSDK.h>
#import "PLVLWUtils.h"

@interface PLVLWSectionViewCell ()

@property (nonatomic, strong) UIView *line;

@end

@implementation PLVLWSectionViewCell

#pragma mark - Life Cycle

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    self = [super initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:reuseIdentifier];
    return self;
}

- (void)awakeFromNib {
    [super awakeFromNib];
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];
    [self.line setBackgroundColor:PLV_UIColorFromRGB(@"#000000")];
}

- (void)setSection:(PLVLivePlaybackSectionModel *)section {
    _section = section;
    self.detailTextLabel.text = [PLVFdUtil secondsToString2:section.timeStamp] ;
    self.textLabel.text = section.title;
    self.detailTextLabel.textColor = PLV_UIColorFromRGB(@"#ADADC0");
    self.detailTextLabel.highlightedTextColor = PLV_UIColorFromRGB(@"#78A7ED");
    self.textLabel.textColor = PLV_UIColorFromRGB(@"#ADADC0");
    self.textLabel.highlightedTextColor = PLV_UIColorFromRGB(@"#78A7ED");
    [self.imageView setImage:[PLVLWUtils imageForWatchResource:@"plvlw_menu_section_play"]];
    self.imageView.highlightedImage = [PLVLWUtils imageForWatchResource:@"plvlw_menu_section_playing"];
    self.selectedBackgroundView = [[UIView alloc] initWithFrame:self.frame];
    self.selectedBackgroundView.backgroundColor = self.backgroundColor;
}


@end
