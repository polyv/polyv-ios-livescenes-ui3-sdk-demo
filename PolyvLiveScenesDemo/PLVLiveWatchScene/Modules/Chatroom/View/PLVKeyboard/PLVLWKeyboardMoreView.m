//
//  PLVLWKeyboardMoreView.m
//  PolyvLiveScenesDemo
//
//  Created by polyv on 2024/12/19.
//  Copyright © 2024 PLV. All rights reserved.
//

#import "PLVLWKeyboardMoreView.h"

#import "PLVLWUtils.h"
#import "PLVActionSheet.h"
#import "PLVMultiLanguageManager.h"
#import <SDWebImage/UIButton+WebCache.h>
#import <PLVFoundationSDK/PLVFoundationSDK.h>

static NSString *kMoreViewCellIdentifier = @"kMoreViewCellIdentifier";
static NSInteger kItemCountPerSection = 1;

static CGFloat kCellButtonWidth = 52.0;
static CGFloat kCellButtonHeight = 74.0;
static CGFloat kCellImageLabelMargin = 8.0;

typedef NS_ENUM(NSInteger, PLVLWKeyboardMoreButtonType) {
    PLVLWKeyboardMoreButtonTypeUnknow = -1,
    PLVLWKeyboardMoreButtonTypeOnlyTeacher = 0,
    PLVLWKeyboardMoreButtonTypeOpenAlbum,
    PLVLWKeyboardMoreButtonTypeOpenCamera,
    PLVLWKeyboardMoreButtonTypeOpenBulletin,
    PLVLWKeyboardMoreButtonTypeSwitchRewardDisplay,
    PLVLWKeyboardMoreButtonTypeSwitchLanguage,
    PLVLWKeyboardMoreButtonTypePipSet
};

@interface PLVLWMoreCollectionViewCell : UICollectionViewCell

@property (nonatomic, strong) UIButton *moreBtn;

@property (nonatomic, assign) PLVLWKeyboardMoreButtonType type;

@end

@implementation PLVLWMoreCollectionViewCell

#pragma mark - Life Cycle

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.moreBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        self.moreBtn.frame = CGRectMake(0.0, 0.0, kCellButtonWidth, kCellButtonHeight);
        self.moreBtn.titleLabel.font = [UIFont systemFontOfSize:12.0];
        [self.moreBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
        self.moreBtn.imageView.contentMode = UIViewContentModeScaleAspectFit;;
        self.moreBtn.contentHorizontalAlignment = UIControlContentHorizontalAlignmentCenter;

        [self.contentView addSubview:self.moreBtn];
    }
    return self;
}

#pragma mark - Public Method

