//
//  PLVLWLinkMicPreviewView.m
//  PolyvLiveScenesDemo
//
//

#import "PLVLWLinkMicPreviewView.h"
#import "PLVLWUtils.h"
#import "PLVCaptureDeviceManager.h"
#import "PLVCLinkMicUtils.h"
#import "PLVMultiLanguageManager.h"
#import <PLVLiveScenesSDK/PLVLiveScenesSDK.h>
#import <AudioToolbox/AudioToolbox.h>

static NSString *kPLVLWUserLinkMicPreConfig = @"kPLVLWUserLinkMicPreConfig";
static NSInteger kPLVLWLinkMicInvitationAnswerTTL = 30; // 连麦邀请等待时间(秒)
static BOOL kPLVLWUserLinkMicPreCameraEnable = NO;      // 默认预览摄像头开关
static BOOL kPLVLWUserLinkMicPreMicEnable = YES;        // 默认预览麦克风开关

@interface PLVLWLinkMicPreMediaSwitchView : UIView

@property (nonatomic, strong) UIImageView *imageView;
@property (nonatomic, strong) UILabel *titleLabel;
@property (nonatomic, strong) UISwitch *mediaSwitch;

@end

@interface PLVLWLinkMicPreviewView ()

#pragma mark 数据
@property (nonatomic, strong) NSTimer *inviteLinkMicTimer;            // 邀请连麦计时器
@property (nonatomic, assign) NSTimeInterval acceptInviteLinkMicLimitTs; // 接受邀请连麦的限制时间
@property (nonatomic, assign) SystemSoundID soundID;                  // 音效 id
@property (nonatomic, assign) BOOL isPlaying;                         // 是否正在播放背景音乐
@property (nonatomic, assign, readonly) NSTimeInterval currentTimestamp; // 当前时间戳 (ms)

#pragma mark UI
@property (nonatomic, strong) UIView *contentView;
@property (nonatomic, strong) UILabel *titleLabel;
@property (nonatomic, strong) UIView *cameraPreView;
@property (nonatomic, strong) UIImageView *cameraDisableImageView;
@property (nonatomic, strong) UILabel *cameraDisableLabel;
@property (nonatomic, strong) PLVLWLinkMicPreMediaSwitchView *cameraSwitchView;
@property (nonatomic, strong) PLVLWLinkMicPreMediaSwitchView *micSwitchView;
@property (nonatomic, strong) UIImageView *tipsImageView;
@property (nonatomic, strong) UILabel *tipsLabel;
@property (nonatomic, strong) UIButton *rejectButton;
@property (nonatomic, strong) UIButton *linkMicButton;
@property (nonatomic, weak) AVCaptureVideoPreviewLayer *avPreLayer;
@property (nonatomic, strong, readonly) UISwitch *cameraSwitch;
@property (nonatomic, strong, readonly) UISwitch *micSwitch;

@end

@implementation PLVLWLinkMicPreviewView

#pragma mark - Life Cycle

- (void)dealloc {
    PLV_LOG_INFO(PLVConsoleLogModuleTypeLinkMic, @"%s", __FUNCTION__);
}

- (instancetype)initWithFrame:(CGRect)frame {
    if (self = [super initWithFrame:frame]) {
        [self setupUI];

        self.cameraSwitch.on = kPLVLWUserLinkMicPreCameraEnable;
        self.micSwitch.on = kPLVLWUserLinkMicPreMicEnable;
        [self saveUserLinkMicPreConfig];
    }
    return self;
}

