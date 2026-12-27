#import "DYYYIconOptionsDialogView.h"
#import "DYYYUtils.h"
#import "DYYYDialogStyle.h"

@implementation DYYYIconOptionsDialogView

- (instancetype)initWithTitle:(NSString *)title previewImage:(UIImage *)image {
    if (self = [super initWithFrame:UIScreen.mainScreen.bounds]) {
        [DYYYDialogStyle applyDim:self];

        // 判断当前是否为深色模式
        BOOL isDarkMode = [DYYYUtils isDarkMode];

        // 创建模糊效果视图 - 根据模式调整样式
        self.blurView = [[UIVisualEffectView alloc] initWithEffect:[UIBlurEffect effectWithStyle:isDarkMode ? UIBlurEffectStyleDark : UIBlurEffectStyleLight]];
        self.blurView.frame = self.bounds;
        self.blurView.alpha = isDarkMode ? 0.3 : 0.2;

        // 创建内容视图 - 根据模式设置背景色
        CGFloat contentHeight = image ? 300 : 200;  // 如果有图片预览则增加高度
        self.contentView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, [DYYYDialogStyle cardWidth], contentHeight)];
        self.contentView.center = CGPointMake(self.frame.size.width / 2, self.frame.size.height / 2);
        [DYYYDialogStyle applyCard:self.contentView];
        [self addSubview:self.contentView];

        // 标题 - 根据模式设置文本颜色
        self.titleLabel = [[UILabel alloc] initWithFrame:CGRectMake(20, 20, 260, 24)];
        self.titleLabel.text = title;
        [DYYYDialogStyle applyTitle:self.titleLabel];
        [self.contentView addSubview:self.titleLabel];

        // 如果有图片，添加预览
        CGFloat buttonStartY = 54;
        if (image) {
            CGFloat imageViewSize = 120;
            self.previewImageView = [[UIImageView alloc] initWithFrame:CGRectMake(([DYYYDialogStyle cardWidth] - imageViewSize) / 2, 54, imageViewSize, imageViewSize)];
            self.previewImageView.contentMode = UIViewContentModeScaleAspectFit;
            self.previewImageView.image = image;
            self.previewImageView.layer.cornerRadius = 8;
            // 根据模式设置边框颜色
            self.previewImageView.layer.borderColor = isDarkMode ? [UIColor colorWithRed:60 / 255.0 green:60 / 255.0 blue:60 / 255.0 alpha:1.0].CGColor
                                                                 : [UIColor colorWithRed:230 / 255.0 green:230 / 255.0 blue:230 / 255.0 alpha:1.0].CGColor;
            self.previewImageView.layer.borderWidth = 0.5;
            self.previewImageView.clipsToBounds = YES;
            [self.contentView addSubview:self.previewImageView];
            buttonStartY = 184;  // 调整按钮位置
        }

        // 按钮区：pxx 风格 12pt 圆角灰/蓝双按钮
        UIView *buttonContainer = [[UIView alloc] initWithFrame:CGRectMake(0, contentHeight - 55.5, [DYYYDialogStyle cardWidth], 80)];
        [self.contentView addSubview:buttonContainer];
        self.clearButton = [DYYYDialogStyle buttonWithTitle:@"清除" primary:NO target:self action:@selector(clearButtonTapped)];
        self.selectButton = [DYYYDialogStyle buttonWithTitle:@"选择" primary:YES target:self action:@selector(selectButtonTapped)];
        [DYYYDialogStyle layoutDualButtonsIn:buttonContainer cancel:self.clearButton confirm:self.selectButton];
        [buttonContainer addSubview:self.clearButton];
        [buttonContainer addSubview:self.selectButton];
        [DYYYDialogStyle finalizeCard:self.contentView titleLabel:self.titleLabel buttonContainer:buttonContainer];

        // 添加点击空白处关闭的手势
        UITapGestureRecognizer *tapGesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(handleBackgroundTap:)];
        [self addGestureRecognizer:tapGesture];
    }
    return self;
}

// 处理背景点击事件
- (void)handleBackgroundTap:(UITapGestureRecognizer *)gesture {
    CGPoint location = [gesture locationInView:self];
    if (!CGRectContainsPoint(self.contentView.frame, location)) {
        [self dismiss];
    }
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

- (void)clearButtonTapped {
    if (self.onClear) {
        self.onClear();
    }
    [self dismiss];
}

- (void)selectButtonTapped {
    if (self.onSelect) {
        self.onSelect();
    }
    [self dismiss];
}

@end
