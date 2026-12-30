//
//  PLVLWChatroomAQMessageView.h
//  PolyvLiveScenesDemo
//
//  Created by Dhan on 2024/12/25.
//  Copyright © 2024 PLV. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@class PLVLWChatroomViewModel;
@class PLVRoomData;

@interface PLVLWChatroomAQMessageView : UIView

- (instancetype)initWithChatRoomViewModel:(PLVLWChatroomViewModel *)viewModel roomData:(PLVRoomData *)roomData;

- (void)scrollsToBottom;

@end

NS_ASSUME_NONNULL_END