- (void)layoutSubviews {
    [super layoutSubviews];

    self.frame = self.superview.bounds;
    BOOL currentLandscape = [UIScreen mainScreen].bounds.size.width > [UIScreen mainScreen].bounds.size.height;
    BOOL isPad = [[UIDevice currentDevice] userInterfaceIdiom] == UIUserInterfaceIdiomPad;
    CGFloat viewWidth = CGRectGetWidth(self.bounds);
    CGFloat viewHeight = CGRectGetHeight(self.bounds);
    CGFloat verticalControlMargin = 8.0;
    CGFloat contentViewHeight = (self.isOnlyAudio ? 0.0 : (32.0 + verticalControlMargin * 2.0));
    CGFloat contentViewWidth = 0.0;
    CGFloat contentViewOriginX = 0.0;
    CGFloat contentViewOriginY = 0.0;
    CGFloat preViewHeight = 0.0;
    CGFloat leftMargin = 22.0;

    if (currentLandscape) {
        if (isPad) {
            contentViewHeight += 434.0;
            contentViewWidth = 440.0;
            verticalControlMargin = 10.0;
            preViewHeight = 200.0;
            contentViewOriginX = (viewWidth - contentViewWidth) / 2.0;
            contentViewOriginY = (viewHeight - contentViewHeight) / 2.0;
        } else {
            contentViewHeight = CGRectGetHeight(self.frame);
            contentViewWidth = 375.0;
            CGFloat scalingRatio = contentViewHeight / 375.0;
            preViewHeight = ceilf(scalingRatio * 160.0);
            verticalControlMargin = scalingRatio * 6.0;
            contentViewOriginX = viewWidth - contentViewWidth;
            contentViewOriginY = 0.0;
        }
    } else {
        if (isPad) {
            contentViewHeight += 510.0;
            contentViewWidth = 525.0;
            verticalControlMargin = 12.0;
            preViewHeight = 255.0;
            contentViewOriginX = (viewWidth - contentViewWidth) / 2.0;
            contentViewOriginY = (viewHeight - contentViewHeight) / 2.0;
        } else {
            contentViewHeight += 404.0;
            contentViewWidth = CGRectGetWidth(self.frame);
            preViewHeight = 184.0;
            contentViewOriginX = 0.0;
            contentViewOriginY = viewHeight - contentViewHeight;
        }
    }

    self.contentView.frame = CGRectMake(contentViewOriginX, contentViewOriginY, contentViewWidth, contentViewHeight);
    self.titleLabel.frame = CGRectMake(leftMargin, verticalControlMargin, contentViewWidth - leftMargin * 2.0, 32.0);
    self.cameraPreView.frame = CGRectMake(leftMargin,
                                          CGRectGetMaxY(self.titleLabel.frame) + verticalControlMargin,
                                          contentViewWidth - leftMargin * 2.0,
                                          preViewHeight);
    CGFloat cameraImageViewWidth = CGRectGetWidth(self.cameraDisableImageView.bounds);
    CGFloat cameraImageViewHeight = CGRectGetHeight(self.cameraDisableImageView.bounds);
    self.cameraDisableImageView.frame = CGRectMake((CGRectGetWidth(self.cameraPreView.bounds) - cameraImageViewWidth) / 2.0,
                                                   (CGRectGetHeight(self.cameraPreView.bounds) - cameraImageViewHeight) / 2.0,
                                                   cameraImageViewWidth,
                                                   cameraImageViewHeight);
    self.cameraDisableLabel.frame = CGRectMake(CGRectGetMidX(self.cameraDisableImageView.frame) - 90.0,
                                               CGRectGetMaxY(self.cameraDisableImageView.frame),
                                               180.0,
                                               16.0);
    self.avPreLayer.frame = self.cameraPreView.bounds;
    self.cameraSwitchView.frame = CGRectMake(leftMargin,
                                             CGRectGetMaxY(self.cameraPreView.frame) + verticalControlMargin,
                                             contentViewWidth - leftMargin * 2.0,
                                             32.0);
    CGFloat controlOriginY = self.isOnlyAudio ? CGRectGetMaxY(self.cameraPreView.frame) : CGRectGetMaxY(self.cameraSwitchView.frame);
    self.micSwitchView.frame = CGRectMake(leftMargin,
                                          controlOriginY + verticalControlMargin * 2.0,
                                          contentViewWidth - leftMargin * 2.0,
                                          32.0);
    controlOriginY = CGRectGetMaxY(self.micSwitchView.frame) + verticalControlMargin * 2.0;
    if (!isPad && currentLandscape && self.isOnlyAudio) {
        controlOriginY = contentViewHeight - 40.0 - verticalControlMargin * 6.0 - 18.0;
    }
    self.tipsImageView.frame = CGRectMake(leftMargin, controlOriginY, 12.0, 12.0);
    CGFloat tipsLabelWidth = contentViewWidth - (CGRectGetMaxX(self.tipsImageView.frame) + verticalControlMargin + leftMargin);
    CGSize tipsLabelSize = [self.tipsLabel sizeThatFits:CGSizeMake(tipsLabelWidth, CGFLOAT_MAX)];
    self.tipsLabel.frame = CGRectMake(CGRectGetMaxX(self.tipsImageView.frame) + verticalControlMargin,
                                      CGRectGetMidY(self.tipsImageView.frame) - 8.0,
                                      tipsLabelWidth,
                                      tipsLabelSize.height);
    CGFloat buttonWidth = (contentViewWidth - leftMargin * 3.0) / 2.0;
    CGFloat buttonOriginY = CGRectGetMinY(self.tipsLabel.frame) + verticalControlMargin * 3.0 + self.tipsLabel.font.lineHeight;
    self.rejectButton.frame = CGRectMake(leftMargin, buttonOriginY, buttonWidth, 40.0);
    self.linkMicButton.frame = CGRectMake(CGRectGetMaxX(self.rejectButton.frame) + leftMargin,
                                          buttonOriginY,
                                          buttonWidth,
                                          40.0);
}

