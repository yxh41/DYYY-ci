//
//  DYYYSettingViewController.m
//  b41: XUU² 弹窗设置页视觉风格（浅色渐变毛玻璃卡片 + 徽标头 + 搜索 + 分组入口 + 底部图标栏）
//  弹出方式仍由 DYYY.xm 的双指长按底部抽屉负责，本文件不改任何弹出逻辑与回调 API。
//
#import "DYYYSettingViewController.h"
#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
#import "DYYYConstants.h"
#import "DYYYSelfTest.h"

typedef NS_ENUM(NSInteger, DYYYSettingItemType) { DYYYSettingItemTypeSwitch, DYYYSettingItemTypeTextField, DYYYSettingItemTypePicker };

typedef NS_ENUM(NSInteger, DYYYSettingViewMode) {
    DYYYSettingViewModeDirectory = 0,
    DYYYSettingViewModeGroup,
    DYYYSettingViewModeSearch
};

/* b41：浅色柔和毛玻璃卡片配色（图 1 风格） */
#define DYYYInk        [UIColor colorWithRed:28/255.0  green:28/255.0  blue:30/255.0  alpha:1.0]   /* 主文字 */
#define DYYYCinnabar   [UIColor colorWithRed:52/255.0  green:199/255.0 blue:89/255.0  alpha:1.0]   /* 在线绿点 */
#define DYYYGold       [UIColor colorWithRed:99/255.0  green:99/255.0  blue:104/255.0 alpha:1.0]   /* 次要文字 */
#define DYYYGoldDim    [UIColor colorWithRed:210/255.0 green:210/255.0 blue:214/255.0 alpha:1.0]   /* 细线 */
#define DYYYPaper      [UIColor colorWithRed:248/255.0 green:247/255.0 blue:250/255.0 alpha:1.0]   /* 浅色底 */
#define DYYYGoldLight  [UIColor colorWithRed:146/255.0 green:146/255.0 blue:152/255.0 alpha:1.0]   /* 说明文字 */
#define DYYYCellInk    [UIColor colorWithWhite:1.0 alpha:0.68]                                     /* 半透明白卡 */
#define DYYYMuted      [UIColor colorWithRed:146/255.0 green:146/255.0 blue:152/255.0 alpha:1.0]
#define DYYYAccent     [UIColor colorWithRed:74/255.0  green:140/255.0 blue:122/255.0 alpha:1.0]   /* 开关/强调，与抽屉手柄呼应 */

@interface DYYYSettingItem : NSObject

@property(nonatomic, copy) NSString *title;
@property(nonatomic, copy) NSString *key;
@property(nonatomic, assign) DYYYSettingItemType type;
@property(nonatomic, copy, nullable) NSString *placeholder;

+ (instancetype)itemWithTitle:(NSString *)title key:(NSString *)key type:(DYYYSettingItemType)type;
+ (instancetype)itemWithTitle:(NSString *)title key:(NSString *)key type:(DYYYSettingItemType)type placeholder:(nullable NSString *)placeholder;

@end

@implementation DYYYSettingItem

+ (instancetype)itemWithTitle:(NSString *)title key:(NSString *)key type:(DYYYSettingItemType)type {
    return [self itemWithTitle:title key:key type:type placeholder:nil];
}

+ (instancetype)itemWithTitle:(NSString *)title key:(NSString *)key type:(DYYYSettingItemType)type placeholder:(nullable NSString *)placeholder {
    DYYYSettingItem *item = [[DYYYSettingItem alloc] init];
    item.title = title;
    item.key = key;
    item.type = type;
    item.placeholder = placeholder;
    return item;
}

@end

@interface DYYYSettingViewController () <UITableViewDelegate, UITableViewDataSource, UITextFieldDelegate>

@property(nonatomic, strong) UITableView *tableView;
@property(nonatomic, strong) NSArray<NSArray<DYYYSettingItem *> *> *settingSections;
@property(nonatomic, strong) NSMutableArray<NSString *> *sectionTitles;
@property(nonatomic, strong) UIVisualEffectView *blurEffectView;
@property(nonatomic, assign) BOOL isAgreementShown;

@property(nonatomic, assign) DYYYSettingViewMode viewMode;
@property(nonatomic, assign) NSInteger activeGroupIndex;
@property(nonatomic, strong) NSArray<NSIndexPath *> *searchResults;
@property(nonatomic, strong) UITextField *searchField;
@property(nonatomic, strong) UIView *directoryHeader;
@property(nonatomic, strong) UIView *directoryFooter;
@property(nonatomic, strong) UIView *subHeader;
@property(nonatomic, strong) UIView *subFooter;
@property(nonatomic, assign) DYYYSettingViewMode lastViewMode;
@property(nonatomic, assign) BOOL animateCells;

@end

@implementation DYYYSettingViewController

- (void)viewDidLoad {
    [super viewDidLoad];

    self.title = @"DYYY设置";
    self.viewMode = DYYYSettingViewModeDirectory;
    self.lastViewMode = DYYYSettingViewModeDirectory;
    self.animateCells = NO;
    self.isAgreementShown = NO;
    self.searchResults = @[];

    [self setupAppearance];
    [self setupBlurEffect];
    [self setupTableView];
    [self setupDefaultValues];
    [self setupSettingItems];
    [self setupSectionTitles];
    [self setupDirectoryHeader];
    [self setupDirectoryFooter];
    [self setupSubHeader];
    [self setupSubFooter];
    [self applyCurrentModeChrome];
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];

    if (!self.isAgreementShown) {
        [self checkFirstLaunch];
        self.isAgreementShown = YES;
    }
}

- (void)setupAppearance {
    self.view.backgroundColor = [UIColor clearColor];
    [self.navigationController.navigationBar setBackgroundImage:[[UIImage alloc] init] forBarMetrics:UIBarMetricsDefault];
    self.navigationController.navigationBar.shadowImage = [[UIImage alloc] init];
    self.navigationController.navigationBar.tintColor = DYYYInk;
    self.navigationController.navigationBar.prefersLargeTitles = NO;
}

- (void)setupBlurEffect {
    UIBlurEffect *blurEffect = [UIBlurEffect effectWithStyle:UIBlurEffectStyleLight];
    self.blurEffectView = [[UIVisualEffectView alloc] initWithEffect:blurEffect];
    self.blurEffectView.frame = self.view.bounds;
    self.blurEffectView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    [self.view insertSubview:self.blurEffectView atIndex:0];

    /* 柔和斜向渐变 + 两团低饱和弥散色晕（图 1 的浅色玻璃质感） */
    UIView *tintView = [[UIView alloc] initWithFrame:self.view.bounds];
    tintView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    tintView.backgroundColor = [UIColor clearColor];
    CAGradientLayer *base = [CAGradientLayer layer];
    base.frame = self.view.bounds;
    base.colors = @[
        (id)[UIColor colorWithRed:250/255.0 green:248/255.0 blue:252/255.0 alpha:0.90].CGColor,
        (id)[UIColor colorWithRed:244/255.0 green:246/255.0 blue:250/255.0 alpha:0.88].CGColor,
        (id)[UIColor colorWithRed:253/255.0 green:243/255.0 blue:236/255.0 alpha:0.90].CGColor
    ];
    base.startPoint = CGPointMake(0, 0);
    base.endPoint = CGPointMake(1, 1);
    [tintView.layer addSublayer:base];

    CAGradientLayer *warm = [CAGradientLayer layer];
    warm.type = kCAGradientLayerRadial;
    warm.frame = CGRectMake(-80, -120, 380, 380);
    warm.colors = @[
        (id)[UIColor colorWithRed:255/255.0 green:214/255.0 blue:180/255.0 alpha:0.34].CGColor,
        (id)[UIColor clearColor].CGColor
    ];
    [tintView.layer addSublayer:warm];

    CAGradientLayer *cool = [CAGradientLayer layer];
    cool.type = kCAGradientLayerRadial;
    cool.frame = CGRectMake(self.view.bounds.size.width - 240, self.view.bounds.size.height - 320, 420, 420);
    cool.colors = @[
        (id)[UIColor colorWithRed:186/255.0 green:216/255.0 blue:250/255.0 alpha:0.26].CGColor,
        (id)[UIColor clearColor].CGColor
    ];
    [tintView.layer addSublayer:cool];
    [self.view insertSubview:tintView aboveSubview:self.blurEffectView];
}

- (void)setupTableView {
    self.tableView = [[UITableView alloc] initWithFrame:self.view.bounds style:UITableViewStylePlain];
    self.tableView.delegate = self;
    self.tableView.dataSource = self;
    self.tableView.backgroundColor = [UIColor clearColor];
    self.tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    self.tableView.keyboardDismissMode = UIScrollViewKeyboardDismissModeOnDrag;
    self.tableView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    self.tableView.contentInset = UIEdgeInsetsMake(18, 0, 12, 0);
    [self.view addSubview:self.tableView];
}

