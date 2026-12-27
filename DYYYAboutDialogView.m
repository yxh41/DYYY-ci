#import "DYYYAboutDialogView.h"
#import "DYYYUtils.h"
#import "DYYYDialogStyle.h"

@implementation DYYYAboutDialogView

- (instancetype)initWithTitle:(NSString *)title message:(NSString *)message {
    if (self = [super initWithFrame:UIScreen.mainScreen.bounds]) {
        [DYYYDialogStyle applyDim:self];

        // 判断当前深色/浅色模式
        BOOL isDarkMode = [DYYYUtils isDarkMode];

        // 创建模糊效果视图 - 根据模式调整效果样式
        self.blurView = [[UIVisualEffectView alloc] initWithEffect:[UIBlurEffect effectWithStyle:isDarkMode ? UIBlurEffectStyleDark : UIBlurEffectStyleLight]];
        self.blurView.frame = self.bounds;
        self.blurView.alpha = isDarkMode ? 0.3 : 0.2;

        // 计算文本高度，动态调整弹窗高度
        UIFont *messageFont = [UIFont systemFontOfSize:15];
        CGSize constraintSize = CGSizeMake(260, CGFLOAT_MAX);
        NSAttributedString *attributedMessage = [[NSAttributedString alloc] initWithString:message attributes:@{NSFontAttributeName : messageFont}];
        CGRect textRect = [attributedMessage boundingRectWithSize:constraintSize options:NSStringDrawingUsesLineFragmentOrigin context:nil];

        CGFloat textHeight = textRect.size.height;
        CGFloat maxTextHeight = 320;
        CGFloat titleHeight = 44;
        CGFloat buttonHeight = 58;
        CGFloat buttonPadding = 28;
        CGFloat actualTextHeight = MIN(textHeight, maxTextHeight);
        CGFloat contentHeight = titleHeight + actualTextHeight + buttonHeight + buttonPadding;
        BOOL needsScrolling = textHeight > maxTextHeight;

        // 创建内容视图 - 根据模式选择背景色
        self.contentView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, [DYYYDialogStyle cardWidth], contentHeight)];
        self.contentView.center = CGPointMake(self.frame.size.width / 2, self.frame.size.height / 2);
        [DYYYDialogStyle applyCard:self.contentView];
        [self addSubview:self.contentView];

        // 标题 - 根据模式调整文本颜色
        self.titleLabel = [[UILabel alloc] initWithFrame:CGRectMake(20, 20, 260, 24)];
        self.titleLabel.text = title;
        [DYYYDialogStyle applyTitle:self.titleLabel];
        [self.contentView addSubview:self.titleLabel];

        // 消息内容 - 适配深色模式
        self.messageTextView = [[UITextView alloc] initWithFrame:CGRectMake(20, 54, 260, (contentHeight - buttonHeight - 54))];
        self.messageTextView.backgroundColor = self.contentView.backgroundColor;
        self.messageTextView.font = messageFont;
        self.messageTextView.editable = NO;
        self.messageTextView.scrollEnabled = needsScrolling;
        self.messageTextView.showsVerticalScrollIndicator = needsScrolling;
        self.messageTextView.dataDetectorTypes = UIDataDetectorTypeLink;
        self.messageTextView.selectable = YES;

        // 创建段落样式并设置居中对齐
        NSMutableParagraphStyle *paragraphStyle = [[NSMutableParagraphStyle alloc] init];
        paragraphStyle.alignment = NSTextAlignmentCenter;
        NSMutableAttributedString *attributedString = [[NSMutableAttributedString alloc] initWithString:message];
        [attributedString addAttribute:NSParagraphStyleAttributeName value:paragraphStyle range:NSMakeRange(0, message.length)];
        [attributedString addAttribute:NSFontAttributeName
                                 value:messageFont  // 使用自定义的 messageFont
                                 range:NSMakeRange(0, message.length)];

        // 根据模式设置整体文本颜色
        UIColor *messageTextColor =
            isDarkMode ? [UIColor colorWithRed:180 / 255.0 green:180 / 255.0 blue:185 / 255.0 alpha:1.0] : [UIColor colorWithRed:124 / 255.0 green:124 / 255.0 blue:130 / 255.0 alpha:1.0];
        [attributedString addAttribute:NSForegroundColorAttributeName value:messageTextColor range:NSMakeRange(0, message.length)];

        // 保持链接设置
        NSRange telegramRange = [message rangeOfString:@"Telegram @vita_app"];
        if (telegramRange.location != NSNotFound) {
            [attributedString addAttribute:NSLinkAttributeName value:@"https://t.me/vita_app" range:telegramRange];
        }

        NSRange githubRange = [message rangeOfString:@"仓库地址 Wtrwx/DYYY"];
        if (githubRange.location != NSNotFound) {
            [attributedString addAttribute:NSLinkAttributeName value:@"https://github.com/Wtrwx/DYYY" range:githubRange];
        }

        NSRange huamiGithubRange = [message rangeOfString:@"开源地址 huami1314/DYYY"];
        if (huamiGithubRange.location != NSNotFound) {
            [attributedString addAttribute:NSLinkAttributeName value:@"https://github.com/huami1314/DYYY" range:huamiGithubRange];
        }
        NSRange huamiTGGroup = [message rangeOfString:@"Telegram @huamidev"];
        if (huamiTGGroup.location != NSNotFound) {
            [attributedString addAttribute:NSLinkAttributeName value:@"https://t.me/huamidev" range:huamiTGGroup];
        }
        self.messageTextView.attributedText = attributedString;

        // 设置链接颜色
        self.messageTextView.linkTextAttributes = @{
            NSForegroundColorAttributeName : [UIColor colorWithRed:11 / 255.0 green:223 / 255.0 blue:154 / 255.0 alpha:1.0],  // #0BDF9A 链接颜色保持不变
            NSUnderlineStyleAttributeName : @(NSUnderlineStyleSingle)
        };

        [self.contentView addSubview:self.messageTextView];

        // 按钮区：pxx 风格 12pt 圆角蓝色主按钮
        UIView *buttonContainer = [[UIView alloc] initWithFrame:CGRectMake(0, contentHeight - buttonHeight, [DYYYDialogStyle cardWidth], 80)];
        [self.contentView addSubview:buttonContainer];
        self.confirmButton = [DYYYDialogStyle buttonWithTitle:@"确定" primary:YES target:self action:@selector(confirmTapped)];
        [DYYYDialogStyle layoutSingleButtonIn:buttonContainer button:self.confirmButton];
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
    }];
}

- (void)dismiss {
    [DYYYDialogStyle dismissRoot:self card:self.contentView completion:nil];
}

- (void)confirmTapped {
    if (self.onConfirm) {
        self.onConfirm();
    }
    [self dismiss];
}

@end