#pragma mark - Public

- (void)showLinkMicPreviewView:(BOOL)show {
    if (self.hidden == !show) {
        return;
    }

    self.hidden = !show;
    if (show) {
        if (!self.isOnlyAudio) {
            [[PLVCaptureDeviceManager sharedManager] startVideoCapture];
            self.avPreLayer = [PLVCaptureDeviceManager sharedManager].avPreLayer;
            self.avPreLayer.frame = self.cameraPreView.bounds;
            [self.cameraPreView.layer addSublayer:self.avPreLayer];
        }
        [self synchLocalLinkMicPreConfig];
        [self createInviteLinkMicTimer];
        [self startPlayBgm];
    } else {
        if (!self.isOnlyAudio) {
            self.avPreLayer = nil;
            [[PLVCaptureDeviceManager sharedManager] releaseVideoResource];
        }
        [self stopPlayBgm];
        [self destroyInviteLinkMicTimer];
    }
}

#pragma mark - Private

- (void)setupUI {
    self.hidden = YES;
    [self addSubview:self.contentView];
    [self.contentView addSubview:self.titleLabel];
    [self.contentView addSubview:self.cameraPreView];
    [self.cameraPreView addSubview:self.cameraDisableImageView];
    [self.cameraPreView addSubview:self.cameraDisableLabel];
    [self.contentView addSubview:self.cameraSwitchView];
    [self.contentView addSubview:self.micSwitchView];
    [self.contentView addSubview:self.tipsImageView];
    [self.contentView addSubview:self.tipsLabel];
    [self.contentView addSubview:self.rejectButton];
    [self.contentView addSubview:self.linkMicButton];
}

- (void)saveUserLinkMicPreConfig {
    NSDictionary *dict = @{
        @"cameraEnable" : @(self.cameraSwitch.on),
        @"micEnable" : @(self.micSwitch.on)
    };
    [[NSUserDefaults standardUserDefaults] setObject:dict forKey:kPLVLWUserLinkMicPreConfig];
    [[NSUserDefaults standardUserDefaults] synchronize];
}

- (void)synchLocalLinkMicPreConfig {
    NSDictionary *dict = [[NSUserDefaults standardUserDefaults] objectForKey:kPLVLWUserLinkMicPreConfig];
    self.micSwitch.on = PLV_SafeBoolForDictKey(dict, @"micEnable");
    [self micSwitchAction:self.micSwitch];
    self.cameraSwitch.on = self.isOnlyAudio ? NO : PLV_SafeBoolForDictKey(dict, @"cameraEnable");
    [self cameraSwitchAction:self.cameraSwitch];
}