- (void)setType:(PLVLWKeyboardMoreButtonType)type {
    _type = type;
    switch (type) {
        case PLVLWKeyboardMoreButtonTypeOnlyTeacher:
            [self.moreBtn setImage:[PLVLWUtils imageForWatchResource:@"plvlw_keyboard_onlyteacher"] forState:UIControlStateNormal];
            [self.moreBtn setImage:[PLVLWUtils imageForWatchResource:@"plvlw_keyboard_seeall"] forState:UIControlStateSelected];
            [self.moreBtn setTitle:PLVLocalizedString(@"只看主持") forState:UIControlStateNormal];
            [self.moreBtn setTitle:PLVLocalizedString(@"查看全部") forState:UIControlStateSelected];
            break;
        case PLVLWKeyboardMoreButtonTypeOpenAlbum:
            [self.moreBtn setImage:[PLVLWUtils imageForWatchResource:@"plvlw_keyboard_album"] forState:UIControlStateNormal];
            [self.moreBtn setImage:[PLVLWUtils imageForWatchResource:@"plvlw_keyboard_album"] forState:UIControlStateSelected];
            [self.moreBtn setTitle:PLVLocalizedString(@"发送图片") forState:UIControlStateNormal];
            [self.moreBtn setTitle:PLVLocalizedString(@"发送图片") forState:UIControlStateSelected];
            break;
        case PLVLWKeyboardMoreButtonTypeOpenCamera:
            [self.moreBtn setImage:[PLVLWUtils imageForWatchResource:@"plvlw_keyboard_camera"] forState:UIControlStateNormal];
            [self.moreBtn setImage:[PLVLWUtils imageForWatchResource:@"plvlw_keyboard_camera"] forState:UIControlStateSelected];
            [self.moreBtn setTitle:PLVLocalizedString(@"拍照") forState:UIControlStateNormal];
            [self.moreBtn setTitle:PLVLocalizedString(@"拍照") forState:UIControlStateSelected];
            break;
        case PLVLWKeyboardMoreButtonTypeOpenBulletin:
            [self.moreBtn setImage:[PLVLWUtils imageForWatchResource:@"plvlw_keyboard_notice"] forState:UIControlStateNormal];
            [self.moreBtn setImage:[PLVLWUtils imageForWatchResource:@"plvlw_keyboard_notice"] forState:UIControlStateSelected];
            [self.moreBtn setTitle:PLVLocalizedString(@"公告") forState:UIControlStateNormal];
            [self.moreBtn setTitle:PLVLocalizedString(@"公告") forState:UIControlStateSelected];
            break;
        case PLVLWKeyboardMoreButtonTypeSwitchRewardDisplay:
            [self.moreBtn setImage:[PLVLWUtils imageForWatchResource:@"plvlw_keyboard_hide_reward_display"] forState:UIControlStateNormal];
            [self.moreBtn setImage:[PLVLWUtils imageForWatchResource:@"plvlw_keyboard_show_reward_display"] forState:UIControlStateSelected];
            [self.moreBtn setTitle:PLVLocalizedString(@"屏蔽特效") forState:UIControlStateNormal];
            [self.moreBtn setTitle:PLVLocalizedString(@"展示特效") forState:UIControlStateSelected];
            break;
        case PLVLWKeyboardMoreButtonTypeSwitchLanguage:
            [self.moreBtn setImage:[PLVLWUtils imageForWatchResource:@"plvlw_keyboard_languageswitch_btn"] forState:UIControlStateNormal];
            [self.moreBtn setImage:[PLVLWUtils imageForWatchResource:@"plvlw_keyboard_languageswitch_btn"] forState:UIControlStateSelected];
            [self.moreBtn setTitle:PLVLocalizedString(@"PLVLiveLanguageSwitchTitle") forState:UIControlStateNormal];
            [self.moreBtn setTitle:PLVLocalizedString(@"PLVLiveLanguageSwitchTitle") forState:UIControlStateSelected];
            break;
        case PLVLWKeyboardMoreButtonTypePipSet:
            [self.moreBtn setImage:[PLVLWUtils imageForWatchResource:@"plvlw_keyboard_btn_pipset"] forState:UIControlStateNormal];
            [self.moreBtn setImage:[PLVLWUtils imageForWatchResource:@"plvlw_keyboard_btn_pipset"] forState:UIControlStateSelected];
            [self.moreBtn setTitle:PLVLocalizedString(@"播放设置") forState:UIControlStateNormal];
            [self.moreBtn setTitle:PLVLocalizedString(@"播放设置") forState:UIControlStateSelected];
            break;
        default:
            break;
    }

    if (type == PLVLWKeyboardMoreButtonTypeUnknow) {
        CGFloat imageWidth = 48;
        [self.moreBtn setTitleEdgeInsets:UIEdgeInsetsMake(0, - imageWidth, - imageWidth- kCellImageLabelMargin / 2.0f, 0)];
        [self.moreBtn setImageEdgeInsets:UIEdgeInsetsMake(3.5, (kCellButtonWidth - imageWidth)/2, self.moreBtn.titleLabel.intrinsicContentSize.height + kCellImageLabelMargin, (kCellButtonWidth - imageWidth)/2)];
    } else {
        [self.moreBtn setTitleEdgeInsets:UIEdgeInsetsMake(0, - self.moreBtn.imageView.frame.size.width - 12, - self.moreBtn.imageView.frame.size.height - kCellImageLabelMargin / 2.0f, - 12)];
        [self.moreBtn setImageEdgeInsets:UIEdgeInsetsMake(- self.moreBtn.titleLabel.intrinsicContentSize.height - kCellImageLabelMargin / 2.0f, 0, 0, - self.moreBtn.titleLabel.intrinsicContentSize.width)];
    }
}

