#import "DYYYCustomInputView.h"
#import "DYYYUtils.h"
#import "DYYYDialogStyle.h"

@implementation DYYYCustomInputView

- (instancetype)initWithTitle:(NSString *)title defaultText:(NSString *)defaultText placeholder:(NSString *)placeholder {
    if (self = [super initWithFrame:UIScreen.mainScreen.bounds]) {
        self.defaultText = defaultText;
        self.placeholderText = placeholder;
        [DYYYDialogStyle applyDim:self];

        BOOL isDarkMode = [DYYYUtils isDarkMode];

        self.blurView = [[UIVisualEffectView alloc] initWithEffect:[UIBlurEffect effectWithStyle:isDarkMode ? UIBlurEffectStyleDark : UIBlurEffectStyleLight]];
        self.blurView.frame = self.bounds;
        self.blurView.alpha = isDarkMode ? 0.3 : 0.2;

        // 创建内容视图 - 根据模式设置背景色
        self.contentView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, [DYYYDialogStyle cardWidth], 180)];
        CGFloat screenHeight = UIScreen.mainScreen.bounds.size.height;
        self.contentView.center = CGPointMake(self.frame.size.width / 2, screenHeight / 3);
        self.originalFrame = self.contentView.frame;
        [DYYYDialogStyle applyCard:self.contentView];
        [self addSubview:self.contentView];

        // 主标题 - 根据模式设置颜色
        self.titleLabel = [[UILabel alloc] initWithFrame:CGRectMake(20, 20, 260, 24)];
        self.titleLabel.text = title;
        self.titleLabel.textAlignment = NSTextAlignmentCenter;
        [DYYYDialogStyle applyTitle:self.titleLabel];
        [self.contentView addSubview:self.titleLabel];

        // 输入框 - 根据模式设置背景和文字颜色
        self.inputTextField = [[UITextField alloc] initWithFrame:CGRectMake(20, 64, 260, 40)];
        self.inputTextField.backgroundColor =
            isDarkMode ? [UIColor colorWithRed:45 / 255.0 green:45 / 255.0 blue:45 / 255.0 alpha:1.0] : [UIColor colorWithRed:245 / 255.0 green:245 / 255.0 blue:245 / 255.0 alpha:1.0];
        self.inputTextField.textColor =
            isDarkMode ? [UIColor colorWithRed:230 / 255.0 green:230 / 255.0 blue:235 / 255.0 alpha:1.0] : [UIColor colorWithRed:45 / 255.0 green:47 / 255.0 blue:56 / 255.0 alpha:1.0];

        // 使用自定义占位符文本，根据模式设置占位符颜色
        NSString *placeholderString = placeholder.length > 0 ? placeholder : @"请输入内容";
        UIColor *placeholderColor =
            isDarkMode ? [UIColor colorWithRed:160 / 255.0 green:160 / 255.0 blue:165 / 255.0 alpha:1.0] : [UIColor colorWithRed:124 / 255.0 green:124 / 255.0 blue:130 / 255.0 alpha:1.0];
        self.inputTextField.attributedPlaceholder = [[NSAttributedString alloc] initWithString:placeholderString attributes:@{NSForegroundColorAttributeName : placeholderColor}];

        self.inputTextField.leftView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 10, 40)];
        self.inputTextField.leftViewMode = UITextFieldViewModeAlways;
        self.inputTextField.layer.cornerRadius = 8;
        self.inputTextField.tintColor = [UIColor colorWithRed:11 / 255.0 green:223 / 255.0 blue:154 / 255.0 alpha:1.0];  // #0BDF9A 强调色保持不变
        self.inputTextField.delegate = self;
        self.inputTextField.returnKeyType = UIReturnKeyDone;
        self.inputTextField.keyboardAppearance = isDarkMode ? UIKeyboardAppearanceDark : UIKeyboardAppearanceLight;

        // 设置默认文本
        if (defaultText && defaultText.length > 0) {
            self.inputTextField.text = defaultText;
        }

        [self.contentView addSubview:self.inputTextField];

        // 按钮区：pxx 风格 12pt 圆角灰/蓝双按钮
        UIView *buttonContainer = [[UIView alloc] initWithFrame:CGRectMake(0, 124, [DYYYDialogStyle cardWidth], 80)];
        [self.contentView addSubview:buttonContainer];
        self.cancelButton = [DYYYDialogStyle buttonWithTitle:@"取消" primary:NO target:self action:@selector(cancelTapped)];
        self.confirmButton = [DYYYDialogStyle buttonWithTitle:@"确定" primary:YES target:self action:@selector(confirmTapped)];
        [DYYYDialogStyle layoutDualButtonsIn:buttonContainer cancel:self.cancelButton confirm:self.confirmButton];
        [buttonContainer addSubview:self.cancelButton];
        [buttonContainer addSubview:self.confirmButton];
        [DYYYDialogStyle finalizeCard:self.contentView titleLabel:self.titleLabel buttonContainer:buttonContainer];
        self.originalFrame = self.contentView.frame;

        // 注册键盘通知
        [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(keyboardWillShow:) name:UIKeyboardWillShowNotification object:nil];
        [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(keyboardWillHide:) name:UIKeyboardWillHideNotification object:nil];
    }
    return self;
}

- (instancetype)initWithTitle:(NSString *)title defaultText:(NSString *)defaultText {
    return [self initWithTitle:title defaultText:defaultText placeholder:nil];
}

- (instancetype)initWithTitle:(NSString *)title {
    return [self initWithTitle:title defaultText:nil placeholder:nil];
}

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self name:UIKeyboardWillShowNotification object:nil];
    [[NSNotificationCenter defaultCenter] removeObserver:self name:UIKeyboardWillHideNotification object:nil];
}

// 键盘即将显示
- (void)keyboardWillShow:(NSNotification *)notification {
    NSDictionary *info = [notification userInfo];
    CGSize keyboardSize = [[info objectForKey:UIKeyboardFrameEndUserInfoKey] CGRectValue].size;
    CGFloat keyboardHeight = keyboardSize.height;

    CGRect screenBounds = [UIScreen mainScreen].bounds;
    CGFloat screenHeight = screenBounds.size.height;

    CGFloat contentViewBottom = self.contentView.frame.origin.y + self.contentView.frame.size.height;
    CGFloat bottomDistance = screenHeight - contentViewBottom;

    if (bottomDistance < keyboardHeight + 20) {
        CGFloat offsetY = keyboardHeight + 20 - bottomDistance;

        [UIView animateWithDuration:0.12
                         animations:^{
                           CGRect newFrame = self.contentView.frame;
                           newFrame.origin.y -= offsetY;
                           self.contentView.frame = newFrame;
                         }];
    }
}

- (void)keyboardWillHide:(NSNotification *)notification {
    [UIView animateWithDuration:0.1
                     animations:^{
                       self.contentView.frame = self.originalFrame;
                     }];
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
          [self.inputTextField becomeFirstResponder];
    }];
}

- (void)dismiss {
    [DYYYDialogStyle dismissRoot:self card:self.contentView completion:nil];
}

- (void)confirmTapped {
    if (self.onConfirm) {
        self.onConfirm(self.inputTextField.text);
    }
    [self dismiss];
}

- (void)cancelTapped {
    if (self.onCancel) {
        self.onCancel();
    }
    [self dismiss];
}

- (BOOL)textFieldShouldReturn:(UITextField *)textField {
    [self confirmTapped];
    return YES;
}

@end