- (void)createInviteLinkMicTimer {
    if (_inviteLinkMicTimer) {
        [self destroyInviteLinkMicTimer];
    }
    self.acceptInviteLinkMicLimitTs = self.currentTimestamp + kPLVLWLinkMicInvitationAnswerTTL * 1000;
    _inviteLinkMicTimer = [NSTimer scheduledTimerWithTimeInterval:1.0
                                                           target:[PLVFWeakProxy proxyWithTarget:self]
                                                         selector:@selector(inviteLinkMicTimerAction)
                                                         userInfo:nil
                                                          repeats:YES];
}

- (void)startPlayBgm {
    if (self.isPlaying) {
        [self stopPlayBgm];
    }
    if (self.soundID) {
        if (@available(iOS 9.0, *)) {
            self.isPlaying = YES;
            __weak typeof(self) weakSelf = self;
            [[AVAudioSession sharedInstance] setCategory:AVAudioSessionCategoryPlayback error:nil];
            [[AVAudioSession sharedInstance] setActive:YES error:nil];
            AudioServicesPlaySystemSoundWithCompletion(self.soundID, ^{
                [weakSelf stopPlayBgm];
            });
        }
    }
}

- (void)stopPlayBgm {
    if (self.isPlaying) {
        AudioServicesDisposeSystemSoundID(self.soundID);
        self.soundID = 0;
        self.isPlaying = NO;
    }
}

- (void)destroyInviteLinkMicTimer {
    [_inviteLinkMicTimer invalidate];
    _inviteLinkMicTimer = nil;
}

#pragma mark - Callback bridge

- (void)callbackForAcceptLinkMicInvitation {
    if (self.delegate &&
        [self.delegate respondsToSelector:@selector(plvLWLinkMicPreviewViewAcceptLinkMicInvitation:)]) {
        [self.delegate plvLWLinkMicPreviewViewAcceptLinkMicInvitation:self];
    }
}

- (void)callbackForCancelLinkMicInvitationReason:(PLVLWCancelLinkMicInvitationReason)reason {
    if (self.delegate &&
        [self.delegate respondsToSelector:@selector(plvLWLinkMicPreviewView:cancelLinkMicInvitationReason:)]) {
        [self.delegate plvLWLinkMicPreviewView:self cancelLinkMicInvitationReason:reason];
    }
}

- (void)callbackForInviteLinkMicTTLCallback:(void (^)(NSInteger ttl))callback {
    if (self.delegate &&
        [self.delegate respondsToSelector:@selector(plvLWLinkMicPreviewView:inviteLinkMicTTL:)]) {
        [self.delegate plvLWLinkMicPreviewView:self inviteLinkMicTTL:callback];
    }
}

#pragma mark - Getter

- (UIView *)contentView {
    if (!_contentView) {
        _contentView = [[UIView alloc] init];
        _contentView.backgroundColor = [UIColor whiteColor];
        if ([[UIDevice currentDevice] userInterfaceIdiom] == UIUserInterfaceIdiomPad) {
            _contentView.layer.cornerRadius = 8.0;
            _contentView.layer.masksToBounds = YES;
        }
    }
    return _contentView;
}

- (UILabel *)titleLabel {
    if (!_titleLabel) {
        _titleLabel = [[UILabel alloc] init];
        _titleLabel.textAlignment = NSTextAlignmentCenter;
        _titleLabel.textColor = [PLVColorUtil colorFromHexString:@"#333333"];
        _titleLabel.font = [UIFont fontWithName:@"PingFang SC" size:16];
    }
    return _titleLabel;
}

- (UIView *)cameraPreView {
    if (!_cameraPreView) {
        _cameraPreView = [[UIView alloc] init];
        _cameraPreView.layer.cornerRadius = 4.0;
        _cameraPreView.layer.masksToBounds = YES;
    }
    return _cameraPreView;
}

- (UIImageView *)cameraDisableImageView {
    if (!_cameraDisableImageView) {
        _cameraDisableImageView = [[UIImageView alloc] init];
    }
    return _cameraDisableImageView;
}