@end

@interface PLVLWKeyboardMoreView () <UICollectionViewDataSource>

@property (nonatomic, strong) UICollectionView *collectionView;
@property (nonatomic, strong) UICollectionViewFlowLayout *flowLayout;
@property (nonatomic, strong) NSArray *dynamicDataArray;
@property (nonatomic, assign) BOOL closeRoom;
@property (nonatomic, assign) BOOL focusMode;
@property (nonatomic, assign) BOOL disableInteraction;

@end

@implementation PLVLWKeyboardMoreView

#pragma mark - Life Cycle

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        _sendImageEnable = YES;
        _hideRewardDisplaySwitch = YES;
        _onlyTeacherEnable = YES;
        _enablePipSet = YES;

        self.backgroundColor = [UIColor colorWithRed:0x2b/255.0 green:0x2c/255.0 blue:0x35/255.0 alpha:1.0];

        self.flowLayout = [[UICollectionViewFlowLayout alloc] init];
        self.flowLayout.scrollDirection = UICollectionViewScrollDirectionVertical;
        self.flowLayout.itemSize = CGSizeMake(kCellButtonWidth, kCellButtonHeight);

        CGFloat screenWidth  = MIN([UIScreen mainScreen].bounds.size.width, [UIScreen mainScreen].bounds.size.height);
        float distanceWidth = screenWidth - kCellButtonWidth * 4;
        float spacing = distanceWidth / 5;
        self.flowLayout.minimumInteritemSpacing = spacing;
        float padding = distanceWidth - spacing * 4;
        self.flowLayout.sectionInset = UIEdgeInsetsMake(15.9, padding, 15.9, padding);

        CGRect rect = CGRectMake(0, 0, screenWidth, 24 + kCellButtonHeight + 24);
        self.collectionView = [[UICollectionView alloc] initWithFrame:rect collectionViewLayout:self.flowLayout];
        self.collectionView.backgroundColor = [UIColor clearColor];
        [self.collectionView registerClass:[PLVLWMoreCollectionViewCell class] forCellWithReuseIdentifier:kMoreViewCellIdentifier];
        self.collectionView.dataSource = self;
        self.collectionView.showsHorizontalScrollIndicator = NO;
        self.collectionView.showsVerticalScrollIndicator = NO;
        [self addSubview:self.collectionView];
    }
    return self;
}

- (void)layoutSubviews {
    [super layoutSubviews];
    CGRect rect = CGRectMake(0, 0, self.frame.size.width, 24 + kCellButtonHeight + 24);
    self.collectionView.frame = rect;
}

#pragma mark - [ Public Method ]

- (void)updateChatButtonDataArray:(NSArray *)dataArray {
    NSMutableArray *showDataArray = [NSMutableArray array];
    for (NSInteger index = 0; index < dataArray.count; index++) {
        NSDictionary *dict = dataArray[index];
        if ([PLVFdUtil checkDictionaryUseable:dict]) {
            BOOL isShow = PLV_SafeBoolForDictKey(dict, @"isShow");
            if (isShow) {
                [showDataArray addObject:dict];
            }
        }
    }

    _dynamicDataArray = showDataArray;
    [self.collectionView reloadData];
}

- (void)changeCloseRoomStatus:(BOOL)closeRoom {
    self.closeRoom = closeRoom;
    [self.collectionView reloadData];
}

- (void)changeFocusModeStatus:(BOOL)focusMode {
    self.focusMode = focusMode;
    if (self.delegate && [self.delegate respondsToSelector:@selector(keyboardMoreView_onlyTeacher:on:)]) {
        [self.delegate keyboardMoreView_onlyTeacher:self on:focusMode];
    }
    [self changeCloseRoomStatus:focusMode];
}

- (void)disableRoomInteraction:(BOOL)disable {
    self.disableInteraction = disable;
    [self.collectionView reloadData];
}

#pragma mark - Getterr & Setter

