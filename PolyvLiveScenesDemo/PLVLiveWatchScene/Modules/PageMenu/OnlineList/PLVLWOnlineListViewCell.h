//
//  PLVLWOnlineListViewCell.h
//  PolyvLiveScenesDemo
//
//  Created by polyv on 2024/12/19.
//  Copyright © 2024 PLV. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "PLVChatUser.h"

NS_ASSUME_NONNULL_BEGIN

@interface PLVLWOnlineListViewCell : UITableViewCell

- (void)updateUser:(PLVChatUser *)user viewerId:(NSString *)viewerId;

- (void)updateUser:(PLVChatUser *)user isLandscape:(BOOL)isLandscape viewerId:(NSString *)viewerId;

@end

NS_ASSUME_NONNULL_END