- (UILabel *)cameraDisableLabel {
    if (!_cameraDisableLabel) {
        _cameraDisableLabel = [[UILabel alloc] init];
        _cameraDisableLabel.text = PLVLocalizedString(@"已关摄像头");
        _cameraDisableLabel.textAlignment = NSTextAlignmentCenter;
        _cameraDisableLabel.textColor = [PLVColorUtil colorFromHexString:@"#757575" alpha:0.4];
        _cameraDisableLabel.font = [UIFont fontWithName:@"PingFang SC" size:14];
    }
    return _cameraDisableLabel;
}

- (PLVLWLinkMicPreMediaSwitchView *)cameraSwitchView {
    if (!_cameraSwitchView) {
        _cameraSwitchView = [[PLVLWLinkMicPreMediaSwitchView alloc] init];
        _cameraSwitchView.titleLabel.text = PLVLocalizedString(@"摄像头");
        _cameraSwitchView.imageView.image = [PLVLWUtils imageForWatchResource:@"plvlw_linkmic_pre_camera_icon"];
        [_cameraSwitchView.mediaSwitch addTarget:self
                                          action:@selector(cameraSwitchAction:)
                                forControlEvents:UIControlEventValueChanged];
    }
    return _cameraSwitchView;
}

- (PLVLWLinkMicPreMediaSwitchView *)micSwitchView {
    if (!_micSwitchView) {
        _micSwitchView = [[PLVLWLinkMicPreMediaSwitchView alloc] init];
        _micSwitchView.titleLabel.text = PLVLocalizedString(@"麦克风");
        _micSwitchView.imageView.image = [PLVLWUtils imageForWatchResource:@"plvlw_linkmic_pre_mic_icon"];
        [_micSwitchView.mediaSwitch addTarget:self
                                       action:@selector(micSwitchAction:)
                             forControlEvents:UIControlEventValueChanged];
    }
    return _micSwitchView;
}

- (UISwitch *)cameraSwitch {
    return self.cameraSwitchView.mediaSwitch;
}

- (UISwitch *)micSwitch {
    return self.micSwitchView.mediaSwitch;
}

- (UIImageView *)tipsImageView {
    if (!_tipsImageView) {
        _tipsImageView = [[UIImageView alloc] init];
        _tipsImageView.image = [PLVLWUtils imageForWatchResource:@"plvlw_linkmic_pre_tips_icon"];
    }
    return _tipsImageView;
}

- (UILabel *)tipsLabel {
    if (!_tipsLabel) {
        _tipsLabel = [[UILabel alloc] init];
        _tipsLabel.textColor = [PLVColorUtil colorFromHexString:@"#757575"];
        _tipsLabel.font = [UIFont fontWithName:@"PingFang SC" size:12];
        _tipsLabel.text = PLVLocalizedString(@"连麦将收集人像信息，确认上麦视为同意");
        _tipsLabel.numberOfLines = 0;
    }
    return _tipsLabel;
}

- (UIButton *)rejectButton {
    if (!_rejectButton) {
        _rejectButton = [UIButton buttonWithType:UIButtonTypeCustom];
        _rejectButton.layer.cornerRadius = 20.0;
        _rejectButton.layer.borderColor = [PLVColorUtil colorFromHexString:@"#BEBEBE"].CGColor;
        _rejectButton.layer.borderWidth = 1.0;
        _rejectButton.titleLabel.font = [UIFont fontWithName:@"PingFang SC" size:14];
        [_rejectButton setTitleColor:[PLVColorUtil colorFromHexString:@"#757575"] forState:UIControlStateNormal];
        [_rejectButton setTitle:PLVLocalizedString(@"暂不连麦") forState:UIControlStateNormal];
        [_rejectButton addTarget:self
                          action:@selector(rejectLinkMicButtonAction)
                forControlEvents:UIControlEventTouchUpInside];
    }
    return _rejectButton;
}