- (void)setSendImageEnable:(BOOL)sendImageEnable {
    if (_sendImageEnable == sendImageEnable) {
        return;
    }
    _sendImageEnable = sendImageEnable;
    [self.collectionView reloadData];
}

- (void)setHiddenBulletin:(BOOL)hiddenBulletin {
    if (_hiddenBulletin == hiddenBulletin) {
        return;
    }
    _hiddenBulletin = hiddenBulletin;
    [self.collectionView reloadData];
}

- (void)setOnlyTeacherEnable:(BOOL)onlyTeacherEnable {
    if (_onlyTeacherEnable == onlyTeacherEnable) {
        return;
    }
    _onlyTeacherEnable = onlyTeacherEnable;
    [self.collectionView reloadData];
}

- (NSInteger)getNativeAddButtonCount {
    if (self.disableInteraction) {
        if (self.enablePipSet){
            return 2; // language + pipset
        }
        return 1; // language
    }

    NSInteger buttonCount = 0;
    buttonCount += (self.onlyTeacherEnable ? 1 : 0);
    buttonCount += (self.sendImageEnable ? 2 : 0);
    buttonCount += (!self.hiddenBulletin ? 1 : 0);
    buttonCount += (!self.hideRewardDisplaySwitch ? 1 : 0);
    buttonCount += 1;
    if (self.enablePipSet){
        buttonCount += 1; // for pip set
    }

    return buttonCount;
}

- (void)setHideRewardDisplaySwitch:(BOOL)hideRewardDisplaySwitch {
    if (_hideRewardDisplaySwitch == hideRewardDisplaySwitch) {
        return;
    }
    // 暂时隐藏屏蔽特效按钮
    _hideRewardDisplaySwitch = YES;
//    _hideRewardDisplaySwitch = hideRewardDisplaySwitch;
}

#pragma mark - UICollectionView DataSource

- (NSInteger)numberOfSectionsInCollectionView:(UICollectionView*)collectionView {
    return kItemCountPerSection;
}

- (NSInteger)collectionView:(UICollectionView*)collectionView numberOfItemsInSection:(NSInteger)section {
    NSUInteger count = [self getNativeAddButtonCount];
    count += self.dynamicDataArray.count;
    return count;
}

- (UICollectionViewCell *)collectionView:(UICollectionView*)collectionView cellForItemAtIndexPath:(NSIndexPath*)indexPath {
    PLVLWMoreCollectionViewCell *cell = [self.collectionView dequeueReusableCellWithReuseIdentifier:kMoreViewCellIdentifier
                                                                                     forIndexPath:indexPath];

    PLVLWKeyboardMoreButtonType type = [self typeOfIndex:indexPath.item];
    cell.moreBtn.tag = indexPath.item;
    cell.type = type;
    if (type == PLVLWKeyboardMoreButtonTypeUnknow) {
        [self updateMoreButton:cell.moreBtn];
    } else if (type == PLVLWKeyboardMoreButtonTypeOpenCamera || type == PLVLWKeyboardMoreButtonTypeOpenAlbum) {
        cell.moreBtn.enabled = !self.closeRoom;
    } else if (type == PLVLWKeyboardMoreButtonTypeOnlyTeacher) {
        cell.moreBtn.enabled = !self.focusMode;
    }
    [cell.moreBtn addTarget:self action:@selector(moreBtnAction:) forControlEvents:UIControlEventTouchUpInside];

    return cell;
}

