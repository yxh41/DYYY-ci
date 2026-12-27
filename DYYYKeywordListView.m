#import "DYYYKeywordListView.h"
#import "DYYYCustomInputView.h"
#import "DYYYUtils.h"
#import "DYYYDialogStyle.h"

@interface DYYYKeywordListView ()

@property(nonatomic, strong) UIVisualEffectView *blurView;
@property(nonatomic, strong) UIView *contentView;
@property(nonatomic, strong) UILabel *titleLabel;
@property(nonatomic, strong) UITableView *keywordsTableView;
@property(nonatomic, strong) UIButton *addButton;
@property(nonatomic, strong) UIButton *cancelButton;
@property(nonatomic, strong) UIButton *confirmButton;
@property(nonatomic, assign) CGRect originalFrame;
@property(nonatomic, strong) NSMutableArray *keywords;

@end

@implementation DYYYKeywordListView

- (void)setAddItemTitle:(NSString *)addItemTitle {
    _addItemTitle = [addItemTitle copy];
    NSString *addTitle = _addItemTitle ?: @"添加";
    if (self.addButton) {
        [self.addButton setTitle:[@"+ " stringByAppendingString:addTitle] forState:UIControlStateNormal];
    }
}

- (instancetype)initWithTitle:(NSString *)title keywords:(NSArray *)keywords {
    if (self = [super initWithFrame:UIScreen.mainScreen.bounds]) {
        self.keywords = [NSMutableArray arrayWithArray:keywords ?: @[]];
        self.addItemTitle = @"添加过滤项";
        self.editItemTitle = @"编辑过滤项";
        self.inputPlaceholder = @"请输入过滤项";
        [DYYYDialogStyle applyDim:self];

        BOOL isDarkMode = [DYYYUtils isDarkMode];

        // 创建模糊效果背景
        self.blurView = [[UIVisualEffectView alloc] initWithEffect:[UIBlurEffect effectWithStyle:isDarkMode ? UIBlurEffectStyleDark : UIBlurEffectStyleLight]];
        self.blurView.frame = self.bounds;
        self.blurView.alpha = isDarkMode ? 0.3 : 0.2;

        // 创建内容视图 - 根据模式设置背景色
        self.contentView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, [DYYYDialogStyle cardWidth], 350)];
        CGFloat screenHeight = UIScreen.mainScreen.bounds.size.height;
        self.contentView.center = CGPointMake(self.frame.size.width / 2, screenHeight / 3);
        self.originalFrame = self.contentView.frame;
        [DYYYDialogStyle applyCard:self.contentView];
        [self addSubview:self.contentView];

        // 主标题 - 根据模式设置文本颜色
        self.titleLabel = [[UILabel alloc] initWithFrame:CGRectMake(20, 20, 260, 24)];
        self.titleLabel.text = title ?: @"过滤过滤项";
        self.titleLabel.textAlignment = NSTextAlignmentCenter;
        [DYYYDialogStyle applyTitle:self.titleLabel];
        [self.contentView addSubview:self.titleLabel];

        // 表格视图 - 根据模式设置背景色和分隔线颜色
        self.keywordsTableView = [[UITableView alloc] initWithFrame:CGRectMake(20, 54, 260, 260)];
        self.keywordsTableView.delegate = self;
        self.keywordsTableView.dataSource = self;
        self.keywordsTableView.backgroundColor =
            isDarkMode ? [UIColor colorWithRed:45 / 255.0 green:45 / 255.0 blue:45 / 255.0 alpha:1.0] : [UIColor colorWithRed:245 / 255.0 green:245 / 255.0 blue:245 / 255.0 alpha:1.0];
        self.keywordsTableView.layer.cornerRadius = 8;
        self.keywordsTableView.tableFooterView = [UIView new];  // 隐藏空行分隔线
        self.keywordsTableView.separatorStyle = UITableViewCellSeparatorStyleSingleLine;
        self.keywordsTableView.separatorInset = UIEdgeInsetsMake(0, 15, 0, 15);
        self.keywordsTableView.separatorColor =
            isDarkMode ? [UIColor colorWithRed:60 / 255.0 green:60 / 255.0 blue:60 / 255.0 alpha:1.0] : [UIColor colorWithRed:230 / 255.0 green:230 / 255.0 blue:230 / 255.0 alpha:1.0];
        [self.contentView addSubview:self.keywordsTableView];

        // 添加按钮 - 根据模式设置背景色
        self.addButton = [UIButton buttonWithType:UIButtonTypeSystem];
        self.addButton.frame = CGRectMake(20, 324, 260, 40);
        self.addButton.backgroundColor =
            isDarkMode ? [UIColor colorWithRed:45 / 255.0 green:45 / 255.0 blue:45 / 255.0 alpha:1.0] : [UIColor colorWithRed:245 / 255.0 green:245 / 255.0 blue:245 / 255.0 alpha:1.0];
        self.addButton.layer.cornerRadius = 8;
        NSString *addTitle = self.addItemTitle ?: @"添加";
        [self.addButton setTitle:[@"+ " stringByAppendingString:addTitle] forState:UIControlStateNormal];
        [self.addButton setTitleColor:[UIColor colorWithRed:11 / 255.0 green:223 / 255.0 blue:154 / 255.0 alpha:1.0] forState:UIControlStateNormal];  // 强调色保持不变 #0BDF9A
        [self.addButton addTarget:self action:@selector(addKeywordTapped) forControlEvents:UIControlEventTouchUpInside];
        [self.contentView addSubview:self.addButton];

        // 按钮区：pxx 风格 12pt 圆角灰/蓝双按钮
        UIView *buttonContainer = [[UIView alloc] initWithFrame:CGRectMake(0, 374, [DYYYDialogStyle cardWidth], 80)];
        [self.contentView addSubview:buttonContainer];
        self.cancelButton = [DYYYDialogStyle buttonWithTitle:@"取消" primary:NO target:self action:@selector(cancelTapped)];
        self.confirmButton = [DYYYDialogStyle buttonWithTitle:@"确定" primary:YES target:self action:@selector(confirmTapped)];
        [DYYYDialogStyle layoutDualButtonsIn:buttonContainer cancel:self.cancelButton confirm:self.confirmButton];
        [buttonContainer addSubview:self.cancelButton];
        [buttonContainer addSubview:self.confirmButton];
        [DYYYDialogStyle finalizeCard:self.contentView titleLabel:self.titleLabel buttonContainer:buttonContainer];
        self.originalFrame = self.contentView.frame;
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