- (void)setupDefaultValues {
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];

    // 如果快捷倍速数值未设置，设置默认值
    if (![defaults objectForKey:@"DYYYSpeedSettings"]) {
        [defaults setObject:@"1.0,1.25,1.5,2.0" forKey:@"DYYYSpeedSettings"];
    }

    // 如果按钮大小未设置，设置默认值
    if (![defaults objectForKey:@"DYYYSpeedButtonSize"]) {
        [defaults setFloat:32.0 forKey:@"DYYYSpeedButtonSize"];
    }

}

- (void)setupSettingItems {
    self.settingSections = @[
        @[
            [DYYYSettingItem itemWithTitle:@"视频背景颜色" key:@"DYYYVideoBGColor" type:DYYYSettingItemTypeTextField placeholder:@"十六进制"],
            [DYYYSettingItem itemWithTitle:@"启用弹幕改色" key:@"DYYYEnableDanmuColor" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"自定弹幕颜色" key:@"DYYYDanmuColor" type:DYYYSettingItemTypeTextField placeholder:@"十六进制"],
            [DYYYSettingItem itemWithTitle:@"设置默认倍速" key:@"DYYYDefaultSpeed" type:DYYYSettingItemTypePicker],
            [DYYYSettingItem itemWithTitle:@"设置长按倍速" key:@"DYYYLongPressSpeed" type:DYYYSettingItemTypePicker],
            [DYYYSettingItem itemWithTitle:@"上下控制倍速" key:@"DYYYEnableLongPressSpeedGesture" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"显示进度时长" key:@"DYYYShowScheduleDisplay" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"进度时长样式" key:@"DYYYScheduleStyle" type:DYYYSettingItemTypeTextField placeholder:@"默认"],
            [DYYYSettingItem itemWithTitle:@"进度纵轴位置" key:@"DYYYTimelineVerticalPosition" type:DYYYSettingItemTypeTextField placeholder:@"-12.5"],
            [DYYYSettingItem itemWithTitle:@"进度标签颜色" key:@"DYYYProgressLabelColor" type:DYYYSettingItemTypeTextField placeholder:@"十六进制"],
            [DYYYSettingItem itemWithTitle:@"隐藏视频进度" key:@"DYYYHideVideoProgress" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"启用自动播放" key:@"DYYYEnableAutoPlay" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"忽略投屏 VPN 检测" key:@"DYYYDisableCastVPNCheck" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"推荐过滤直播" key:@"DYYYSkipLive" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"推荐过滤热点" key:@"DYYYSkipHotSpot" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"推荐过滤低赞" key:@"DYYYFilterLowLikes" type:DYYYSettingItemTypeTextField placeholder:@"填0关闭"],
            [DYYYSettingItem itemWithTitle:@"推荐视频时限" key:@"DYYYFilterTimeLimit" type:DYYYSettingItemTypeTextField placeholder:@"填0关闭，单位为天"],
            [DYYYSettingItem itemWithTitle:@"全局HDR设置" key:@"DYYYHDRMode" type:DYYYSettingItemTypePicker],
            [DYYYSettingItem itemWithTitle:@"启用首页净化" key:@"DYYYEnablePure" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"启用首页全屏" key:@"DYYYEnableFullScreen" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"启用屏蔽广告" key:@"DYYYNoAds" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"屏蔽检测更新" key:@"DYYYNoUpdates" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"去青少年弹窗" key:@"DYYYHideTeenMode" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"评论区毛玻璃" key:@"DYYYEnableCommentBlur" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"评论面板高度" key:@"DYYYCommentPanelHeight" type:DYYYSettingItemTypePicker],
            [DYYYSettingItem itemWithTitle:@"通知玻璃效果" key:@"DYYYEnableNotificationTransparency" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"毛玻璃透明度" key:@"DYYYCommentBlurTransparent" type:DYYYSettingItemTypeTextField placeholder:@"0-1小数"],
            [DYYYSettingItem itemWithTitle:@"通知圆角半径" key:@"DYYYNotificationCornerRadius" type:DYYYSettingItemTypeTextField placeholder:@"默认12"],
            [DYYYSettingItem itemWithTitle:@"时间属地显示" key:@"DYYYEnableArea" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"国外解析账号" key:@"DYYYGeonamesUsername" type:DYYYSettingItemTypeTextField placeholder:@"需填写才能解析国外"],
            [DYYYSettingItem itemWithTitle:@"时间标签颜色" key:@"DYYYLabelColor" type:DYYYSettingItemTypeTextField placeholder:@"十六进制"],
            [DYYYSettingItem itemWithTitle:@"属地随机渐变" key:@"DYYYEnableRandomGradient" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"作品日期显示" key:@"DYYYShowPostDate" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏系统顶栏" key:@"DYYYHideStatusbar" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"关注二次确认" key:@"DYYYFollowTips" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"收藏二次确认" key:@"DYYYCollectTips" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"默认直播画质" key:@"DYYYLiveQuality" type:DYYYSettingItemTypePicker],
            [DYYYSettingItem itemWithTitle:@"提高视频画质" key:@"DYYYEnableVideoHighestQuality" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"禁用直播PCDN功能" key:@"DYYYDisableLivePCDN" type:DYYYSettingItemTypeSwitch]
        ],
        @[
            [DYYYSettingItem itemWithTitle:@"设置顶栏透明" key:@"DYYYTopBarTransparent" type:DYYYSettingItemTypeTextField placeholder:@"0-1小数"],
            [DYYYSettingItem itemWithTitle:@"设置全局透明" key:@"DYYYGlobalTransparency" type:DYYYSettingItemTypeTextField placeholder:@"0-1小数"],
            [DYYYSettingItem itemWithTitle:@"首页头像透明" key:@"DYYYAvatarViewTransparency" type:DYYYSettingItemTypeTextField placeholder:@"0-1小数"],
            [DYYYSettingItem itemWithTitle:@"右侧栏缩放度" key:@"DYYYElementScale" type:DYYYSettingItemTypeTextField placeholder:@"不填默认"],
            [DYYYSettingItem itemWithTitle:@"昵称文案缩放" key:@"DYYYNicknameScale" type:DYYYSettingItemTypeTextField placeholder:@"不填默认"],
            [DYYYSettingItem itemWithTitle:@"昵称下移距离" key:@"DYYYNicknameVerticalOffset" type:DYYYSettingItemTypeTextField placeholder:@"不填默认"],
            [DYYYSettingItem itemWithTitle:@"文案下移距离" key:@"DYYYDescriptionVerticalOffset" type:DYYYSettingItemTypeTextField placeholder:@"不填默认"],
            [DYYYSettingItem itemWithTitle:@"属地上移距离" key:@"DYYYIPLabelVerticalOffset" type:DYYYSettingItemTypeTextField placeholder:@"不填默认"],
            [DYYYSettingItem itemWithTitle:@"修改底栏高度" key:@"DYYYTabBarHeight" type:DYYYSettingItemTypeTextField placeholder:@"默认为空"],
            [DYYYSettingItem itemWithTitle:@"设置首页标题" key:@"DYYYIndexTitle" type:DYYYSettingItemTypeTextField placeholder:@"不填默认"],
            [DYYYSettingItem itemWithTitle:@"设置朋友标题" key:@"DYYYFriendsTitle" type:DYYYSettingItemTypeTextField placeholder:@"不填默认"],
            [DYYYSettingItem itemWithTitle:@"设置消息标题" key:@"DYYYMsgTitle" type:DYYYSettingItemTypeTextField placeholder:@"不填默认"],
            [DYYYSettingItem itemWithTitle:@"设置我的标题" key:@"DYYYSelfTitle" type:DYYYSettingItemTypeTextField placeholder:@"不填默认"]
        ],
        @[
            [DYYYSettingItem itemWithTitle:@"隐藏全屏观看" key:@"DYYYHideEntry" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏底栏商城" key:@"DYYYHideShopButton" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏双列箭头" key:@"DYYYHideDoubleColumnEntry" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏底栏消息" key:@"DYYYHideMessageButton" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏底栏朋友" key:@"DYYYHideFriendsButton" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏底栏我的" key:@"DYYYHideMyButton" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏底栏加号" key:@"DYYYHidePlusButton" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏底栏热榜" key:@"DYYYHideHotSearch" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏底栏评论" key:@"DYYYHideComment" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏底栏红点" key:@"DYYYHideBottomDot" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏底栏背景" key:@"DYYYHideBottomBg" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"精简平板底栏" key:@"DYYYHidePadTabBarElements" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏常用小程序" key:@"DYYYHideSidebarRecentApps" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏常访问的人" key:@"DYYYHideSidebarRecentUsers" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏侧栏红点" key:@"DYYYHideSidebarDot" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏发作品框" key:@"DYYYHidePostView" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏头像加号" key:@"DYYYHideLOTAnimationView" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"移除头像加号" key:@"DYYYHideFollowPromptView" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏点赞数值" key:@"DYYYHideLikeLabel" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏评论数值" key:@"DYYYHideCommentLabel" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏收藏数值" key:@"DYYYHideCollectLabel" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏分享数值" key:@"DYYYHideShareLabel" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏点赞按钮" key:@"DYYYHideLikeButton" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏评论按钮" key:@"DYYYHideCommentButton" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏收藏按钮" key:@"DYYYHideCollectButton" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏头像按钮" key:@"DYYYHideAvatarButton" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏音乐按钮" key:@"DYYYHideMusicButton" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏分享按钮" key:@"DYYYHideShareButton" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏视频定位" key:@"DYYYHideLocation" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏右上搜索" key:@"DYYYHideDiscover" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏相关搜索" key:@"DYYYHideInteractionSearch" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏弹出热搜" key:@"DYYYHideSearchBubble" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏搜索同款" key:@"DYYYHideSearchSame" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏长框搜索" key:@"DYYYHideSearchEntrance" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏进入直播" key:@"DYYYHideEnterLive" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏评论视图" key:@"DYYYHideCommentViews" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏通知提示" key:@"DYYYHidePushBanner" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏消息顶栏红包" key:@"DYYYHideMessageTabRedPacket" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏头像列表" key:@"DYYYHideAvatarList" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏头像气泡" key:@"DYYYHideAvatarBubble" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏左侧边栏" key:@"DYYYHideLeftSideBar" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏吃喝玩乐" key:@"DYYYHideNearbyCapsuleView" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏弹幕按钮" key:@"DYYYHideDanmuButton" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏取消静音" key:@"DYYYHideCancelMute" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏去汽水听" key:@"DYYYHideQuqishuiting" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏共创头像" key:@"DYYYHideGongChuang" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏热点提示" key:@"DYYYHideHotspot" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏推荐提示" key:@"DYYYHideRecommendTips" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏分享提示" key:@"DYYYHideShareContentView" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏作者声明" key:@"DYYYHideAntiAddictedNotice" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏底部相关" key:@"DYYYHideBottomRelated" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏视频锚点" key:@"DYYYHideFeedAnchorContainer" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏挑战贴纸" key:@"DYYYHideChallengeStickers" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏图文标签" key:@"DYYYHideEditTags" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏校园提示" key:@"DYYYHideTemplateTags" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏作者店铺" key:@"DYYYHideHisShop" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏顶栏横线" key:@"DYYYHideTopBarLine" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏视频合集" key:@"DYYYHideTemplateVideo" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏短剧合集" key:@"DYYYHideTemplatePlaylet" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏动图标签" key:@"DYYYHideLiveGIF" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏笔记标签" key:@"DYYYHideItemTag" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏底部话题" key:@"DYYYHideTemplateGroup" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏相机定位" key:@"DYYYHideCameraLocation" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏视频滑条" key:@"DYYYHideStoryProgressSlide" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏图片滑条" key:@"DYYYHideDotsIndicator" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏分享私信" key:@"DYYYHidePrivateMessages" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏昵称右侧" key:@"DYYYHideRightLabel" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏群聊商店" key:@"DYYYHideGroupShop" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏直播胶囊" key:@"DYYYHideLiveCapsuleView" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏关注顶端" key:@"DYYYHideLiveView" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏关注直播" key:@"DYYYHideConcernCapsuleView" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏同城顶端" key:@"DYYYHideMenuView" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏群直播中" key:@"DYYYHideGroupLiveIndicator" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏聊天底栏" key:@"DYYYHideGroupInputActionBar" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏添加朋友" key:@"DYYYHideButton" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏日常按钮" key:@"DYYYHideFamiliar" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏直播广场" key:@"DYYYHideLivePlayground" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏礼物展馆" key:@"DYYYHideGiftPavilion" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏顶栏红点" key:@"DYYYHideTopBarBadge" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏退出清屏" key:@"DYYYHideLiveRoomClear" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏投屏按钮" key:@"DYYYHideLiveRoomMirroring" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏直播发现" key:@"DYYYHideLiveDiscovery" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏直播点歌" key:@"DYYYHideKTVSongIndicator" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏流量提醒" key:@"DYYYHideCellularAlert" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏红包悬浮" key:@"DYYYHidePendantGroup" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏章节进度" key:@"DYYYHideChapterProgress" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏键盘AI" key:@"DYYYHideKeyboardAI" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏上次看到" key:@"DYYYHidePopover" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏展开渐变" key:@"DYYYHideGradient" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏关闭按钮" key:@"DYYYHideLiveRoomClose" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏横屏按钮" key:@"DYYYHideLiveRoomFullscreen" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏返回按钮" key:@"DYYYHideBack" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏商品信息" key:@"DYYYHideLiveGoodsMsg" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏点赞动画" key:@"DYYYHideLiveLikeAnimation" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏输入扫码" key:@"DYYYHideScancode" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏私信回复" key:@"DYYYHideReply" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏暂停相关" key:@"DYYYHidePauseVideoRelatedWord" type:DYYYSettingItemTypeSwitch]
        ],
        @[
            [DYYYSettingItem itemWithTitle:@"移除推荐" key:@"DYYYHideHotContainer" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"移除关注" key:@"DYYYHideFollow" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"移除精选" key:@"DYYYHideMediumVideo" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"移除商城" key:@"DYYYHideMall" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"移除朋友" key:@"DYYYHideFriend" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"移除同城" key:@"DYYYHideNearby" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"移除团购" key:@"DYYYHideGroupon" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"移除直播" key:@"DYYYHideTabLive" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"移除热点" key:@"DYYYHidePadHot" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"移除经验" key:@"DYYYHideHangout" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"移除短剧" key:@"DYYYHidePlaylet" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"移除看剧" key:@"DYYYHideCinema" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"移除少儿" key:@"DYYYHideKidsV2" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"移除游戏" key:@"DYYYHideGame" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"移除长视频" key:@"DYYYHideMediumVideo" type:DYYYSettingItemTypeSwitch]
        ],
        @[
            [DYYYSettingItem itemWithTitle:@"精简长按面板" key:@"DYYYSimplifyLongPressPanel" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏面板项目" key:@"DYYYHidePanelItems" type:DYYYSettingItemTypeTextField placeholder:@"逗号分隔按钮名"],
            [DYYYSettingItem itemWithTitle:@"隐藏评论分享" key:@"DYYYHideCommentShareToFriends" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏评论复制" key:@"DYYYHideCommentLongPressCopy" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏评论保存" key:@"DYYYHideCommentLongPressSaveImage" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏评论举报" key:@"DYYYHideCommentLongPressReport" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏评论搜索" key:@"DYYYHideCommentLongPressSearch" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏评论转发日常" key:@"DYYYHideCommentLongPressDaily" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏评论视频回复" key:@"DYYYHideCommentLongPressVideoReply" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"隐藏评论识别图片" key:@"DYYYHideCommentLongPressPictureSearch" type:DYYYSettingItemTypeSwitch]
        ],
        @[
            [DYYYSettingItem itemWithTitle:@"启用新版长按面板" key:@"DYYYEnableModernPanel" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"长按面板玻璃效果" key:@"DYYYLongPressPanelBlur" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"长按面板深色模式" key:@"DYYYLongPressPanelDark" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"保存面板玻璃效果" key:@"DYYYEnableSheetBlur" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"面板毛玻璃透明度" key:@"DYYYSheetBlurTransparent" type:DYYYSettingItemTypeTextField placeholder:@"0-1小数"],
            [DYYYSettingItem itemWithTitle:@"长按面板保存视频" key:@"DYYYLongPressSaveVideo" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"长按面板保存封面" key:@"DYYYLongPressSaveCover" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"长按面板保存音频" key:@"DYYYLongPressSaveAudio" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"长按面板保存图片" key:@"DYYYLongPressSaveCurrentImage" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"长按保存所有图片" key:@"DYYYLongPressSaveAllImages" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"长按面板生成视频" key:@"DYYYLongPressCreateVideo" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"长按面板复制文案" key:@"DYYYLongPressCopyText" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"长按面板复制链接" key:@"DYYYLongPressCopyLink" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"长按面板接口解析" key:@"DYYYLongPressApiDownload" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"长按面板定时关闭" key:@"DYYYLongPressTimerClose" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"长按面板过滤文案" key:@"DYYYLongPressFilterTitle" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"长按面板过滤作者" key:@"DYYYLongPressFilterUser" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"双击面板保存视频" key:@"DYYYDoubleTapDownload" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"双击面板保存音频" key:@"DYYYDoubleTapDownloadAudio" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"双击面板接口解析" key:@"DYYYDoubleInterfaceDownload" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"双击面板制作视频" key:@"DYYYDoubleCreateVideo" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"双击面板复制文案" key:@"DYYYDoubleTapCopyDesc" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"双击面板打开评论" key:@"DYYYDoubleTapComment" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"双击面板点赞视频" key:@"DYYYDoubleTapLike" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"双击面板分享视频" key:@"DYYYDoubleTapshowSharePanel" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"双击面板长按面板" key:@"DYYYDoubleTapshowDislikeOnVideo" type:DYYYSettingItemTypeSwitch]
        ],
        @[
            [DYYYSettingItem itemWithTitle:@"启用双击打开评论" key:@"DYYYEnableDoubleOpenComment" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"启用双击打开菜单" key:@"DYYYEnableDoubleTapMenu" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"启用自动勾选原图" key:@"DYYYAutoSelectOriginalPhoto" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"资料默认进入作品" key:@"DYYYDefaultEnterWorks" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"禁用自动进入直播" key:@"DYYYDisableAutoEnterLive" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"左侧边栏快捷入口" key:@"DYYYEntrance" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"接口解析保存媒体" key:@"DYYYInterfaceDownload" type:DYYYSettingItemTypeTextField placeholder:@"不填关闭"],
            [DYYYSettingItem itemWithTitle:@"接口显示清晰选项" key:@"DYYYShowAllVideoQuality" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"移除评论实况水印" key:@"DYYYCommentLivePhotoNotWaterMark" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"移除评论图片水印" key:@"DYYYCommentNotWaterMark" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"禁用点击首页刷新" key:@"DYYYDisableHomeRefresh" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"禁用双击视频点赞" key:@"DYYYDisableDoubleTapLike" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"启用保存他人头像" key:@"DYYYEnableSaveAvatar" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"保存评论区表情包" key:@"DYYYForceDownloadEmotion" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"保存预览页表情包" key:@"DYYYForceDownloadPreviewEmotion" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"保存聊天页表情包" key:@"DYYYForceDownloadIMEmotion" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"长按评论复制评论" key:@"DYYYCommentCopyText" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"长按简介复制简介" key:@"DYYYBioCopyText" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"长按文案复制文案" key:@"DYYYLongPressCopyTextEnabled" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"下载完成震动反馈" key:@"DYYYHapticFeedbackEnabled" type:DYYYSettingItemTypeSwitch]
        ],
        @[
            [DYYYSettingItem itemWithTitle:@"启用快捷倍速按钮" key:@"DYYYEnableFloatSpeedButton" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"快捷倍速数值设置" key:@"DYYYSpeedSettings" type:DYYYSettingItemTypeTextField placeholder:@"逗号分隔"],
            [DYYYSettingItem itemWithTitle:@"自动恢复默认倍速" key:@"DYYYAutoRestoreSpeed" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"倍速按钮显示后缀" key:@"DYYYSpeedButtonShowX" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"快捷倍速按钮大小" key:@"DYYYSpeedButtonSize" type:DYYYSettingItemTypeTextField placeholder:@"默认32"],
            [DYYYSettingItem itemWithTitle:@"启用一键清屏按钮" key:@"DYYYEnableFloatClearButton" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"快捷清屏按钮大小" key:@"DYYYEnableFloatClearButtonSize" type:DYYYSettingItemTypeTextField placeholder:@"默认40"],
            [DYYYSettingItem itemWithTitle:@"清屏隐藏弹幕" key:@"DYYYHideDanmaku" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"清屏移除时间进度" key:@"DYYYRemoveTimeProgress" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"清屏隐藏时间进度" key:@"DYYYHideTimeProgress" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"清屏隐藏滑条" key:@"DYYYHideSlider" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"清屏隐藏底栏" key:@"DYYYHideTabBar" type:DYYYSettingItemTypeSwitch],
            [DYYYSettingItem itemWithTitle:@"清屏隐藏倍速" key:@"DYYYHideSpeed" type:DYYYSettingItemTypeSwitch]
        ]
    ];
}

- (void)setupSectionTitles {
    self.sectionTitles = [@[ @"基本设置", @"界面设置", @"隐藏设置", @"顶栏移除", @"隐藏面板", @"面板设置", @"功能设置", @"悬浮按钮" ] mutableCopy];
}


#pragma mark - Helper Methods

- (NSArray *)optionsForKey:(NSString *)key {
    if ([key isEqualToString:@"DYYYDefaultSpeed"] || [key isEqualToString:@"DYYYLongPressSpeed"]) {
        // 倍速选项
        return @[ @0.75, @1.0, @1.25, @1.5, @2.0, @2.5, @3.0 ];
    } else if ([key isEqualToString:@"DYYYLiveQuality"]) {
        // 直播清晰度选项
        return @[ @"蓝光帧彩", @"蓝光", @"超清", @"高清", @"标清", @"自动" ];
    } else if ([key isEqualToString:@"DYYYHDRMode"]) {
        // b16 HDR 三态
        return @[ @"关闭", @"全局屏蔽HDR效果", @"全局过滤HDR作品" ];
    } else if ([key isEqualToString:@"DYYYCommentPanelHeight"]) {
        // b31 评论面板高度档位（默认 = 宿主原高度）
        return @[ @"默认", @"50%", @"60%", @"70%", @"80%", @"90%" ];
    }
    return @[];
}

- (NSString *)displayValueForKey:(NSString *)key value:(id)value {
    if ([key isEqualToString:@"DYYYDefaultSpeed"] || [key isEqualToString:@"DYYYLongPressSpeed"]) {
        // 倍速显示格式
        float speedValue = [value floatValue];
        return [NSString stringWithFormat:@"%.2f", speedValue];
    } else if ([key isEqualToString:@"DYYYLiveQuality"]) {
        // 直播清晰度直接显示
        return value ?: @"自动";
    } else if ([key isEqualToString:@"DYYYHDRMode"]) {
        return value ?: @"关闭";
    } else if ([key isEqualToString:@"DYYYCommentPanelHeight"]) {
        return value ?: @"默认";
    }
    return [NSString stringWithFormat:@"%@", value];
}

- (id)defaultValueForKey:(NSString *)key {
    if ([key isEqualToString:@"DYYYDefaultSpeed"] || [key isEqualToString:@"DYYYLongPressSpeed"]) {
        return @1.0;
    } else if ([key isEqualToString:@"DYYYLiveQuality"]) {
        return @"自动";
    } else if ([key isEqualToString:@"DYYYHDRMode"]) {
        return @"关闭";
    } else if ([key isEqualToString:@"DYYYCommentPanelHeight"]) {
        return @"默认";
    }
    return nil;
}

#ifndef DYYY_RELEASE_BUILD
- (void)selfTestTapped {
    [DYYYSelfTest presentFromViewController:self];
}
#endif

#pragma mark - First Launch Agreement

- (void)checkFirstLaunch {
    BOOL hasAgreed = [[NSUserDefaults standardUserDefaults] boolForKey:@"DYYYUserAgreementAccepted"];

    if (!hasAgreed) {
        dispatch_async(dispatch_get_main_queue(), ^{
          [self showAgreementAlert];
        });
    }
}

- (void)showAgreementAlert {
    UIAlertController *alertController =
        [UIAlertController alertControllerWithTitle:@"用户协议"
                                            message:@"本插件为开源项目\n仅供学习交流用途\n如有侵权请联系, GitHub 仓库：huami1314/DYYY\n请遵守当地法律法规, "
                                                    @"逆向工程仅为学习目的\n盗用源码进行商业用途/发布但未标记开源项目必究\n详情请参阅项目内 MIT 许可证\n\n请输入\"我已阅读并同意继续使用\"以继续使用"
                                     preferredStyle:UIAlertControllerStyleAlert];

    [alertController addTextFieldWithConfigurationHandler:^(UITextField *_Nonnull textField) {
      textField.clearButtonMode = UITextFieldViewModeWhileEditing;
    }];

    UIAlertAction *confirmAction = [UIAlertAction actionWithTitle:@"确认"
                                                            style:UIAlertActionStyleDefault
                                                          handler:^(UIAlertAction *_Nonnull action) {
                                                            UITextField *textField = alertController.textFields.firstObject;
                                                            NSString *inputText = textField.text;

                                                            if ([inputText isEqualToString:@"我已阅读并同意继续使用"]) {
                                                                [[NSUserDefaults standardUserDefaults] setBool:YES forKey:@"DYYYUserAgreementAccepted"];
                                                            } else {
                                                                UIAlertController *errorAlert = [UIAlertController alertControllerWithTitle:@"输入错误"
                                                                                                                                    message:@"请正确输入"
                                                                                                                             preferredStyle:UIAlertControllerStyleAlert];

                                                                UIAlertAction *okAction = [UIAlertAction actionWithTitle:@"确定"
                                                                                                                   style:UIAlertActionStyleDefault
                                                                                                                 handler:^(UIAlertAction *_Nonnull action) {
                                                                                                                   [self showAgreementAlert];
                                                                                                                 }];

                                                                [errorAlert addAction:okAction];
                                                                [self presentViewController:errorAlert animated:YES completion:nil];
                                                            }
                                                          }];

    UIAlertAction *exitAction = [UIAlertAction actionWithTitle:@"退出"
                                                         style:UIAlertActionStyleDestructive
                                                       handler:^(UIAlertAction *_Nonnull action) {
                                                         exit(0);
                                                       }];

    [alertController addAction:confirmAction];
    [alertController addAction:exitAction];

    [self presentViewController:alertController animated:YES completion:nil];
}


#pragma mark - b41 视觉布局（图 1 XUU² 卡片风格）

- (NSArray *)sectionSymbols {
    return @[@"gearshape.2", @"rectangle.on.rectangle", @"eye.slash", @"minus.circle",
             @"rectangle.badge.xmark", @"slider.horizontal.3", @"sparkles", @"circle.circle"];
}

- (NSString *)symbolForItem:(DYYYSettingItem *)item section:(NSInteger)section {
    NSString *t = item.title ?: @"";
    NSArray<NSArray<NSString *> *> *rules = @[
        @[@"毛玻璃", @"circle.lefthalf.filled"],
        @[@"玻璃", @"circle.lefthalf.filled"],
        @[@"透明", @"circle.lefthalf.filled"],
        @[@"圆角", @"square.dashed"],
        @[@"颜色", @"paintbrush"],
        @[@"HDR", @"sparkles"],
        @[@"AI", @"sparkles"],
        @[@"复制", @"doc.on.doc"],
        @[@"保存", @"square.and.arrow.down"],
        @[@"下载", @"arrow.down.to.line"],
        @[@"举报", @"flag"],
        @[@"转发", @"square.and.arrow.up"],
        @[@"回复", @"arrowshape.turn.up.left"],
        @[@"识别图片", @"photo"],
        @[@"扫码", @"barcode.viewfinder"],
        @[@"刷新", @"arrow.clockwise"],
        @[@"勾选", @"checkmark.circle"],
        @[@"震动", @"waveform"],
        @[@"弹幕", @"bubble.left.and.bubble.right"],
        @[@"倍速", @"speedometer"],
        @[@"时长", @"clock"],
        @[@"时限", @"clock"],
        @[@"时间", @"clock"],
        @[@"进度", @"slider.horizontal.3"],
        @[@"滑条", @"slider.horizontal.3"],
        @[@"投屏", @"airplayvideo"],
        @[@"VPN", @"lock.shield"],
        @[@"广告", @"hand.raised"],
        @[@"更新", @"arrow.down.circle"],
        @[@"青少年", @"shield.lefthalf.filled"],
        @[@"净化", @"sparkles"],
        @[@"全屏", @"rectangle.expand.vertical"],
        @[@"横屏", @"rectangle.expand.vertical"],
        @[@"清屏", @"eye.slash"],
        @[@"通知", @"bell"],
        @[@"消息", @"envelope"],
        @[@"私信", @"envelope"],
        @[@"属地", @"mappin.and.ellipse"],
        @[@"定位", @"mappin.and.ellipse"],
        @[@"日期", @"calendar"],
        @[@"热点", @"flame"],
        @[@"热榜", @"flame"],
        @[@"低赞", @"hand.thumbsup"],
        @[@"点赞", @"hand.thumbsup"],
        @[@"收藏", @"bookmark"],
        @[@"分享", @"square.and.arrow.up"],
        @[@"关注", @"person.badge.plus"],
        @[@"头像", @"person.crop.circle"],
        @[@"昵称", @"person"],
        @[@"搜索", @"magnifyingglass"],
        @[@"静音", @"speaker.slash"],
        @[@"音乐", @"music.note"],
        @[@"点歌", @"music.note"],
        @[@"礼物", @"gift"],
        @[@"红包", @"gift"],
        @[@"商城", @"cart"],
        @[@"商品", @"cart"],
        @[@"店铺", @"cart"],
        @[@"表情包", @"photo"],
        @[@"图片", @"photo"],
        @[@"封面", @"photo"],
        @[@"音频", @"waveform"],
        @[@"链接", @"link"],
        @[@"文案", @"textformat"],
        @[@"标题", @"textformat"],
        @[@"画质", @"tv"],
        @[@"直播", @"tv"],
        @[@"作品", @"video"],
        @[@"视频", @"video"],
        @[@"朋友", @"person.2"],
        @[@"我的", @"person"],
        @[@"加号", @"plus.circle"],
        @[@"红点", @"bell.badge"],
        @[@"流量", @"antenna.radiowaves.left.and.right"],
        @[@"返回", @"arrow.left"],
        @[@"关闭", @"xmark.circle"],
        @[@"侧栏", @"sidebar.left"],
        @[@"顶栏", @"rectangle.split.3x1"],
        @[@"底栏", @"rectangle.split.3x1"],
        @[@"缩放", @"arrow.up.and.down"],
        @[@"下移", @"arrow.down"],
        @[@"上移", @"arrow.up"],
        @[@"高度", @"ruler"],
        @[@"大小", @"ruler"],
        @[@"半径", @"ruler"],
        @[@"距离", @"ruler"],
        @[@"面板", @"square.grid.2x2"],
        @[@"双击", @"hand.point.up.left"],
        @[@"长按", @"hand.point.up.left"],
        @[@"按钮", @"circle.circle"],
        @[@"评论", @"bubble.left.and.bubble.right"],
        @[@"过滤", @"line.3.horizontal.decrease.circle"],
        @[@"推荐", @"line.3.horizontal.decrease.circle"],
        @[@"播放", @"play.circle"],
        @[@"隐藏", @"eye.slash"],
        @[@"移除", @"minus.circle"],
        @[@"禁用", @"minus.circle"],
        @[@"启用", @"checkmark.circle"],
        @[@"恢复", @"arrow.counterclockwise"],
        @[@"设置", @"gearshape.2"],
    ];
    for (NSArray<NSString *> *r in rules) {
        if ([t containsString:r[0]]) {
            return r[1];
        }
    }
    NSArray *fallback = [self sectionSymbols];
    return section < (NSInteger)fallback.count ? fallback[section] : @"gearshape.2";
}

- (NSString *)titleForSection:(NSInteger)section {
    return section < (NSInteger)self.sectionTitles.count ? self.sectionTitles[section] : @"";
}

- (NSInteger)enabledSwitchCount {
    NSInteger count = 0;
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    for (NSArray<DYYYSettingItem *> *section in self.settingSections) {
        for (DYYYSettingItem *item in section) {
            if (item.type == DYYYSettingItemTypeSwitch && [defaults boolForKey:item.key]) {
                count++;
            }
        }
    }
    return count;
}

- (NSInteger)totalItemCount {
    NSInteger count = 0;
    for (NSArray<DYYYSettingItem *> *section in self.settingSections) {
        count += section.count;
    }
    return count;
}

- (void)setupDirectoryHeader {
    CGFloat w = self.view.bounds.size.width;
    CGFloat headerH = 96;
    UIView *header = [[UIView alloc] initWithFrame:CGRectMake(0, 0, w, headerH)];
    header.backgroundColor = [UIColor clearColor];
    header.autoresizingMask = UIViewAutoresizingFlexibleWidth;

    /* b44：仅保留统计小字；两个关闭按钮缩至 13pt，与 12pt 字体相当，保持 32pt 点击区 */
    UILabel *infoLabel = [[UILabel alloc] initWithFrame:CGRectMake(16, 12, MAX(80, w - 16 - 62), 28)];
    infoLabel.text = [NSString stringWithFormat:@"%ld 项设置 · %ld 项已开启",
                      (long)[self totalItemCount], (long)[self enabledSwitchCount]];
    infoLabel.accessibilityLabel = @"DYYY 设 置";
    infoLabel.font = [UIFont systemFontOfSize:12 weight:UIFontWeightMedium];
    infoLabel.textColor = DYYYGold;
    infoLabel.adjustsFontSizeToFitWidth = YES;
    infoLabel.minimumScaleFactor = 0.75;
    infoLabel.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    [header addSubview:infoLabel];

    UIImageSymbolConfiguration *btnSymbolConfig = [UIImageSymbolConfiguration configurationWithPointSize:13 weight:UIImageSymbolWeightMedium];
    UIButton *powerButton = [UIButton buttonWithType:UIButtonTypeSystem];
    powerButton.frame = CGRectMake(w - 54, 10, 32, 32);
    [powerButton setPreferredSymbolConfiguration:btnSymbolConfig forImageInState:UIControlStateNormal];
    [powerButton setImage:[UIImage systemImageNamed:@"power"] forState:UIControlStateNormal];
    powerButton.tintColor = [UIColor systemRedColor];
    [powerButton addTarget:self action:@selector(powerTapped) forControlEvents:UIControlEventTouchUpInside];
    powerButton.autoresizingMask = UIViewAutoresizingFlexibleLeftMargin;
    [header addSubview:powerButton];

    UIButton *closeButton = [UIButton buttonWithType:UIButtonTypeSystem];
    closeButton.frame = CGRectMake(w - 28, 10, 32, 32);
    [closeButton setPreferredSymbolConfiguration:btnSymbolConfig forImageInState:UIControlStateNormal];
    [closeButton setImage:[UIImage systemImageNamed:@"xmark"] forState:UIControlStateNormal];
    closeButton.tintColor = DYYYGoldLight;
    [closeButton addTarget:self action:@selector(closeTapped) forControlEvents:UIControlEventTouchUpInside];
    closeButton.autoresizingMask = UIViewAutoresizingFlexibleLeftMargin;
    [header addSubview:closeButton];

    UIView *searchBox = [[UIView alloc] initWithFrame:CGRectMake(16, 48, w - 32, 44)];
    searchBox.backgroundColor = [UIColor colorWithRed:225/255.0 green:226/255.0 blue:232/255.0 alpha:0.72];
    searchBox.layer.cornerRadius = 12;
    searchBox.layer.masksToBounds = YES;
    searchBox.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    UIImageView *mag = [[UIImageView alloc] initWithFrame:CGRectMake(14, 13, 18, 18)];
    mag.image = [UIImage systemImageNamed:@"magnifyingglass"];
    mag.tintColor = DYYYGoldLight;
    [searchBox addSubview:mag];

    self.searchField = [[UITextField alloc] initWithFrame:CGRectMake(42, 0, searchBox.bounds.size.width - 56, 44)];
    self.searchField.placeholder = @"搜索设置";
    self.searchField.font = [UIFont systemFontOfSize:15];
    self.searchField.textColor = DYYYInk;
    self.searchField.returnKeyType = UIReturnKeySearch;
    self.searchField.clearButtonMode = UITextFieldViewModeWhileEditing;
    self.searchField.delegate = self;
    [self.searchField addTarget:self action:@selector(searchTextChanged:) forControlEvents:UIControlEventEditingChanged];
    [searchBox addSubview:self.searchField];
    [header addSubview:searchBox];

    self.directoryHeader = header;
}

- (void)setupDirectoryFooter {
    CGFloat w = self.view.bounds.size.width;
    UIView *footer = [[UIView alloc] initWithFrame:CGRectMake(0, 0, w, 132)];
    footer.backgroundColor = [UIColor clearColor];
    footer.autoresizingMask = UIViewAutoresizingFlexibleWidth;

    NSArray<NSString *> *titles = @[@"关于作者", @"一键自检", @"基于 DYYY"];
    NSArray<NSString *> *symbols = @[@"person.circle", @"checkmark.seal", @"curlybraces"];
    CGFloat gap = 12;
    CGFloat bw = (w - 32 - gap * 2) / 3;
    for (NSInteger i = 0; i < 3; i++) {
        UIButton *btn = [UIButton buttonWithType:UIButtonTypeCustom];
        btn.frame = CGRectMake(16 + i * (bw + gap), 12, bw, 62);
        btn.backgroundColor = [UIColor colorWithWhite:1.0 alpha:0.62];
        btn.layer.cornerRadius = 12;
        btn.layer.masksToBounds = YES;
        UIImageView *sym = [[UIImageView alloc] initWithFrame:CGRectMake(bw / 2 - 11, 9, 22, 22)];
        sym.image = [UIImage systemImageNamed:symbols[i]];
        sym.tintColor = [UIColor systemBlueColor];
        [btn addSubview:sym];
        UILabel *lbl = [[UILabel alloc] initWithFrame:CGRectMake(0, 36, bw, 18)];
        lbl.text = titles[i];
        lbl.textAlignment = NSTextAlignmentCenter;
        lbl.font = [UIFont systemFontOfSize:12];
        lbl.textColor = DYYYGold;
        [btn addSubview:lbl];
        btn.tag = 900 + i;
        [btn addTarget:self action:@selector(footerActionTapped:) forControlEvents:UIControlEventTouchUpInside];
        [footer addSubview:btn];
    }

    UILabel *devLabel = [[UILabel alloc] initWithFrame:CGRectMake(0, 84, w, 18)];
    devLabel.text = @"Developer By @huamidev";
    devLabel.textAlignment = NSTextAlignmentCenter;
    devLabel.font = [UIFont systemFontOfSize:11];
    devLabel.textColor = DYYYGoldLight;
    [footer addSubview:devLabel];

    UILabel *verLabel = [[UILabel alloc] initWithFrame:CGRectMake(0, 104, w, 18)];
    verLabel.text = [NSString stringWithFormat:@"Version: %@ (20261224)", DYYY_VERSION];
    verLabel.textAlignment = NSTextAlignmentCenter;
    verLabel.font = [UIFont systemFontOfSize:11];
    verLabel.textColor = DYYYGoldLight;
    [footer addSubview:verLabel];

    self.directoryFooter = footer;
}

- (void)setupSubHeader {
    CGFloat w = self.view.bounds.size.width;
    UIView *header = [[UIView alloc] initWithFrame:CGRectMake(0, 0, w, 56)];
    header.backgroundColor = [UIColor clearColor];
    header.autoresizingMask = UIViewAutoresizingFlexibleWidth;

    UIButton *back = [UIButton buttonWithType:UIButtonTypeSystem];
    back.frame = CGRectMake(12, 8, 84, 36);
    [back setImage:[UIImage systemImageNamed:@"chevron.left"] forState:UIControlStateNormal];
    [back setTitle:@"返回" forState:UIControlStateNormal];
    back.titleLabel.font = [UIFont systemFontOfSize:15 weight:UIFontWeightMedium];
    back.tintColor = DYYYAccent;
    [back addTarget:self action:@selector(backToDirectoryTapped) forControlEvents:UIControlEventTouchUpInside];
    [header addSubview:back];

    UILabel *title = [[UILabel alloc] initWithFrame:CGRectMake(104, 8, w - 120, 36)];
    title.textAlignment = NSTextAlignmentRight;
    title.font = [UIFont systemFontOfSize:17 weight:UIFontWeightSemibold];
    title.textColor = DYYYInk;
    title.tag = 801;
    [header addSubview:title];

    UIView *line = [[UIView alloc] initWithFrame:CGRectMake(16, 55, w - 32, 0.5)];
    line.backgroundColor = DYYYGoldDim;
    [header addSubview:line];

    self.subHeader = header;
}

- (void)setupSubFooter {
    CGFloat w = self.view.bounds.size.width;
    UIView *footer = [[UIView alloc] initWithFrame:CGRectMake(0, 0, w, 74)];
    footer.backgroundColor = [UIColor clearColor];
    footer.autoresizingMask = UIViewAutoresizingFlexibleWidth;

    UILabel *verLabel = [[UILabel alloc] initWithFrame:CGRectMake(0, 8, w, 18)];
    verLabel.text = [NSString stringWithFormat:@"Version: %@ (20261224)", DYYY_VERSION];
    verLabel.textAlignment = NSTextAlignmentCenter;
    verLabel.font = [UIFont systemFontOfSize:11];
    verLabel.textColor = DYYYGoldLight;
    [footer addSubview:verLabel];

#ifndef DYYY_RELEASE_BUILD
    UIButton *selfTestButton = [UIButton buttonWithType:UIButtonTypeSystem];
    selfTestButton.frame = CGRectMake((w - 128) / 2, 32, 128, 32);
    [selfTestButton setTitle:@"一键自检" forState:UIControlStateNormal];
    [selfTestButton setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    selfTestButton.titleLabel.font = [UIFont systemFontOfSize:13 weight:UIFontWeightMedium];
    selfTestButton.backgroundColor = DYYYAccent;
    selfTestButton.layer.cornerRadius = 16;
    selfTestButton.clipsToBounds = YES;
    [selfTestButton addTarget:self action:@selector(selfTestTapped) forControlEvents:UIControlEventTouchUpInside];
    [footer addSubview:selfTestButton];
#endif

    self.subFooter = footer;
}

- (void)addTitleGradientAnimation {
    /* b41：标题已改为图 1 卡片式徽标头，此处保留方法以兼容既有调用 */
}

- (void)applyCurrentModeChrome {
    DYYYSettingViewMode prev = self.lastViewMode;
    BOOL directory = (self.viewMode == DYYYSettingViewModeDirectory);
    BOOL enteringGroup = (prev == DYYYSettingViewModeDirectory && self.viewMode == DYYYSettingViewModeGroup);
    BOOL leavingGroup = (prev != DYYYSettingViewModeDirectory && directory);
    BOOL modeChanged = (prev != self.viewMode);

    if (modeChanged) {
        CATransition *transition = [CATransition animation];
        if (enteringGroup || leavingGroup) {
            transition.type = kCATransitionPush;
            transition.subtype = enteringGroup ? kCATransitionFromRight : kCATransitionFromLeft;
            transition.duration = 0.26;
            self.animateCells = YES;
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                self.animateCells = NO;
            });
        } else {
            transition.type = kCATransitionFade;
            transition.duration = 0.18;
        }
        transition.timingFunction = [CAMediaTimingFunction functionWithName:kCAMediaTimingFunctionEaseOut];
        [self.tableView.layer addAnimation:transition forKey:@"dyyyModeTransition"];
    }

    self.tableView.tableHeaderView = directory ? self.directoryHeader : self.subHeader;
    self.tableView.tableFooterView = directory ? self.directoryFooter : self.subFooter;

    UILabel *subTitle = [self.subHeader viewWithTag:801];
    if (self.viewMode == DYYYSettingViewModeGroup) {
        subTitle.text = [self titleForSection:self.activeGroupIndex];
    } else if (self.viewMode == DYYYSettingViewModeSearch) {
        subTitle.text = @"搜索结果";
    }
    [self.tableView reloadData];
    [self.tableView setContentOffset:CGPointZero animated:NO];
    self.lastViewMode = self.viewMode;
}

- (NSIndexPath *)realIndexPathForDisplayIndexPath:(NSIndexPath *)indexPath {
    if (self.viewMode == DYYYSettingViewModeGroup) {
        return [NSIndexPath indexPathForRow:indexPath.row inSection:self.activeGroupIndex];
    }
    if (self.viewMode == DYYYSettingViewModeSearch) {
        return indexPath.row < (NSInteger)self.searchResults.count ? self.searchResults[indexPath.row] : nil;
    }
    return nil;
}

- (void)switchToggled:(UISwitch *)sender {
    NSIndexPath *indexPath = [NSIndexPath indexPathForRow:sender.tag % 1000 inSection:sender.tag / 1000];
    DYYYSettingItem *item = self.settingSections[indexPath.section][indexPath.row];
    [[NSUserDefaults standardUserDefaults] setBool:sender.isOn forKey:item.key];
}

- (void)textFieldDidChange:(UITextField *)textField {
    NSIndexPath *indexPath = [NSIndexPath indexPathForRow:textField.tag % 1000 inSection:textField.tag / 1000];
    DYYYSettingItem *item = self.settingSections[indexPath.section][indexPath.row];
    [[NSUserDefaults standardUserDefaults] setObject:textField.text forKey:item.key];
}


#pragma mark - b41 交互动作

- (void)closeTapped {
    [self dismissViewControllerAnimated:YES completion:nil];
}

- (void)powerTapped {
#ifndef DYYY_RELEASE_BUILD
    [DYYYSelfTest presentFromViewController:self];
#else
    [self closeTapped];
#endif
}

- (void)footerActionTapped:(UIButton *)sender {
    if (sender.tag == 900) {
        UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"关于作者"
                                                                    message:@"DYYY 基于 huami1314/DYYY 开源项目 3.0.2 持续维护。\n仅供学习交流用途，请遵守当地法律法规。"
                                                             preferredStyle:UIAlertControllerStyleAlert];
        [alert addAction:[UIAlertAction actionWithTitle:@"知道了" style:UIAlertActionStyleDefault handler:nil]];
        [self presentViewController:alert animated:YES completion:nil];
    } else if (sender.tag == 901) {
#ifndef DYYY_RELEASE_BUILD
        [self selfTestTapped];
#else
        [self closeTapped];
#endif
    } else if (sender.tag == 902) {
        UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"基于 DYYY"
                                                                    message:[NSString stringWithFormat:@"DYYY %@\n开源地址：github.com/huami1314/DYYY", DYYY_VERSION]
                                                             preferredStyle:UIAlertControllerStyleAlert];
        [alert addAction:[UIAlertAction actionWithTitle:@"知道了" style:UIAlertActionStyleDefault handler:nil]];
        [self presentViewController:alert animated:YES completion:nil];
    }
}