#pragma mark - Action
- (void)moreBtnAction:(UIButton *)button {
    PLVLWKeyboardMoreButtonType type = [self typeOfIndex:button.tag];
    if (type == PLVLWKeyboardMoreButtonTypeOnlyTeacher) {
        button.selected = !button.selected;
        if (self.delegate && [self.delegate respondsToSelector:@selector(keyboardMoreView_onlyTeacher:on:)]) {
            [self.delegate keyboardMoreView_onlyTeacher:self on:button.selected];
        }
    } else if (type == PLVLWKeyboardMoreButtonTypeOpenCamera) {
        if (self.delegate && [self.delegate respondsToSelector:@selector(keyboardMoreView_openCamera:)]) {
            [self.delegate keyboardMoreView_openCamera:self];
        }
    } else if (type == PLVLWKeyboardMoreButtonTypeOpenAlbum) {
        if (self.delegate && [self.delegate respondsToSelector:@selector(keyboardMoreView_openAlbum:)]) {
            [self.delegate keyboardMoreView_openAlbum:self];
        }
    } else if (type == PLVLWKeyboardMoreButtonTypeOpenBulletin) {
        if (self.delegate && [self.delegate respondsToSelector:@selector(keyboardMoreView_openBulletin:)]) {
            [self.delegate keyboardMoreView_openBulletin:self];
        }
    } else if (type == PLVLWKeyboardMoreButtonTypeSwitchRewardDisplay) {
        if (self.delegate && [self.delegate respondsToSelector:@selector(keyboardMoreView_switchRewardDisplay:on:)]) {
            [self.delegate keyboardMoreView_switchRewardDisplay:self on:button.selected];
            button.selected = !button.selected;
        }
    } else if (type == PLVLWKeyboardMoreButtonTypeSwitchLanguage) {
        __weak typeof(self) weakSelf = self;
        [PLVActionSheet showActionSheetWithTitle:nil cancelBtnTitle:PLVLocalizedString(@"取消") destructiveBtnTitle:nil otherBtnTitles:@[@"简体中文-ZH", @"English-EN"] handler:^(PLVActionSheet * _Nonnull actionSheet, NSInteger index) {
            if (index > 0) {
                PLVMultiLanguageMode selectedLanguage = (index == 1 ?PLVMultiLanguageModeZH : PLVMultiLanguageModeEN);
                if (selectedLanguage != [PLVMultiLanguageManager sharedManager].currentLanguage) {
                    if (weakSelf.delegate && [weakSelf.delegate respondsToSelector:@selector(keyboardMoreView:switchLanguageMode:)]) {
                        [weakSelf.delegate keyboardMoreView:weakSelf switchLanguageMode:selectedLanguage];
                    }
                }
            }
        }];
    } else if (type == PLVLWKeyboardMoreButtonTypePipSet) {
        if (self.delegate && [self.delegate respondsToSelector:@selector(keyboardMoreView_PipSet:)]) {
            [self.delegate keyboardMoreView_PipSet:self];
        }
    } else if (type == PLVLWKeyboardMoreButtonTypeUnknow) {
        NSInteger defaultCount = [self getNativeAddButtonCount];
        if (button.tag < defaultCount + self.dynamicDataArray.count) {
            NSInteger index = button.tag - defaultCount;
            NSDictionary *dict = self.dynamicDataArray[index];
            NSString *eventName = PLV_SafeStringForDictKey(dict, @"event");
            if (self.delegate && [self.delegate respondsToSelector:@selector(keyboardMoreView_openInteractApp:eventName:)]) {
                [self.delegate keyboardMoreView_openInteractApp:self eventName:eventName];
            }
        }
    }
}

#pragma mark - Private Method