- (void)addKeywordTapped {
    DYYYCustomInputView *inputView = [[DYYYCustomInputView alloc] initWithTitle:self.addItemTitle defaultText:nil placeholder:self.inputPlaceholder];

    __weak __typeof(self) weakSelf = self;
    inputView.onConfirm = ^(NSString *text) {
      if (text.length > 0) {
          // 使用逗号分隔多个过滤项
          NSArray *newKeywords = [text componentsSeparatedByString:@","];
          for (NSString *keyword in newKeywords) {
              NSString *trimmedKeyword = [keyword stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
              if (trimmedKeyword.length > 0) {
                  [weakSelf.keywords addObject:trimmedKeyword];
              }
          }
          [weakSelf.keywordsTableView reloadData];
      }
    };

    [inputView show];
}

- (void)confirmTapped {
    if (self.onConfirm) {
        self.onConfirm([self.keywords copy]);
    }
    [self dismiss];
}

- (void)cancelTapped {
    if (self.onCancel) {
        self.onCancel();
    }
    [self dismiss];
}

#pragma mark - UITableViewDataSource

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.keywords.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    static NSString *cellIdentifier = @"KeywordCell";
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellIdentifier];

    BOOL isDarkMode = [DYYYUtils isDarkMode];

    if (!cell) {
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:cellIdentifier];

        // 删除按钮
        UIButton *deleteButton = [UIButton buttonWithType:UIButtonTypeCustom];
        deleteButton.frame = CGRectMake(0, 0, 30, 30);

        // 自绘制叉号图标
        UIGraphicsBeginImageContextWithOptions(CGSizeMake(12, 12), NO, 0);
        CGContextRef context = UIGraphicsGetCurrentContext();

        CGContextSetStrokeColorWithColor(context, [UIColor colorWithRed:180 / 255.0 green:180 / 255.0 blue:185 / 255.0 alpha:1.0].CGColor);
        CGContextSetLineWidth(context, 1.5);

        CGContextMoveToPoint(context, 1, 1);
        CGContextAddLineToPoint(context, 11, 11);

        CGContextMoveToPoint(context, 11, 1);
        CGContextAddLineToPoint(context, 1, 11);

        CGContextStrokePath(context);

        UIImage *xImage = UIGraphicsGetImageFromCurrentImageContext();
        UIGraphicsEndImageContext();

        [deleteButton setImage:xImage forState:UIControlStateNormal];
        deleteButton.adjustsImageWhenHighlighted = YES;

        [deleteButton addTarget:self action:@selector(deleteKeyword:) forControlEvents:UIControlEventTouchUpInside];

        cell.accessoryView = deleteButton;
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        cell.backgroundColor = [UIColor clearColor];
        cell.textLabel.textColor =
            isDarkMode ? [UIColor colorWithRed:230 / 255.0 green:230 / 255.0 blue:235 / 255.0 alpha:1.0] : [UIColor colorWithRed:45 / 255.0 green:47 / 255.0 blue:56 / 255.0 alpha:1.0];
    }

    // 配置单元格
    cell.textLabel.text = self.keywords[indexPath.row];
    cell.accessoryView.tag = indexPath.row;

    // 设置背景色透明，以便表格背景色可见
    cell.backgroundColor = [UIColor clearColor];

    return cell;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 44.0;
}

#pragma mark - UITableViewDelegate

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];

    NSString *currentKeyword = self.keywords[indexPath.row];
    DYYYCustomInputView *inputView = [[DYYYCustomInputView alloc] initWithTitle:self.editItemTitle defaultText:currentKeyword placeholder:self.inputPlaceholder];

    __weak __typeof(self) weakSelf = self;
    inputView.onConfirm = ^(NSString *text) {
      if (text.length > 0) {
          weakSelf.keywords[indexPath.row] = text;
          [weakSelf.keywordsTableView reloadRowsAtIndexPaths:@[ indexPath ] withRowAnimation:UITableViewRowAnimationNone];
      }
    };

    [inputView show];
}

- (void)deleteKeyword:(UIButton *)sender {
    NSInteger index = sender.tag;
    if (index < self.keywords.count) {
        [self.keywords removeObjectAtIndex:index];
        [self.keywordsTableView reloadData];
    }
}

@end
