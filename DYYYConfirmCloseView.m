#import <UIKit/UIKit.h>
#import "DYYYUtils.h"
#import "DYYYDialogStyle.h"

// 自定义确认关闭弹窗类
@interface DYYYConfirmCloseView : UIView
@property(nonatomic, strong) UIVisualEffectView *blurView;
@property(nonatomic, strong) UIView *contentView;
@property(nonatomic, strong) UILabel *titleLabel;
@property(nonatomic, strong) UILabel *messageLabel;
@property(nonatomic, strong) UIButton *cancelButton;
@property(nonatomic, strong) UIButton *confirmButton;
@property(nonatomic, strong) UILabel *countdownLabel;
@property(nonatomic, assign) NSInteger countdown;
@property(nonatomic, strong) NSTimer *countdownTimer;

- (instancetype)initWithTitle:(NSString *)title message:(NSString *)message;
- (void)show;
- (void)dismiss;
@end

@implementation DYYYConfirmCloseView

- (instancetype)initWithTitle:(NSString *)title message:(NSString *)message {
    self = [super initWithFrame:UIScreen.mainScreen.bounds];
    if (self) {
        [DYYYDialogStyle applyDim:self];

        // 创建模糊效果
        BOOL isDarkMode = [DYYYUtils isDarkMode];

        self.blurView = [[UIVisualEffectView alloc] initWithEffect:[UIBlurEffect effectWithStyle:isDarkMode ? UIBlurEffectStyleDark : UIBlurEffectStyleLight]];
        self.blurView.frame = self.bounds;
        self.blurView.alpha = isDarkMode ? 0.3 : 0.2;

        // 内容容器 - 根据模式设置背景色
        CGFloat contentWidth = [DYYYDialogStyle cardWidth];
        self.contentView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, contentWidth, 200)];
        CGFloat screenHeight = UIScreen.mainScreen.bounds.size.height;
        self.contentView.center = CGPointMake(self.frame.size.width / 2, screenHeight / 2);
        [DYYYDialogStyle applyCard:self.contentView];
        [self addSubview:self.contentView];

        // 标题 - 根据模式设置颜色
        self.titleLabel = [[UILabel alloc] initWithFrame:CGRectMake(20, 20, contentWidth - 40, 30)];
        self.titleLabel.text = title;
        self.titleLabel.textAlignment = NSTextAlignmentCenter;
        [DYYYDialogStyle applyTitle:self.titleLabel];
        [self.contentView addSubview:self.titleLabel];

        // 消息 - 根据模式设置颜色
        self.messageLabel = [[UILabel alloc] initWithFrame:CGRectMake(20, 60, contentWidth - 40, 60)];
        self.messageLabel.text = message;
        self.messageLabel.textAlignment = NSTextAlignmentCenter;
        self.messageLabel.textColor =
            isDarkMode ? [UIColor colorWithRed:180 / 255.0 green:180 / 255.0 blue:185 / 255.0 alpha:1.0] : [UIColor colorWithRed:124 / 255.0 green:124 / 255.0 blue:130 / 255.0 alpha:1.0];
        self.messageLabel.font = [UIFont systemFontOfSize:15];
        self.messageLabel.numberOfLines = 0;
        [self.contentView addSubview:self.messageLabel];

        // 倒计时标签 - 强调色保持不变
        self.countdownLabel = [[UILabel alloc] initWithFrame:CGRectMake(20, 120, contentWidth - 40, 30)];
        self.countdownLabel.textAlignment = NSTextAlignmentCenter;
        self.countdownLabel.textColor = [UIColor colorWithRed:11 / 255.0 green:223 / 255.0 blue:154 / 255.0 alpha:1.0];  // #0BDF9A
        self.countdownLabel.font = [UIFont boldSystemFontOfSize:16];
        self.countdown = 5;
        self.countdownLabel.text = [NSString stringWithFormat:@"%ld 秒后自动关闭", (long)self.countdown];
        [self.contentView addSubview:self.countdownLabel];

        // 按钮区：pxx 风格 12pt 圆角灰/蓝双按钮
        UIView *buttonContainer = [[UIView alloc] initWithFrame:CGRectMake(0, 160, contentWidth, 80)];
        [self.contentView addSubview:buttonContainer];
        self.cancelButton = [DYYYDialogStyle buttonWithTitle:@"取消关闭" primary:NO target:self action:@selector(cancelTapped)];
        self.confirmButton = [DYYYDialogStyle buttonWithTitle:@"关闭抖音" primary:YES target:self action:@selector(confirmTapped)];
        [DYYYDialogStyle layoutDualButtonsIn:buttonContainer cancel:self.cancelButton confirm:self.confirmButton];
        [buttonContainer addSubview:self.cancelButton];
        [buttonContainer addSubview:self.confirmButton];
        [DYYYDialogStyle finalizeCard:self.contentView titleLabel:self.titleLabel buttonContainer:buttonContainer];
    }
    return self;
}

- (void)show {
    UIWindow *window = [DYYYUtils getActiveWindow];
    if (!window) {
        window = UIApplication.sharedApplication.windows.firstObject;
    }
    if (!window) {
        return;
    }
    [window addSubview:self];

    [DYYYDialogStyle showRoot:self card:self.contentView completion:^{
          [self startCountdownTimer];
    }];
}

- (void)updateCountdown {
    self.countdown--;
    self.countdownLabel.text = [NSString stringWithFormat:@"%ld 秒后自动关闭", (long)self.countdown];

    if (self.countdown <= 0) {
        [self stopCountdownTimer];
        [self confirmTapped];
    }
}

- (void)dismiss {
    [self stopCountdownTimer];
    [DYYYDialogStyle dismissRoot:self card:self.contentView completion:nil];
}

- (void)cancelTapped {
    [self dismiss];
}

- (void)confirmTapped {
    [self dismiss];
    // 延迟执行关闭
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.2 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
      exit(0);
    });
}

- (void)startCountdownTimer {
    if (self.countdownTimer && [self.countdownTimer isValid]) {
        return;
    }
    NSTimer *timer = [NSTimer scheduledTimerWithTimeInterval:1.0 target:self selector:@selector(updateCountdown) userInfo:nil repeats:YES];
    self.countdownTimer = timer;
}

- (void)stopCountdownTimer {
    if (self.countdownTimer) {
        [self.countdownTimer invalidate];
        self.countdownTimer = nil;
    }
}

- (void)dealloc {
    [self stopCountdownTimer];
}

@end