- (void)backToDirectoryTapped {
    [self.searchField resignFirstResponder];
    self.searchField.text = @"";
    self.searchResults = @[];
    self.viewMode = DYYYSettingViewModeDirectory;
    [self applyCurrentModeChrome];
}

- (void)searchTextChanged:(UITextField *)textField {
    NSString *q = [textField.text stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]].lowercaseString;
    if (q.length == 0) {
        self.searchResults = @[];
        self.viewMode = DYYYSettingViewModeDirectory;
        [self applyCurrentModeChrome];
        return;
    }
    NSMutableArray<NSIndexPath *> *hits = [NSMutableArray array];
    for (NSInteger s = 0; s < (NSInteger)self.settingSections.count; s++) {
        NSString *secTitle = [self titleForSection:s].lowercaseString;
        NSArray<DYYYSettingItem *> *items = self.settingSections[s];
        for (NSInteger r = 0; r < (NSInteger)items.count; r++) {
            DYYYSettingItem *item = items[r];
            if ([item.title.lowercaseString containsString:q] ||
                [item.key.lowercaseString containsString:q] ||
                [secTitle containsString:q]) {
                [hits addObject:[NSIndexPath indexPathForRow:r inSection:s]];
            }
        }
    }
    self.searchResults = [hits copy];
    self.viewMode = DYYYSettingViewModeSearch;
    [self applyCurrentModeChrome];
}