- (UIButton *)linkMicButton {
    if (!_linkMicButton) {
        _linkMicButton = [UIButton buttonWithType:UIButtonTypeCustom];
        _linkMicButton.backgroundColor = [PLVColorUtil colorFromHexString:@"#3F76FC"];
        _linkMicButton.layer.cornerRadius = 20.0;
        _linkMicButton.titleLabel.font = [UIFont fontWithName:@"PingFang SC" size:14];
        [_linkMicButton setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
        [_linkMicButton setTitle:PLVLocalizedString(@"开始连麦") forState:UIControlStateNormal];
        [_linkMicButton addTarget:self
                           action:@selector(linkMicButtonAction)
                 forControlEvents:UIControlEventTouchUpInside];
    }
    return _linkMicButton;
}

- (NSTimeInterval)currentTimestamp {
    return [[NSDate date] timeIntervalSince1970] * 1000;
}

- (SystemSoundID)soundID {
    if (!_soundID || _soundID == 0) {
        SystemSoundID soundID = 0;
        CFURLRef url = (__bridge CFURLRef)[PLVCLinkMicUtils URLForCLinkMicResource:@"plv_linkmic_invitation_bgm.wav"];
        AudioServicesCreateSystemSoundID(url, &soundID);
        _soundID = soundID;
    }
    return _soundID;
}

- (BOOL)cameraOpen {
    return self.cameraSwitch.on;
}

- (BOOL)micOpen {
    return self.micSwitch.on;
}

#pragma mark - Setter

- (void)setIsOnlyAudio:(BOOL)isOnlyAudio {
    _isOnlyAudio = isOnlyAudio;
    if (_isOnlyAudio) {
        self.titleLabel.text = PLVLocalizedString(@"邀请你语音连麦");
        self.cameraDisableImageView.image = [PLVLWUtils imageForWatchResource:@"plvlw_linkmic_pre_onlyaudio_icon"];
        self.cameraPreView.backgroundColor = [PLVColorUtil colorFromHexString:@"#E1EEFF"];
        self.cameraDisableLabel.hidden = YES;
        self.cameraSwitchView.hidden = YES;
        self.cameraDisableImageView.frame = CGRectMake(0, 0, 120.0, 88.0);
    } else {
        self.titleLabel.text = PLVLocalizedString(@"邀请你视频连麦");
        self.cameraDisableImageView.image = [PLVLWUtils imageForWatchResource:@"plvlw_linkmic_pre_camera_close"];
        self.cameraPreView.backgroundColor = [PLVColorUtil colorFromHexString:@"#EEEEEE"];
        self.cameraDisableLabel.hidden = NO;
        self.cameraSwitchView.hidden = NO;
        self.cameraDisableImageView.frame = CGRectMake(0, 0, 80.0, 80.0);
    }
    [self setNeedsLayout];
}

#pragma mark - Events

- (void)rejectLinkMicButtonAction {
    [self showLinkMicPreviewView:NO];
    [self callbackForCancelLinkMicInvitationReason:PLVLWCancelLinkMicInvitationReason_Manual];
}

- (void)linkMicButtonAction {
    PLVCaptureDeviceType type = self.isOnlyAudio ? PLVCaptureDeviceTypeMicrophone : PLVCaptureDeviceTypeCameraAndMicrophone;
    NSString *message = [NSString stringWithFormat:PLVLocalizedString(@"参与直播需要%@权限，请前往系统设置开启权限"),
                         (self.isOnlyAudio ? PLVLocalizedString(@"麦克风") : PLVLocalizedString(@"摄像头与麦克风"))];
    __weak typeof(self) weakSelf = self;
    [[PLVCaptureDeviceManager sharedManager] requestAuthorizationWithType:type
                                                       grantedRefuseTips:message
                                                               completion:^(BOOL granted) {
        if (granted) {
            [weakSelf callbackForAcceptLinkMicInvitation];
        } else {
            [weakSelf callbackForCancelLinkMicInvitationReason:PLVLWCancelLinkMicInvitationReason_Permissions];
        }
        [weakSelf showLinkMicPreviewView:NO];
    }];
}

- (void)cameraSwitchAction:(UISwitch *)sender {
    if (!sender.on || [PLVCaptureDeviceManager sharedManager].cameraGranted) {
        [[PLVCaptureDeviceManager sharedManager] openCamera:sender.on];
        [self saveUserLinkMicPreConfig];
    } else {
        __weak typeof(self) weakSelf = self;
        NSString *message = PLVLocalizedString(@"参与直播需要摄像头权限，请前往系统设置开启权限");
        [[PLVCaptureDeviceManager sharedManager] requestAuthorizationWithType:PLVCaptureDeviceTypeCamera
                                                           grantedRefuseTips:message
                                                                   completion:^(BOOL granted) {
            if (!granted) {
                weakSelf.cameraSwitch.on = granted;
            }
            [weakSelf saveUserLinkMicPreConfig];
            [[PLVCaptureDeviceManager sharedManager] openCamera:granted];
        }];
    }
}

- (void)micSwitchAction:(UISwitch *)sender {
    [self saveUserLinkMicPreConfig];
}

#pragma mark - Timer

- (void)inviteLinkMicTimerAction {
    NSInteger leftTime = round((self.acceptInviteLinkMicLimitTs - self.currentTimestamp) / 1000.0);
    if (leftTime <= 0) {
        [self showLinkMicPreviewView:NO];
        [self callbackForCancelLinkMicInvitationReason:PLVLWCancelLinkMicInvitationReason_Timeout];
        return;
    }

    if ((kPLVLWLinkMicInvitationAnswerTTL - leftTime) % 9 == 0) {
        __weak typeof(self) weakSelf = self;
        NSTimeInterval socketSendTs = self.currentTimestamp;
        [self callbackForInviteLinkMicTTLCallback:^(NSInteger ttl) {
            if (ttl > -1) {
                NSTimeInterval socketAckTs = weakSelf.currentTimestamp;
                weakSelf.acceptInviteLinkMicLimitTs = socketSendTs + (socketAckTs - socketSendTs) / 2.0 + ttl * 1000;
            }
        }];
    }

    NSString *rejectButtonTitle = [NSString stringWithFormat:PLVLocalizedString(@"暂不连麦(%lds)"), (long)leftTime];
    [self.rejectButton setTitle:rejectButtonTitle forState:UIControlStateNormal];
}

@end

@implementation PLVLWLinkMicPreMediaSwitchView

- (instancetype)init {
    if (self = [super init]) {
        [self addSubview:self.imageView];
        [self addSubview:self.titleLabel];
        [self addSubview:self.mediaSwitch];
    }
    return self;
}

- (void)layoutSubviews {
    [super layoutSubviews];
    self.imageView.frame = CGRectMake(0, (CGRectGetHeight(self.frame) - 24.0) / 2.0, 24.0, 24.0);
    self.titleLabel.frame = CGRectMake(CGRectGetMaxX(self.imageView.frame) + 8.0,
                                       0,
                                       100.0,
                                       CGRectGetHeight(self.frame));
    self.mediaSwitch.frame = CGRectMake(CGRectGetWidth(self.frame) - 32.0,
                                        (CGRectGetHeight(self.frame) - 18.0) / 2.0,
                                        32.0,
                                        18.0);
}

- (UIImageView *)imageView {
    if (!_imageView) {
        _imageView = [[UIImageView alloc] init];
    }
    return _imageView;
}

- (UILabel *)titleLabel {
    if (!_titleLabel) {
        _titleLabel = [[UILabel alloc] init];
        _titleLabel.textAlignment = NSTextAlignmentLeft;
        _titleLabel.textColor = [PLVColorUtil colorFromHexString:@"#666666"];
        _titleLabel.font = [UIFont fontWithName:@"PingFang SC" size:16];
    }
    return _titleLabel;
}

- (UISwitch *)mediaSwitch {
    if (!_mediaSwitch) {
        _mediaSwitch = [[UISwitch alloc] init];
        _mediaSwitch.transform = CGAffineTransformMakeScale(0.627, 0.58);
        _mediaSwitch.onTintColor = [PLVColorUtil colorFromHexString:@"#3F76FC"];
    }
    return _mediaSwitch;
}

@end