- (PLVLWKeyboardMoreButtonType)typeOfIndex:(NSInteger)index {
    if (self.disableInteraction) {
        if (index == 0) {
            return PLVLWKeyboardMoreButtonTypeSwitchLanguage;
        } else if (index == 1){
            if (self.enablePipSet){
                return PLVLWKeyboardMoreButtonTypePipSet;
            } else{
                return PLVLWKeyboardMoreButtonTypeUnknow;
            }
        }
        else{
            return PLVLWKeyboardMoreButtonTypeUnknow;
        }
    }

    NSInteger overlayIndex = (!self.hiddenBulletin ? 1 : 0) + (!self.hideRewardDisplaySwitch ? 1 : 0);
    if (self.onlyTeacherEnable) {
        if (index == 0) {
            return PLVLWKeyboardMoreButtonTypeOnlyTeacher;
        }
        if (self.sendImageEnable) {
            if (index == 1) {
                return PLVLWKeyboardMoreButtonTypeOpenAlbum;
            } else if (index == 2) {
                return PLVLWKeyboardMoreButtonTypeOpenCamera;
            } else if (index == 3 && !self.hiddenBulletin) {
                return PLVLWKeyboardMoreButtonTypeOpenBulletin;
            } else if (index == 4 && !self.hideRewardDisplaySwitch) {
                return PLVLWKeyboardMoreButtonTypeSwitchRewardDisplay;
            } else if (index == (3 + overlayIndex)) {
                return PLVLWKeyboardMoreButtonTypeSwitchLanguage;
            }
            else if (index == (4 + overlayIndex)) {
                return PLVLWKeyboardMoreButtonTypePipSet;
            }
        } else {
            if (index == 1 && !self.hiddenBulletin) {
                return PLVLWKeyboardMoreButtonTypeOpenBulletin;
            } else if (index == 2 && !self.hideRewardDisplaySwitch) {
                return PLVLWKeyboardMoreButtonTypeSwitchRewardDisplay;
            } else if (index == (1 + overlayIndex)) {
                return PLVLWKeyboardMoreButtonTypeSwitchLanguage;
            }
            else if (index == (2 + overlayIndex)) {
                return PLVLWKeyboardMoreButtonTypePipSet;
            }
        }
    } else {
        if (self.sendImageEnable) {
            if (index == 0) {
                return PLVLWKeyboardMoreButtonTypeOpenAlbum;
            } else if (index == 1) {
                return PLVLWKeyboardMoreButtonTypeOpenCamera;
            } else if (index == 2 && !self.hiddenBulletin) {
                return PLVLWKeyboardMoreButtonTypeOpenBulletin;
            } else if (index == 3 && !self.hideRewardDisplaySwitch) {
                return PLVLWKeyboardMoreButtonTypeSwitchRewardDisplay;
            } else if (index == (2 + overlayIndex)) {
                return PLVLWKeyboardMoreButtonTypeSwitchLanguage;
            }
            else if (index == (3 + overlayIndex)) {
                return PLVLWKeyboardMoreButtonTypePipSet;
            }
        } else {
            if (index == 0 && !self.hiddenBulletin) {
                return PLVLWKeyboardMoreButtonTypeOpenBulletin;
            } else if (index == 1 && !self.hideRewardDisplaySwitch) {
                return PLVLWKeyboardMoreButtonTypeSwitchRewardDisplay;
            } else if (index == (0 + overlayIndex)) {
                return PLVLWKeyboardMoreButtonTypeSwitchLanguage;
            }
            else if (index == (1 + overlayIndex)) {
                return PLVLWKeyboardMoreButtonTypePipSet;
            }
        }
    }
    return PLVLWKeyboardMoreButtonTypeUnknow;
}

- (void)updateMoreButton:(UIButton *)button {
    NSInteger defaultCount = [self getNativeAddButtonCount];
    if (button.tag < defaultCount + self.dynamicDataArray.count) {
        NSInteger index = button.tag - defaultCount;
        NSDictionary *dict = self.dynamicDataArray[index];
        NSString *imageURLString = PLV_SafeStringForDictKey(dict, @"icon");
        NSString *buttonTitle = PLV_SafeStringForDictKey(dict, @"title");
        [button setTitle:buttonTitle forState:UIControlStateNormal];
        [button setTitle:buttonTitle forState:UIControlStateSelected];
        if ([PLVFdUtil checkStringUseable:imageURLString]) {
            NSURL *imageURL = [NSURL URLWithString:imageURLString];
            [button sd_setImageWithURL:imageURL forState:UIControlStateSelected];
            [button sd_setImageWithURL:imageURL forState:UIControlStateNormal completed:^(UIImage * _Nullable image, NSError * _Nullable error, SDImageCacheType cacheType, NSURL * _Nullable imageURL) {
                if (button.imageView.frame.size.width > 0 && button.titleLabel.frame.size.height == 0) {
                    CGFloat imageWidth = button.imageView.frame.size.width;
                    [button setTitleEdgeInsets:UIEdgeInsetsMake(0, - imageWidth * 3, - imageWidth - kCellImageLabelMargin / 2.0f, 0)];
                }
            }];
        }
    }
}

@end