- (BOOL)textFieldShouldReturn:(UITextField *)textField {
    [textField resignFirstResponder];
    return YES;
}

#pragma mark - UITableViewDataSource

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 1;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    if (self.viewMode == DYYYSettingViewModeDirectory) {
        return self.settingSections.count;
    }
    if (self.viewMode == DYYYSettingViewModeGroup) {
        return self.activeGroupIndex < (NSInteger)self.settingSections.count ? self.settingSections[self.activeGroupIndex].count : 0;
    }
    return self.searchResults.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (self.viewMode == DYYYSettingViewModeDirectory) {
        return [self groupCellForTableView:tableView indexPath:indexPath];
    }
    return [self settingCellForTableView:tableView displayIndexPath:indexPath];
}

- (UITableViewCell *)groupCellForTableView:(UITableView *)tableView indexPath:(NSIndexPath *)indexPath {
    static NSString *gid = @"DYYYGroupCardCell";
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:gid];
    if (!cell) {
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:gid];
        cell.backgroundColor = [UIColor clearColor];
        cell.selectionStyle = UITableViewCellSelectionStyleNone;

        UIView *card = [[UIView alloc] init];
        card.backgroundColor = DYYYCellInk;
        card.layer.cornerRadius = 14;
        card.layer.masksToBounds = YES;
        card.tag = 710;
        card.autoresizingMask = UIViewAutoresizingFlexibleWidth;
        [cell.contentView addSubview:card];

        UIImageView *sym = [[UIImageView alloc] init];
        sym.tintColor = DYYYInk;
        sym.contentMode = UIViewContentModeScaleAspectFit;
        sym.tag = 711;
        [card addSubview:sym];

        UILabel *title = [[UILabel alloc] init];
        title.font = [UIFont systemFontOfSize:18 weight:UIFontWeightBold];
        title.textColor = DYYYInk;
        title.tag = 712;
        title.autoresizingMask = UIViewAutoresizingFlexibleWidth;
        title.adjustsFontSizeToFitWidth = YES;
        title.minimumScaleFactor = 0.8;
        [card addSubview:title];

        UILabel *count = [[UILabel alloc] init];
        count.font = [UIFont systemFontOfSize:15];
        count.textColor = DYYYGoldLight;
        count.textAlignment = NSTextAlignmentRight;
        count.tag = 713;
        count.autoresizingMask = UIViewAutoresizingFlexibleLeftMargin;
        [card addSubview:count];

        UIImageView *chev = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:@"chevron.right"]];
        chev.tintColor = DYYYGoldLight;
        chev.contentMode = UIViewContentModeScaleAspectFit;
        chev.tag = 714;
        chev.autoresizingMask = UIViewAutoresizingFlexibleLeftMargin;
        [card addSubview:chev];
    }

    CGFloat cardWidth = CGRectGetWidth(tableView.bounds) - 32;
    UIView *card = [cell.contentView viewWithTag:710];
    card.frame = CGRectMake(16, 4, cardWidth, 56);
    UIImageView *sym = [card viewWithTag:711];
    sym.frame = CGRectMake(16, 17, 22, 22);
    sym.image = [UIImage systemImageNamed:[self sectionSymbols][indexPath.row]];
    UILabel *title = [card viewWithTag:712];
    title.frame = CGRectMake(52, 0, cardWidth - 140, 56);
    title.text = [self titleForSection:indexPath.row];
    UILabel *count = [card viewWithTag:713];
    count.frame = CGRectMake(cardWidth - 74, 0, 34, 56);
    count.text = [NSString stringWithFormat:@"%lu", (unsigned long)self.settingSections[indexPath.row].count];
    UIImageView *chev = [card viewWithTag:714];
    chev.frame = CGRectMake(cardWidth - 34, 19, 14, 18);
    return cell;
}

- (UITableViewCell *)settingCellForTableView:(UITableView *)tableView displayIndexPath:(NSIndexPath *)displayIP {
    NSIndexPath *ip = [self realIndexPathForDisplayIndexPath:displayIP];
    if (!ip) {
        return [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"DYYYEmptyCell"];
    }
    DYYYSettingItem *item = self.settingSections[ip.section][ip.row];

    static NSString *sid = @"DYYYSettingCardCell";
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:sid];
    if (!cell) {
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:sid];
        cell.backgroundColor = [UIColor clearColor];
        cell.selectionStyle = UITableViewCellSelectionStyleNone;

        UIView *card = [[UIView alloc] init];
        card.backgroundColor = DYYYCellInk;
        card.layer.cornerRadius = 12;
        card.layer.masksToBounds = YES;
        card.tag = 720;
        card.autoresizingMask = UIViewAutoresizingFlexibleWidth;
        [cell.contentView addSubview:card];

        UIView *iconView = [[UIView alloc] init];
        iconView.layer.cornerRadius = 11;
        iconView.tag = 721;
        [card addSubview:iconView];

        UIImageView *iconSymbol = [[UIImageView alloc] init];
        iconSymbol.tintColor = DYYYAccent;
        iconSymbol.tag = 722;
        [iconView addSubview:iconSymbol];

        UILabel *titleLabel = [[UILabel alloc] init];
        titleLabel.font = [UIFont systemFontOfSize:15 weight:UIFontWeightMedium];
        titleLabel.textColor = DYYYInk;
        titleLabel.tag = 723;
        titleLabel.adjustsFontSizeToFitWidth = YES;
        titleLabel.minimumScaleFactor = 0.75;
        titleLabel.autoresizingMask = UIViewAutoresizingFlexibleWidth;
        [card addSubview:titleLabel];

        UIView *slot = [[UIView alloc] init];
        slot.tag = 730;
        slot.autoresizingMask = UIViewAutoresizingFlexibleLeftMargin;
        [card addSubview:slot];
    }

    CGFloat cardWidth = CGRectGetWidth(tableView.bounds) - 32;
    UIView *card = [cell.contentView viewWithTag:720];
    card.frame = CGRectMake(16, 3, cardWidth, 50);
    UIView *iconView = [card viewWithTag:721];
    iconView.frame = CGRectMake(12, 14, 22, 22);
    iconView.backgroundColor = (ip.row % 2 == 0) ? [UIColor colorWithRed:231/255.0 green:240/255.0 blue:235/255.0 alpha:0.9]
                                                 : [UIColor colorWithRed:216/255.0 green:227/255.0 blue:222/255.0 alpha:0.9];
    UIImageView *iconSymbol = [iconView viewWithTag:722];
    iconSymbol.frame = CGRectMake(4, 4, 14, 14);
    iconSymbol.image = [UIImage systemImageNamed:[self symbolForItem:item section:ip.section]] ?: [UIImage systemImageNamed:[self sectionSymbols][ip.section]];
    UILabel *titleLabel = [card viewWithTag:723];

    UIView *slot = [card viewWithTag:730];
    for (UIView *old in [slot.subviews copy]) {
        [old removeFromSuperview];
    }
    cell.accessoryView = nil;
    cell.accessoryType = UITableViewCellAccessoryNone;

    CGFloat controlWidth = 0;
    CGFloat controlHeight = 44;
    if (item.type == DYYYSettingItemTypeSwitch) {
        UISwitch *switchView = [[UISwitch alloc] initWithFrame:CGRectMake(0, 0, 51, 31)];
        [switchView setOn:[[NSUserDefaults standardUserDefaults] boolForKey:item.key]];
        switchView.onTintColor = DYYYAccent;
        [switchView addTarget:self action:@selector(switchToggled:) forControlEvents:UIControlEventValueChanged];
        switchView.tag = ip.section * 1000 + ip.row;
        [slot addSubview:switchView];
        controlWidth = 51;
        controlHeight = 31;
    } else if (item.type == DYYYSettingItemTypeTextField) {
        UITextField *textField = [[UITextField alloc] initWithFrame:CGRectMake(0, 0, 104, 30)];
        textField.borderStyle = UITextBorderStyleRoundedRect;
        textField.placeholder = item.placeholder;
        textField.attributedPlaceholder = [[NSAttributedString alloc] initWithString:item.placeholder attributes:@{NSForegroundColorAttributeName : [UIColor lightGrayColor]}];
        textField.text = [[NSUserDefaults standardUserDefaults] objectForKey:item.key];
        textField.textAlignment = NSTextAlignmentRight;
        textField.backgroundColor = [UIColor colorWithWhite:1.0 alpha:0.85];
        textField.textColor = DYYYInk;
        textField.font = [UIFont systemFontOfSize:13];
        [textField addTarget:self action:@selector(textFieldDidChange:) forControlEvents:UIControlEventEditingDidEnd];
        textField.tag = ip.section * 1000 + ip.row;
        [slot addSubview:textField];
        controlWidth = 104;
        controlHeight = 30;
    } else if (item.type == DYYYSettingItemTypePicker) {
        id currentValue = [[NSUserDefaults standardUserDefaults] objectForKey:item.key];
        if (!currentValue) {
            currentValue = [self defaultValueForKey:item.key];
        }
        UIView *container = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 100, 44)];
        UILabel *pickerLabel = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, 78, 44)];
        pickerLabel.text = [self displayValueForKey:item.key value:currentValue];
        pickerLabel.textColor = DYYYGold;
        pickerLabel.font = [UIFont systemFontOfSize:13];
        pickerLabel.textAlignment = NSTextAlignmentRight;
        pickerLabel.adjustsFontSizeToFitWidth = YES;
        pickerLabel.minimumScaleFactor = 0.7;
        [container addSubview:pickerLabel];
        UIImageView *chev = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:@"chevron.right"]];
        chev.tintColor = DYYYGoldLight;
        chev.frame = CGRectMake(82, 15, 10, 14);
        [container addSubview:chev];
        [slot addSubview:container];
        controlWidth = 100;
        controlHeight = 44;
    }
    slot.frame = CGRectMake(cardWidth - 12 - controlWidth, (50 - controlHeight) / 2, controlWidth, controlHeight);
    titleLabel.frame = CGRectMake(44, 0, cardWidth - 44 - 12 - controlWidth - 10, 50);
    titleLabel.text = item.title;
    return cell;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return self.viewMode == DYYYSettingViewModeDirectory ? 64 : 56;
}

- (void)tableView:(UITableView *)tableView willDisplayCell:(UITableViewCell *)cell forRowAtIndexPath:(NSIndexPath *)indexPath {
    CGFloat cardWidth = CGRectGetWidth(tableView.bounds) - 32;
    NSInteger tag = (self.viewMode == DYYYSettingViewModeDirectory) ? 710 : 720;
    UIView *card = [cell.contentView viewWithTag:tag];
    if (card && CGRectGetWidth(card.frame) != cardWidth) {
        card.frame = CGRectMake(16, CGRectGetMinY(card.frame), cardWidth, CGRectGetHeight(card.frame));
    }
    if (self.animateCells && self.viewMode != DYYYSettingViewModeDirectory) {
        cell.alpha = 0.35;
        [UIView animateWithDuration:0.22
                              delay:MIN((double)indexPath.row * 0.018, 0.14)
                            options:UIViewAnimationOptionCurveEaseOut | UIViewAnimationOptionAllowUserInteraction
                         animations:^{
                             cell.alpha = 1.0;
                         }
                         completion:nil];
    } else {
        cell.alpha = 1.0;
    }
}

#pragma mark - UITableViewDelegate

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    if (self.viewMode == DYYYSettingViewModeDirectory) {
        /* b41：同一抽屉内切换分组视图，不新增 present，弹出方式完全不变 */
        self.activeGroupIndex = indexPath.row;
        self.viewMode = DYYYSettingViewModeGroup;
        [self applyCurrentModeChrome];
        return;
    }
    NSIndexPath *realIP = [self realIndexPathForDisplayIndexPath:indexPath];
    if (!realIP) {
        return;
    }
    DYYYSettingItem *item = self.settingSections[realIP.section][realIP.row];
    if (item.type == DYYYSettingItemTypePicker) {
        [self showUniversalPickerForIndexPath:realIP];
    }
}

- (void)showUniversalPickerForIndexPath:(NSIndexPath *)indexPath {
    DYYYSettingItem *item = self.settingSections[indexPath.section][indexPath.row];

    UIAlertController *alert = [UIAlertController alertControllerWithTitle:[NSString stringWithFormat:@"选择%@", item.title] message:nil preferredStyle:UIAlertControllerStyleActionSheet];

    NSArray *options = [self optionsForKey:item.key];
    for (id option in options) {
        NSString *title = [self displayValueForKey:item.key value:option];
        UIAlertAction *action = [UIAlertAction actionWithTitle:title
                                                         style:UIAlertActionStyleDefault
                                                       handler:^(UIAlertAction *_Nonnull action) {
                                                         [[NSUserDefaults standardUserDefaults] setObject:option forKey:item.key];
                                                         [self.tableView reloadData];
                                                       }];
        [alert addAction:action];
    }

    UIAlertAction *cancelAction = [UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleCancel handler:nil];
    [alert addAction:cancelAction];

    if (UIDevice.currentDevice.userInterfaceIdiom == UIUserInterfaceIdiomPad) {
        alert.popoverPresentationController.sourceView = self.tableView;
        alert.popoverPresentationController.sourceRect = self.tableView.bounds;
    }

    [self presentViewController:alert animated:YES completion:nil];
}

@end
