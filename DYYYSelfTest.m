#import "DYYYSelfTest.h"
#import "DYYYConstants.h"
#import "DYYYPaths.h"
#import "DYYYCrashCatcher.h"
#import <objc/runtime.h>

#pragma mark - 233 项设置 key 清单（由 DYYYSettingViewController.m 自动提取，b36）

static NSArray<NSDictionary *> *DYYYSelfTestCatalog(void) {
    static NSArray *catalog = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        catalog = @[
        @{ @"name": @"基本设置", @"items": @[
            @[ @"视频背景颜色", @"DYYYVideoBGColor", @1 ],
            @[ @"启用弹幕改色", @"DYYYEnableDanmuColor", @0 ],
            @[ @"自定弹幕颜色", @"DYYYDanmuColor", @1 ],
            @[ @"设置默认倍速", @"DYYYDefaultSpeed", @2 ],
            @[ @"设置长按倍速", @"DYYYLongPressSpeed", @2 ],
            @[ @"上下控制倍速", @"DYYYEnableLongPressSpeedGesture", @0 ],
            @[ @"显示进度时长", @"DYYYShowScheduleDisplay", @0 ],
            @[ @"进度时长样式", @"DYYYScheduleStyle", @1 ],
            @[ @"进度纵轴位置", @"DYYYTimelineVerticalPosition", @1 ],
            @[ @"进度标签颜色", @"DYYYProgressLabelColor", @1 ],
            @[ @"隐藏视频进度", @"DYYYHideVideoProgress", @0 ],
            @[ @"启用自动播放", @"DYYYEnableAutoPlay", @0 ],
            @[ @"忽略投屏 VPN 检测", @"DYYYDisableCastVPNCheck", @0 ],
            @[ @"推荐过滤直播", @"DYYYSkipLive", @0 ],
            @[ @"推荐过滤热点", @"DYYYSkipHotSpot", @0 ],
            @[ @"推荐过滤低赞", @"DYYYFilterLowLikes", @1 ],
            @[ @"推荐视频时限", @"DYYYFilterTimeLimit", @1 ],
            @[ @"全局HDR设置", @"DYYYHDRMode", @2 ],
            @[ @"启用首页净化", @"DYYYEnablePure", @0 ],
            @[ @"启用首页全屏", @"DYYYEnableFullScreen", @0 ],
            @[ @"启用屏蔽广告", @"DYYYNoAds", @0 ],
            @[ @"屏蔽检测更新", @"DYYYNoUpdates", @0 ],
            @[ @"去青少年弹窗", @"DYYYHideTeenMode", @0 ],
            @[ @"评论区毛玻璃", @"DYYYEnableCommentBlur", @0 ],
            @[ @"评论面板高度", @"DYYYCommentPanelHeight", @2 ],
            @[ @"通知玻璃效果", @"DYYYEnableNotificationTransparency", @0 ],
            @[ @"毛玻璃透明度", @"DYYYCommentBlurTransparent", @1 ],
            @[ @"通知圆角半径", @"DYYYNotificationCornerRadius", @1 ],
            @[ @"时间属地显示", @"DYYYEnableArea", @0 ],
            @[ @"国外解析账号", @"DYYYGeonamesUsername", @1 ],
            @[ @"时间标签颜色", @"DYYYLabelColor", @1 ],
            @[ @"属地随机渐变", @"DYYYEnableRandomGradient", @0 ],
            @[ @"作品日期显示", @"DYYYShowPostDate", @0 ],
            @[ @"隐藏系统顶栏", @"DYYYHideStatusbar", @0 ],
            @[ @"关注二次确认", @"DYYYFollowTips", @0 ],
            @[ @"收藏二次确认", @"DYYYCollectTips", @0 ],
            @[ @"默认直播画质", @"DYYYLiveQuality", @2 ],
            @[ @"提高视频画质", @"DYYYEnableVideoHighestQuality", @0 ],
            @[ @"禁用直播PCDN功能", @"DYYYDisableLivePCDN", @0 ],
        ] },
        @{ @"name": @"界面设置", @"items": @[
            @[ @"设置顶栏透明", @"DYYYTopBarTransparent", @1 ],
            @[ @"设置全局透明", @"DYYYGlobalTransparency", @1 ],
            @[ @"首页头像透明", @"DYYYAvatarViewTransparency", @1 ],
            @[ @"右侧栏缩放度", @"DYYYElementScale", @1 ],
            @[ @"昵称文案缩放", @"DYYYNicknameScale", @1 ],
            @[ @"昵称下移距离", @"DYYYNicknameVerticalOffset", @1 ],
            @[ @"文案下移距离", @"DYYYDescriptionVerticalOffset", @1 ],
            @[ @"属地上移距离", @"DYYYIPLabelVerticalOffset", @1 ],
            @[ @"修改底栏高度", @"DYYYTabBarHeight", @1 ],
            @[ @"设置首页标题", @"DYYYIndexTitle", @1 ],
            @[ @"设置朋友标题", @"DYYYFriendsTitle", @1 ],
            @[ @"设置消息标题", @"DYYYMsgTitle", @1 ],
            @[ @"设置我的标题", @"DYYYSelfTitle", @1 ],
        ] },
        @{ @"name": @"隐藏设置", @"items": @[
            @[ @"隐藏全屏观看", @"DYYYHideEntry", @0 ],
            @[ @"隐藏底栏商城", @"DYYYHideShopButton", @0 ],
            @[ @"隐藏双列箭头", @"DYYYHideDoubleColumnEntry", @0 ],
            @[ @"隐藏底栏消息", @"DYYYHideMessageButton", @0 ],
            @[ @"隐藏底栏朋友", @"DYYYHideFriendsButton", @0 ],
            @[ @"隐藏底栏我的", @"DYYYHideMyButton", @0 ],
            @[ @"隐藏底栏加号", @"DYYYHidePlusButton", @0 ],
            @[ @"隐藏底栏热榜", @"DYYYHideHotSearch", @0 ],
            @[ @"隐藏底栏评论", @"DYYYHideComment", @0 ],
            @[ @"隐藏底栏红点", @"DYYYHideBottomDot", @0 ],
            @[ @"隐藏底栏背景", @"DYYYHideBottomBg", @0 ],
            @[ @"精简平板底栏", @"DYYYHidePadTabBarElements", @0 ],
            @[ @"隐藏常用小程序", @"DYYYHideSidebarRecentApps", @0 ],
            @[ @"隐藏常访问的人", @"DYYYHideSidebarRecentUsers", @0 ],
            @[ @"隐藏侧栏红点", @"DYYYHideSidebarDot", @0 ],
            @[ @"隐藏发作品框", @"DYYYHidePostView", @0 ],
            @[ @"隐藏头像加号", @"DYYYHideLOTAnimationView", @0 ],
            @[ @"移除头像加号", @"DYYYHideFollowPromptView", @0 ],
            @[ @"隐藏点赞数值", @"DYYYHideLikeLabel", @0 ],
            @[ @"隐藏评论数值", @"DYYYHideCommentLabel", @0 ],
            @[ @"隐藏收藏数值", @"DYYYHideCollectLabel", @0 ],
            @[ @"隐藏分享数值", @"DYYYHideShareLabel", @0 ],
            @[ @"隐藏点赞按钮", @"DYYYHideLikeButton", @0 ],
            @[ @"隐藏评论按钮", @"DYYYHideCommentButton", @0 ],
            @[ @"隐藏收藏按钮", @"DYYYHideCollectButton", @0 ],
            @[ @"隐藏头像按钮", @"DYYYHideAvatarButton", @0 ],
            @[ @"隐藏音乐按钮", @"DYYYHideMusicButton", @0 ],
            @[ @"隐藏分享按钮", @"DYYYHideShareButton", @0 ],
            @[ @"隐藏视频定位", @"DYYYHideLocation", @0 ],
            @[ @"隐藏右上搜索", @"DYYYHideDiscover", @0 ],
            @[ @"隐藏相关搜索", @"DYYYHideInteractionSearch", @0 ],
            @[ @"隐藏弹出热搜", @"DYYYHideSearchBubble", @0 ],
            @[ @"隐藏搜索同款", @"DYYYHideSearchSame", @0 ],
            @[ @"隐藏长框搜索", @"DYYYHideSearchEntrance", @0 ],
            @[ @"隐藏进入直播", @"DYYYHideEnterLive", @0 ],
            @[ @"隐藏评论视图", @"DYYYHideCommentViews", @0 ],
            @[ @"隐藏通知提示", @"DYYYHidePushBanner", @0 ],
            @[ @"隐藏消息顶栏红包", @"DYYYHideMessageTabRedPacket", @0 ],
            @[ @"隐藏头像列表", @"DYYYHideAvatarList", @0 ],
            @[ @"隐藏头像气泡", @"DYYYHideAvatarBubble", @0 ],
            @[ @"隐藏左侧边栏", @"DYYYHideLeftSideBar", @0 ],
            @[ @"隐藏吃喝玩乐", @"DYYYHideNearbyCapsuleView", @0 ],
            @[ @"隐藏弹幕按钮", @"DYYYHideDanmuButton", @0 ],
            @[ @"隐藏取消静音", @"DYYYHideCancelMute", @0 ],
            @[ @"隐藏去汽水听", @"DYYYHideQuqishuiting", @0 ],
            @[ @"隐藏共创头像", @"DYYYHideGongChuang", @0 ],
            @[ @"隐藏热点提示", @"DYYYHideHotspot", @0 ],
            @[ @"隐藏推荐提示", @"DYYYHideRecommendTips", @0 ],
            @[ @"隐藏分享提示", @"DYYYHideShareContentView", @0 ],
            @[ @"隐藏作者声明", @"DYYYHideAntiAddictedNotice", @0 ],
            @[ @"隐藏底部相关", @"DYYYHideBottomRelated", @0 ],
            @[ @"隐藏视频锚点", @"DYYYHideFeedAnchorContainer", @0 ],
            @[ @"隐藏挑战贴纸", @"DYYYHideChallengeStickers", @0 ],
            @[ @"隐藏图文标签", @"DYYYHideEditTags", @0 ],
            @[ @"隐藏校园提示", @"DYYYHideTemplateTags", @0 ],
            @[ @"隐藏作者店铺", @"DYYYHideHisShop", @0 ],
            @[ @"隐藏顶栏横线", @"DYYYHideTopBarLine", @0 ],
            @[ @"隐藏视频合集", @"DYYYHideTemplateVideo", @0 ],
            @[ @"隐藏短剧合集", @"DYYYHideTemplatePlaylet", @0 ],
            @[ @"隐藏动图标签", @"DYYYHideLiveGIF", @0 ],
            @[ @"隐藏笔记标签", @"DYYYHideItemTag", @0 ],
            @[ @"隐藏底部话题", @"DYYYHideTemplateGroup", @0 ],
            @[ @"隐藏相机定位", @"DYYYHideCameraLocation", @0 ],
            @[ @"隐藏视频滑条", @"DYYYHideStoryProgressSlide", @0 ],
            @[ @"隐藏图片滑条", @"DYYYHideDotsIndicator", @0 ],
            @[ @"隐藏分享私信", @"DYYYHidePrivateMessages", @0 ],
            @[ @"隐藏昵称右侧", @"DYYYHideRightLabel", @0 ],
            @[ @"隐藏群聊商店", @"DYYYHideGroupShop", @0 ],
            @[ @"隐藏直播胶囊", @"DYYYHideLiveCapsuleView", @0 ],
            @[ @"隐藏关注顶端", @"DYYYHideLiveView", @0 ],
            @[ @"隐藏关注直播", @"DYYYHideConcernCapsuleView", @0 ],
            @[ @"隐藏同城顶端", @"DYYYHideMenuView", @0 ],
            @[ @"隐藏群直播中", @"DYYYHideGroupLiveIndicator", @0 ],
            @[ @"隐藏聊天底栏", @"DYYYHideGroupInputActionBar", @0 ],
            @[ @"隐藏添加朋友", @"DYYYHideButton", @0 ],
            @[ @"隐藏日常按钮", @"DYYYHideFamiliar", @0 ],
            @[ @"隐藏直播广场", @"DYYYHideLivePlayground", @0 ],
            @[ @"隐藏礼物展馆", @"DYYYHideGiftPavilion", @0 ],
            @[ @"隐藏顶栏红点", @"DYYYHideTopBarBadge", @0 ],
            @[ @"隐藏退出清屏", @"DYYYHideLiveRoomClear", @0 ],
            @[ @"隐藏投屏按钮", @"DYYYHideLiveRoomMirroring", @0 ],
            @[ @"隐藏直播发现", @"DYYYHideLiveDiscovery", @0 ],
            @[ @"隐藏直播点歌", @"DYYYHideKTVSongIndicator", @0 ],
            @[ @"隐藏流量提醒", @"DYYYHideCellularAlert", @0 ],
            @[ @"隐藏红包悬浮", @"DYYYHidePendantGroup", @0 ],
            @[ @"隐藏章节进度", @"DYYYHideChapterProgress", @0 ],
            @[ @"隐藏键盘AI", @"DYYYHideKeyboardAI", @0 ],
            @[ @"隐藏上次看到", @"DYYYHidePopover", @0 ],
            @[ @"隐藏展开渐变", @"DYYYHideGradient", @0 ],
            @[ @"隐藏关闭按钮", @"DYYYHideLiveRoomClose", @0 ],
            @[ @"隐藏横屏按钮", @"DYYYHideLiveRoomFullscreen", @0 ],
            @[ @"隐藏返回按钮", @"DYYYHideBack", @0 ],
            @[ @"隐藏商品信息", @"DYYYHideLiveGoodsMsg", @0 ],
            @[ @"隐藏点赞动画", @"DYYYHideLiveLikeAnimation", @0 ],
            @[ @"隐藏输入扫码", @"DYYYHideScancode", @0 ],
            @[ @"隐藏私信回复", @"DYYYHideReply", @0 ],
            @[ @"隐藏暂停相关", @"DYYYHidePauseVideoRelatedWord", @0 ],
        ] },
        @{ @"name": @"顶栏移除", @"items": @[
            @[ @"移除推荐", @"DYYYHideHotContainer", @0 ],
            @[ @"移除关注", @"DYYYHideFollow", @0 ],
            @[ @"移除精选", @"DYYYHideMediumVideo", @0 ],
            @[ @"移除商城", @"DYYYHideMall", @0 ],
            @[ @"移除朋友", @"DYYYHideFriend", @0 ],
            @[ @"移除同城", @"DYYYHideNearby", @0 ],
            @[ @"移除团购", @"DYYYHideGroupon", @0 ],
            @[ @"移除直播", @"DYYYHideTabLive", @0 ],
            @[ @"移除热点", @"DYYYHidePadHot", @0 ],
            @[ @"移除经验", @"DYYYHideHangout", @0 ],
            @[ @"移除短剧", @"DYYYHidePlaylet", @0 ],
            @[ @"移除看剧", @"DYYYHideCinema", @0 ],
            @[ @"移除少儿", @"DYYYHideKidsV2", @0 ],
            @[ @"移除游戏", @"DYYYHideGame", @0 ],
            @[ @"移除长视频", @"DYYYHideMediumVideo", @0 ],
        ] },
        @{ @"name": @"隐藏面板", @"items": @[
            @[ @"精简长按面板", @"DYYYSimplifyLongPressPanel", @0 ],
            @[ @"隐藏面板项目", @"DYYYHidePanelItems", @1 ],
            @[ @"隐藏评论分享", @"DYYYHideCommentShareToFriends", @0 ],
            @[ @"隐藏评论复制", @"DYYYHideCommentLongPressCopy", @0 ],
            @[ @"隐藏评论保存", @"DYYYHideCommentLongPressSaveImage", @0 ],
            @[ @"隐藏评论举报", @"DYYYHideCommentLongPressReport", @0 ],
            @[ @"隐藏评论搜索", @"DYYYHideCommentLongPressSearch", @0 ],
            @[ @"隐藏评论转发日常", @"DYYYHideCommentLongPressDaily", @0 ],
            @[ @"隐藏评论视频回复", @"DYYYHideCommentLongPressVideoReply", @0 ],
            @[ @"隐藏评论识别图片", @"DYYYHideCommentLongPressPictureSearch", @0 ],
        ] },
        @{ @"name": @"面板设置", @"items": @[
            @[ @"启用新版长按面板", @"DYYYEnableModernPanel", @0 ],
            @[ @"长按面板玻璃效果", @"DYYYLongPressPanelBlur", @0 ],
            @[ @"长按面板深色模式", @"DYYYLongPressPanelDark", @0 ],
            @[ @"保存面板玻璃效果", @"DYYYEnableSheetBlur", @0 ],
            @[ @"面板毛玻璃透明度", @"DYYYSheetBlurTransparent", @1 ],
            @[ @"长按面板保存视频", @"DYYYLongPressSaveVideo", @0 ],
            @[ @"长按面板保存封面", @"DYYYLongPressSaveCover", @0 ],
            @[ @"长按面板保存音频", @"DYYYLongPressSaveAudio", @0 ],
            @[ @"长按面板保存图片", @"DYYYLongPressSaveCurrentImage", @0 ],
            @[ @"长按保存所有图片", @"DYYYLongPressSaveAllImages", @0 ],
            @[ @"长按面板生成视频", @"DYYYLongPressCreateVideo", @0 ],
            @[ @"长按面板复制文案", @"DYYYLongPressCopyText", @0 ],
            @[ @"长按面板复制链接", @"DYYYLongPressCopyLink", @0 ],
            @[ @"长按面板接口解析", @"DYYYLongPressApiDownload", @0 ],
            @[ @"长按面板定时关闭", @"DYYYLongPressTimerClose", @0 ],
            @[ @"长按面板过滤文案", @"DYYYLongPressFilterTitle", @0 ],
            @[ @"长按面板过滤作者", @"DYYYLongPressFilterUser", @0 ],
            @[ @"双击面板保存视频", @"DYYYDoubleTapDownload", @0 ],
            @[ @"双击面板保存音频", @"DYYYDoubleTapDownloadAudio", @0 ],
            @[ @"双击面板接口解析", @"DYYYDoubleInterfaceDownload", @0 ],
            @[ @"双击面板制作视频", @"DYYYDoubleCreateVideo", @0 ],
            @[ @"双击面板复制文案", @"DYYYDoubleTapCopyDesc", @0 ],
            @[ @"双击面板打开评论", @"DYYYDoubleTapComment", @0 ],
            @[ @"双击面板点赞视频", @"DYYYDoubleTapLike", @0 ],
            @[ @"双击面板分享视频", @"DYYYDoubleTapshowSharePanel", @0 ],
            @[ @"双击面板长按面板", @"DYYYDoubleTapshowDislikeOnVideo", @0 ],
        ] },
        @{ @"name": @"功能设置", @"items": @[
            @[ @"启用双击打开评论", @"DYYYEnableDoubleOpenComment", @0 ],
            @[ @"启用双击打开菜单", @"DYYYEnableDoubleTapMenu", @0 ],
            @[ @"启用自动勾选原图", @"DYYYAutoSelectOriginalPhoto", @0 ],
            @[ @"资料默认进入作品", @"DYYYDefaultEnterWorks", @0 ],
            @[ @"禁用自动进入直播", @"DYYYDisableAutoEnterLive", @0 ],
            @[ @"左侧边栏快捷入口", @"DYYYEntrance", @0 ],
            @[ @"接口解析保存媒体", @"DYYYInterfaceDownload", @1 ],
            @[ @"接口显示清晰选项", @"DYYYShowAllVideoQuality", @0 ],
            @[ @"移除评论实况水印", @"DYYYCommentLivePhotoNotWaterMark", @0 ],
            @[ @"移除评论图片水印", @"DYYYCommentNotWaterMark", @0 ],
            @[ @"禁用点击首页刷新", @"DYYYDisableHomeRefresh", @0 ],
            @[ @"禁用双击视频点赞", @"DYYYDisableDoubleTapLike", @0 ],
            @[ @"启用保存他人头像", @"DYYYEnableSaveAvatar", @0 ],
            @[ @"保存评论区表情包", @"DYYYForceDownloadEmotion", @0 ],
            @[ @"保存预览页表情包", @"DYYYForceDownloadPreviewEmotion", @0 ],
            @[ @"保存聊天页表情包", @"DYYYForceDownloadIMEmotion", @0 ],
            @[ @"长按评论复制评论", @"DYYYCommentCopyText", @0 ],
            @[ @"长按简介复制简介", @"DYYYBioCopyText", @0 ],
            @[ @"长按文案复制文案", @"DYYYLongPressCopyTextEnabled", @0 ],
            @[ @"下载完成震动反馈", @"DYYYHapticFeedbackEnabled", @0 ],
        ] },
        @{ @"name": @"悬浮按钮", @"items": @[
            @[ @"启用快捷倍速按钮", @"DYYYEnableFloatSpeedButton", @0 ],
            @[ @"快捷倍速数值设置", @"DYYYSpeedSettings", @1 ],
            @[ @"自动恢复默认倍速", @"DYYYAutoRestoreSpeed", @0 ],
            @[ @"倍速按钮显示后缀", @"DYYYSpeedButtonShowX", @0 ],
            @[ @"快捷倍速按钮大小", @"DYYYSpeedButtonSize", @1 ],
            @[ @"启用一键清屏按钮", @"DYYYEnableFloatClearButton", @0 ],
            @[ @"快捷清屏按钮大小", @"DYYYEnableFloatClearButtonSize", @1 ],
            @[ @"清屏隐藏弹幕", @"DYYYHideDanmaku", @0 ],
            @[ @"清屏移除时间进度", @"DYYYRemoveTimeProgress", @0 ],
            @[ @"清屏隐藏时间进度", @"DYYYHideTimeProgress", @0 ],
            @[ @"清屏隐藏滑条", @"DYYYHideSlider", @0 ],
            @[ @"清屏隐藏底栏", @"DYYYHideTabBar", @0 ],
            @[ @"清屏隐藏倍速", @"DYYYHideSpeed", @0 ],
        ] },
        ];
    });
    return catalog;
}

#pragma mark - 结果模型

@interface DYYYSelfTestResult : NSObject
@property (nonatomic, copy) NSString *name;
@property (nonatomic, copy) NSString *key;
@property (nonatomic, copy) NSString *section;
@property (nonatomic, assign) NSInteger status; // 0=通过 1=警告 2=失败 3=信息/未设置
@property (nonatomic, copy) NSString *detail;
@end

@implementation DYYYSelfTestResult
@end

typedef DYYYSelfTestResult * (^DYYYSelfTestBlock)(void);

typedef NS_ENUM(NSInteger, DYYYSelfTestStatus) {
    DYYYSelfTestStatusPass = 0,
    DYYYSelfTestStatusWarn = 1,
    DYYYSelfTestStatusFail = 2,
    DYYYSelfTestStatusInfo = 3,
};

static DYYYSelfTestResult *DYYYMakeResult(NSString *name, NSString *key, NSString *section,
                                          NSInteger status, NSString *detail) {
    DYYYSelfTestResult *r = [[DYYYSelfTestResult alloc] init];
    r.name = name;
    r.key = key ?: @"";
    r.section = section ?: @"";
    r.status = status;
    r.detail = detail;
    return r;
}

static NSString *DYYYShortText(id value, NSUInteger maxLen) {
    NSString *s = [NSString stringWithFormat:@"%@", value];
    if (s.length > maxLen) {
        return [NSString stringWithFormat:@"%@…(共%lu字)", [s substringToIndex:maxLen], (unsigned long)s.length];
    }
    return s;
}

#pragma mark - 环境 / 基础检测

static DYYYSelfTestResult *DYYYTestEnvironment(void) {
    NSString *bundleID = [[NSBundle mainBundle] bundleIdentifier] ?: @"未知";
    NSString *process = [[NSProcessInfo processInfo] processName] ?: @"未知";
    NSString *osVer = [[NSProcessInfo processInfo] operatingSystemVersionString] ?: @"未知";
    BOOL rootless = [[NSFileManager defaultManager] fileExistsAtPath:@"/var/jb"];

#ifdef DYYY_RELEASE_BUILD
    NSString *buildType = @"发布版";
#else
    NSString *buildType = @"调试版";
#endif
    NSString *detail = [NSString stringWithFormat:
        @"bundleID=%@\n进程=%@\n系统=%@\nrootless=%@\n插件=%@ (%@)",
        bundleID, process, osVer, rootless ? @"是(/var/jb)" : @"否", DYYY_VERSION, buildType];
    return DYYYMakeResult(@"环境检测", @"env", @"基础", DYYYSelfTestStatusPass, detail);
}

static DYYYSelfTestResult *DYYYTestDefaultsWritable(void) {
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    NSString *probeKey = @"DYYYSelfTestProbe";
    [defaults setBool:YES forKey:probeKey];
    BOOL ok = [defaults boolForKey:probeKey];
    [defaults removeObjectForKey:probeKey];
    if (ok) {
        return DYYYMakeResult(@"配置存储读写", @"defaults", @"基础", DYYYSelfTestStatusPass,
                              @"NSUserDefaults 写入/读回/清除正常");
    }
    return DYYYMakeResult(@"配置存储读写", @"defaults", @"基础", DYYYSelfTestStatusFail,
                          @"NSUserDefaults 写入后读回失败");
}

static DYYYSelfTestResult *DYYYTestFileSystem(void) {
    [DYYYPaths runLegacyMigrationIfNeeded];
    NSString *dir = [DYYYPaths dyyyRootDir];
    NSError *err = nil;
    [[NSFileManager defaultManager] createDirectoryAtPath:dir withIntermediateDirectories:YES attributes:nil error:&err];
    if (err) {
        return DYYYMakeResult(@"文件系统", @"fs", @"基础", DYYYSelfTestStatusFail,
                              [NSString stringWithFormat:@"创建 Documents/DYYY 失败: %@", err.localizedDescription]);
    }
    NSString *probe = [[DYYYPaths tempDir] stringByAppendingPathComponent:@".selftest_probe"];
    [[NSFileManager defaultManager] createDirectoryAtPath:[DYYYPaths tempDir] withIntermediateDirectories:YES attributes:nil error:nil];
    BOOL writable = [@"ok" writeToFile:probe atomically:YES encoding:NSUTF8StringEncoding error:&err];
    [[NSFileManager defaultManager] removeItemAtPath:probe error:nil];
    if (writable) {
        return DYYYMakeResult(@"文件系统", @"fs", @"基础", DYYYSelfTestStatusPass,
                              [NSString stringWithFormat:@"Documents/DYYY 与临时缓存目录可读写: %@", dir]);
    }
    return DYYYMakeResult(@"文件系统", @"fs", @"基础", DYYYSelfTestStatusFail,
                          [NSString stringWithFormat:@"目录不可写: %@", err.localizedDescription]);
}

static DYYYSelfTestResult *DYYYTestPathsLayout(void) {
    NSFileManager *fm = [NSFileManager defaultManager];
    NSArray<NSString *> *dirs = @[[DYYYPaths iconsDir], [DYYYPaths abTestDir],
                                  [DYYYPaths backupDir], [DYYYPaths dataDir],
                                  [DYYYPaths tempDir], [DYYYPaths logsDir]];
    NSMutableArray *missing = [NSMutableArray array];
    for (NSString *d in dirs) {
        BOOL isDir = NO;
        if (![fm fileExistsAtPath:d isDirectory:&isDir] || !isDir) {
            [missing addObject:d.lastPathComponent];
        }
    }
    NSArray<NSString *> *legacy = [fm contentsOfDirectoryAtPath:[DYYYPaths dyyyRootDir] error:nil];
    NSMutableArray *stray = [NSMutableArray array];
    for (NSString *name in legacy) {
        NSString *ext = name.pathExtension.lowercaseString;
        if ([@[@"png", @"gif", @"jpg", @"jpeg", @"json"] containsObject:ext]) {
            [stray addObject:name];
        }
    }
    NSString *detail = [NSString stringWithFormat:@"分类目录 %lu/%lu 就绪；备份目录 %@；旧根目录待迁移文件 %lu 个",
                        (unsigned long)(dirs.count - missing.count), (unsigned long)dirs.count,
                        [DYYYPaths backupDir], (unsigned long)stray.count];
    if (missing.count) {
        return DYYYMakeResult(@"路径规范化", @"paths", @"基础", DYYYSelfTestStatusWarn,
                              [NSString stringWithFormat:@"%@；缺失目录: %@", detail, [missing componentsJoinedByString:@", "]]);
    }
    if (stray.count) {
        return DYYYMakeResult(@"路径规范化", @"paths", @"基础", DYYYSelfTestStatusInfo,
                              [NSString stringWithFormat:@"%@；残留: %@", detail, [stray componentsJoinedByString:@", "]]);
    }
    return DYYYMakeResult(@"路径规范化", @"paths", @"基础", DYYYSelfTestStatusPass, detail);
}

static DYYYSelfTestResult *DYYYTestHostClasses(void) {
    NSArray<NSString *> *core = @[
        @"AWEPlayInteractionViewController", @"AWEFeedVideoButton", @"AWEAwemeModel",
        @"AWENormalModeTabBar", @"AWEBaseListViewController", @"AWECommentContainerViewController",
        @"AWEModernLongPressPanelTableViewController", @"AWEUserModel"
    ];
    NSArray<NSString *> *optional = @[
        @"AWEAwemePlayVideoViewController", @"AWEStoryProgressContainerView",
        @"AWECommentPanelHeaderSwiftImpl.CommentHeaderGeneralView"
    ];
    NSMutableArray *missingCore = [NSMutableArray array];
    for (NSString *c in core) {
        if (!NSClassFromString(c)) [missingCore addObject:c];
    }
    if (missingCore.count) {
        return DYYYMakeResult(@"宿主关键类", @"classes", @"基础", DYYYSelfTestStatusWarn,
                              [NSString stringWithFormat:@"缺失核心类(%lu/%lu): %@；抖音版本差异可能导致部分功能不生效",
                               (unsigned long)missingCore.count, (unsigned long)core.count,
                               [missingCore componentsJoinedByString:@", "]]);
    }
    NSMutableArray *missingOpt = [NSMutableArray array];
    for (NSString *c in optional) {
        if (!NSClassFromString(c)) [missingOpt addObject:c];
    }
    NSString *detail = [NSString stringWithFormat:@"核心 %lu 个类全部存在", (unsigned long)core.count];
    if (missingOpt.count) {
        detail = [NSString stringWithFormat:@"%@；版本差异类缺失(非插件问题): %@",
                  detail, [missingOpt componentsJoinedByString:@", "]];
    }
    return DYYYMakeResult(@"宿主关键类", @"classes", @"基础", DYYYSelfTestStatusPass, detail);
}

static DYYYSelfTestResult *DYYYTestCrashCatcher(void) {
    [DYYYCrashCatcher install];
    NSArray<NSString *> *logs = [DYYYCrashCatcher savedLogFilePaths];
    NSString *dir = [DYYYPaths logsDir];
    BOOL isDir = NO;
    BOOL exists = [[NSFileManager defaultManager] fileExistsAtPath:dir isDirectory:&isDir];
    NSString *latest = logs.count ? logs.lastObject.lastPathComponent : @"无";
    NSString *detail = [NSString stringWithFormat:
        @"已安装(仅 ObjC 异常，不接管信号)\n目录: %@\n日志: %lu 份，最新: %@",
        dir, (unsigned long)logs.count, latest];
    if (exists && isDir) {
        return DYYYMakeResult(@"崩溃抓取", @"crash", @"基础", DYYYSelfTestStatusPass, detail);
    }
    return DYYYMakeResult(@"崩溃抓取", @"crash", @"基础", DYYYSelfTestStatusWarn,
                          [NSString stringWithFormat:@"%@\n日志目录不存在", detail]);
}

#pragma mark - 233 项 key 逐项检测

static NSArray *DYYYOptionsForKey(NSString *key) {
    if ([key isEqualToString:@"DYYYDefaultSpeed"] || [key isEqualToString:@"DYYYLongPressSpeed"]) {
        return @[ @0.75, @1.0, @1.25, @1.5, @2.0, @2.5, @3.0 ];
    }
    if ([key isEqualToString:@"DYYYLiveQuality"]) {
        return @[ @"蓝光帧彩", @"蓝光", @"超清", @"高清", @"标清", @"自动" ];
    }
    if ([key isEqualToString:@"DYYYHDRMode"]) {
        return @[ @"关闭", @"全局屏蔽HDR效果", @"全局过滤HDR作品" ];
    }
    if ([key isEqualToString:@"DYYYCommentPanelHeight"]) {
        return @[ @"默认", @"50%", @"60%", @"70%", @"80%", @"90%" ];
    }
    return @[];
}

static NSString *DYYYDefaultValueForKey(NSString *key) {
    if ([key isEqualToString:@"DYYYDefaultSpeed"] || [key isEqualToString:@"DYYYLongPressSpeed"]) return @"1.00";
    if ([key isEqualToString:@"DYYYLiveQuality"]) return @"自动";
    if ([key isEqualToString:@"DYYYHDRMode"]) return @"关闭";
    if ([key isEqualToString:@"DYYYCommentPanelHeight"]) return @"默认";
    if ([key isEqualToString:@"DYYYSpeedSettings"]) return @"1.0,1.25,1.5,2.0";
    if ([key isEqualToString:@"DYYYSpeedButtonSize"]) return @"32";
    return nil;
}

static DYYYSelfTestResult *DYYYTestKeyItem(NSArray *item, NSString *section) {
    NSString *title = item[0];
    NSString *key = item[1];
    NSInteger type = [item[2] integerValue]; // 0=开关 1=文本 2=选择
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    id value = [defaults objectForKey:key];

    if (!value) {
        NSString *def = DYYYDefaultValueForKey(key);
        NSString *detail = type == 0 ? @"未设置（默认关闭）"
                         : (def ? [NSString stringWithFormat:@"未设置（默认：%@）", def] : @"未设置（空）");
        return DYYYMakeResult(title, key, section, DYYYSelfTestStatusInfo, detail);
    }

    if (type == 0) {
        if (![value isKindOfClass:[NSNumber class]]) {
            return DYYYMakeResult(title, key, section, DYYYSelfTestStatusWarn,
                                  [NSString stringWithFormat:@"类型异常（开关应为 BOOL）：%@", DYYYShortText(value, 60)]);
        }
        BOOL on = [defaults boolForKey:key];
        return DYYYMakeResult(title, key, section, DYYYSelfTestStatusPass,
                              on ? @"开 (YES)" : @"关 (NO)");
    }

    if (type == 1) {
        if (![value isKindOfClass:[NSString class]]) {
            return DYYYMakeResult(title, key, section, DYYYSelfTestStatusWarn,
                                  [NSString stringWithFormat:@"类型异常（应为文本）：%@", DYYYShortText(value, 60)]);
        }
        return DYYYMakeResult(title, key, section, DYYYSelfTestStatusPass,
                              [(NSString *)value length] ? [NSString stringWithFormat:@"值：%@", DYYYShortText(value, 120)]
                                                         : @"空字符串");
    }

    NSArray<id> *options = DYYYOptionsForKey(key);
    if (options.count) {
        BOOL valid = NO;
        for (id opt in options) {
            if ([opt isEqual:value] || [[opt description] isEqualToString:[value description]]) {
                valid = YES;
                break;
            }
        }
        if (!valid) {
            return DYYYMakeResult(title, key, section, DYYYSelfTestStatusWarn,
                                  [NSString stringWithFormat:@"不在可选项内：%@（合法：%@）",
                                   DYYYShortText(value, 60), [options componentsJoinedByString:@"/"]]);
        }
    }
    return DYYYMakeResult(title, key, section, DYYYSelfTestStatusPass,
                          [NSString stringWithFormat:@"值：%@", DYYYShortText(value, 80)]);
}

#pragma mark - 实时自检页面

@interface DYYYSelfTestViewController : UIViewController <UITableViewDataSource, UITableViewDelegate, UISearchBarDelegate>
@property (nonatomic, strong) UITableView *tableView;
@property (nonatomic, strong) NSMutableArray<DYYYSelfTestResult *> *results;
@property (nonatomic, strong) NSMutableArray<DYYYSelfTestResult *> *filteredResults;
@property (nonatomic, strong) UILabel *summaryLabel;
@property (nonatomic, strong) UILabel *filterLabel;
@property (nonatomic, strong) UISearchBar *searchBar;
@property (nonatomic, strong) UIProgressView *progressView;
@property (nonatomic, strong) UIView *glassCardView;
@property (nonatomic, strong) CAGradientLayer *liquidGradient;
@property (nonatomic, copy) NSString *searchText;
@property (nonatomic, assign) NSUInteger totalCount;
@property (nonatomic, assign) NSUInteger runningIndex;
@property (nonatomic, assign) BOOL finished;
@property (nonatomic, assign) BOOL refreshScheduled;
@property (nonatomic, assign) BOOL isExiting;
@end

@implementation DYYYSelfTestViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"DYYY 自检";
    self.view.backgroundColor = [UIColor clearColor];
    self.isExiting = NO;
    self.searchText = @"";
    self.results = [NSMutableArray array];
    self.filteredResults = [NSMutableArray array];

    [self setupNavigationBarAppearance];

    self.navigationItem.leftBarButtonItem = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemDone
                                                                                         target:self action:@selector(closeTapped)];
    UIBarButtonItem *crashItem = [[UIBarButtonItem alloc] initWithTitle:@"崩溃日志"
                                                                  style:UIBarButtonItemStylePlain
                                                                 target:self action:@selector(copyCrashLog)];
    UIBarButtonItem *reportItem = [[UIBarButtonItem alloc] initWithTitle:@"复制报告"
                                                                   style:UIBarButtonItemStylePlain
                                                                  target:self action:@selector(copyReport)];
    self.navigationItem.rightBarButtonItems = @[ reportItem, crashItem ];

    UIView *dimmingView = [[UIView alloc] initWithFrame:self.view.bounds];
    dimmingView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    dimmingView.backgroundColor = [[UIColor blackColor] colorWithAlphaComponent:0.22];
    [self.view addSubview:dimmingView];

    self.glassCardView = [[UIView alloc] initWithFrame:CGRectInset(self.view.bounds, 12, 12)];
    self.glassCardView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    self.glassCardView.backgroundColor = [UIColor clearColor];
    self.glassCardView.layer.cornerRadius = 22;
    self.glassCardView.layer.masksToBounds = NO;
    self.glassCardView.layer.shadowColor = [UIColor blackColor].CGColor;
    self.glassCardView.layer.shadowOffset = CGSizeMake(0, 10);
    self.glassCardView.layer.shadowOpacity = 0.18;
    self.glassCardView.layer.shadowRadius = 18;

    UIVisualEffectView *glassBlurView = [[UIVisualEffectView alloc] initWithEffect:[UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemUltraThinMaterial]];
    glassBlurView.frame = self.glassCardView.bounds;
    glassBlurView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    glassBlurView.layer.cornerRadius = 22;
    glassBlurView.clipsToBounds = YES;
    [self.glassCardView addSubview:glassBlurView];

    UIView *liquidOverlayView = [[UIView alloc] initWithFrame:glassBlurView.bounds];
    liquidOverlayView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    liquidOverlayView.backgroundColor = [UIColor clearColor];
    liquidOverlayView.userInteractionEnabled = NO;
    self.liquidGradient = [CAGradientLayer layer];
    CAGradientLayer *liquidGradient = self.liquidGradient;
    liquidGradient.frame = liquidOverlayView.bounds;
    liquidGradient.cornerRadius = 22;
    // 青瓷雅集配色呼应设置页
    liquidGradient.colors = @[(id)[[UIColor colorWithRed:74/255.0 green:140/255.0 blue:122/255.0 alpha:0.24] CGColor],
                              (id)[UIColor clearColor].CGColor];
    liquidGradient.startPoint = CGPointMake(0.0, 0.0);
    liquidGradient.endPoint = CGPointMake(1.0, 1.0);
    [liquidOverlayView.layer addSublayer:liquidGradient];
    [glassBlurView.contentView insertSubview:liquidOverlayView atIndex:0];

    self.tableView = [[UITableView alloc] initWithFrame:glassBlurView.contentView.bounds style:UITableViewStylePlain];
    self.tableView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    self.tableView.dataSource = self;
    self.tableView.delegate = self;
    self.tableView.backgroundColor = [UIColor clearColor];
    self.tableView.rowHeight = UITableViewAutomaticDimension;
    self.tableView.estimatedRowHeight = 56;
    self.tableView.keyboardDismissMode = UIScrollViewKeyboardDismissModeOnDrag;
    [glassBlurView.contentView addSubview:self.tableView];
    [self.view addSubview:self.glassCardView];

    UIView *headerView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, self.view.bounds.size.width, 132)];
    headerView.backgroundColor = [UIColor clearColor];

    self.summaryLabel = [[UILabel alloc] initWithFrame:CGRectMake(16, 12, headerView.bounds.size.width - 32, 24)];
    self.summaryLabel.textAlignment = NSTextAlignmentCenter;
    self.summaryLabel.font = [UIFont boldSystemFontOfSize:15];
    self.summaryLabel.textColor = [UIColor labelColor];
    self.summaryLabel.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    self.summaryLabel.text = @"开始自检…";

    self.progressView = [[UIProgressView alloc] initWithProgressViewStyle:UIProgressViewStyleDefault];
    self.progressView.frame = CGRectMake(16, 42, headerView.bounds.size.width - 32, 4);
    self.progressView.progress = 0.0;
    self.progressView.tintColor = [UIColor colorWithRed:74/255.0 green:140/255.0 blue:122/255.0 alpha:1.0];
    self.progressView.trackTintColor = [UIColor separatorColor];
    self.progressView.autoresizingMask = UIViewAutoresizingFlexibleWidth;

    self.searchBar = [[UISearchBar alloc] initWithFrame:CGRectMake(8, 54, headerView.bounds.size.width - 16, 44)];
    self.searchBar.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    self.searchBar.placeholder = @"搜索标题或 key（如 DYYYCommentPanelHeight）";
    self.searchBar.searchBarStyle = UISearchBarStyleMinimal;
    self.searchBar.delegate = self;

    self.filterLabel = [[UILabel alloc] initWithFrame:CGRectMake(16, 102, headerView.bounds.size.width - 32, 20)];
    self.filterLabel.font = [UIFont systemFontOfSize:11];
    self.filterLabel.textColor = [UIColor secondaryLabelColor];
    self.filterLabel.textAlignment = NSTextAlignmentCenter;
    self.filterLabel.autoresizingMask = UIViewAutoresizingFlexibleWidth;

    [headerView addSubview:self.summaryLabel];
    [headerView addSubview:self.progressView];
    [headerView addSubview:self.searchBar];
    [headerView addSubview:self.filterLabel];
    self.tableView.tableHeaderView = headerView;

    [self startTests];
}

- (void)setupNavigationBarAppearance {
    if (@available(iOS 13.0, *)) {
        UINavigationBarAppearance *appearance = [[UINavigationBarAppearance alloc] init];
        [appearance configureWithTransparentBackground];
        appearance.backgroundEffect = [UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemUltraThinMaterial];
        appearance.backgroundColor = [UIColor clearColor];
        appearance.shadowColor = [UIColor clearColor];
        UINavigationBar *navigationBar = self.navigationController.navigationBar;
        navigationBar.standardAppearance = appearance;
        navigationBar.scrollEdgeAppearance = appearance;
        navigationBar.translucent = YES;
        navigationBar.tintColor = [UIColor labelColor];
        navigationBar.titleTextAttributes = @{NSForegroundColorAttributeName: [UIColor labelColor]};
    }
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    if (self.liquidGradient) {
        self.liquidGradient.frame = self.liquidGradient.superlayer.bounds;
    }
}

- (void)closeTapped {
    self.isExiting = YES;
    self.finished = YES;
    [self.view endEditing:YES];
    [self dismissViewControllerAnimated:YES completion:nil];
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    self.isExiting = YES;
    self.finished = YES;
}

- (void)dealloc {
    self.tableView.delegate = nil;
    self.tableView.dataSource = nil;
    self.searchBar.delegate = nil;
}

#pragma mark - 搜索与筛选

- (void)searchBar:(UISearchBar *)searchBar textDidChange:(NSString *)searchText {
    self.searchText = searchText ?: @"";
    [self rebuildFilteredResults];
    [self.tableView reloadData];
}

- (void)searchBarSearchButtonClicked:(UISearchBar *)searchBar {
    [searchBar resignFirstResponder];
}

- (void)rebuildFilteredResults {
    NSMutableArray *out = [NSMutableArray array];
    NSString *q = [self.searchText stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]].lowercaseString;
    for (DYYYSelfTestResult *r in self.results) {
        if (q.length == 0 ||
            [r.name.lowercaseString containsString:q] ||
            [r.key.lowercaseString containsString:q] ||
            [r.section.lowercaseString containsString:q] ||
            [r.detail.lowercaseString containsString:q]) {
            [out addObject:r];
        }
    }
    self.filteredResults = out;
    self.filterLabel.text = [NSString stringWithFormat:@"显示 %lu / %lu 项 · 233 项配置清单",
                             (unsigned long)out.count, (unsigned long)self.results.count];
}

#pragma mark - 复制报告

static NSString *DYYYMarkForStatus(NSInteger status) {
    return (status == DYYYSelfTestStatusPass) ? @"✅" :
           (status == DYYYSelfTestStatusWarn) ? @"⚠️" :
           (status == DYYYSelfTestStatusInfo) ? @"ℹ️" : @"❌";
}

- (void)copyReport {
    NSMutableString *report = [NSMutableString stringWithFormat:@"DYYY %@ 自检报告 (%@)\n\n", DYYY_VERSION, [NSDate date]];
    for (DYYYSelfTestResult *r in self.results) {
        [report appendFormat:@"%@ [%@] %@ (%@)\n%@\n\n",
         DYYYMarkForStatus(r.status), r.section, r.name, r.key, r.detail];
    }
    if (self.finished) {
        [report appendFormat:@"—— %@ ——", self.summaryLabel.text];
    }
    [UIPasteboard generalPasteboard].string = report;
    [self showSelfTestTip:@"自检报告已复制"];
}

- (void)copyCrashLog {
    NSString *text = [DYYYCrashCatcher latestCrashLogText];
    if (text.length == 0) {
        [self showSelfTestTip:@"暂无崩溃日志"];
        return;
    }
    [UIPasteboard generalPasteboard].string = text;
    [self showSelfTestTip:@"崩溃日志已复制"];
}

// 轻量就地提示，不依赖插件 Toast 模块
- (void)showSelfTestTip:(NSString *)message {
    UILabel *tip = [[UILabel alloc] initWithFrame:CGRectMake(self.view.bounds.size.width/2 - 90,
                                                            self.view.bounds.size.height - 90, 180, 34)];
    tip.text = message;
    tip.textAlignment = NSTextAlignmentCenter;
    tip.font = [UIFont systemFontOfSize:13 weight:UIFontWeightMedium];
    tip.textColor = [UIColor whiteColor];
    tip.backgroundColor = [[UIColor colorWithRed:38/255.0 green:59/255.0 blue:53/255.0 alpha:0.92] colorWithAlphaComponent:0.92];
    tip.layer.cornerRadius = 17;
    tip.clipsToBounds = YES;
    tip.alpha = 0;
    [self.view addSubview:tip];
    [UIView animateWithDuration:0.2 animations:^{ tip.alpha = 1; } completion:^(BOOL done) {
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.4 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            [UIView animateWithDuration:0.25 animations:^{ tip.alpha = 0; } completion:^(BOOL d2) {
                [tip removeFromSuperview];
            }];
        });
    }];
}

- (void)scheduleTableRefresh {
    if (self.isExiting || self.finished || self.refreshScheduled) return;
    self.refreshScheduled = YES;
    __weak typeof(self) weakSelf = self;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.08 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        __strong typeof(weakSelf) strongSelf = weakSelf;
        if (!strongSelf || strongSelf.isExiting) return;
        strongSelf.refreshScheduled = NO;
        if (!strongSelf.finished) {
            [strongSelf rebuildFilteredResults];
            [strongSelf.tableView reloadData];
        }
    });
}

- (void)startTests {
    NSMutableArray<DYYYSelfTestBlock> *tests = [NSMutableArray array];
    [tests addObject:^DYYYSelfTestResult *(void){ return DYYYTestEnvironment(); }];
    [tests addObject:^DYYYSelfTestResult *(void){ return DYYYTestDefaultsWritable(); }];
    [tests addObject:^DYYYSelfTestResult *(void){ return DYYYTestFileSystem(); }];
    [tests addObject:^DYYYSelfTestResult *(void){ return DYYYTestPathsLayout(); }];
    [tests addObject:^DYYYSelfTestResult *(void){ return DYYYTestHostClasses(); }];
    [tests addObject:^DYYYSelfTestResult *(void){ return DYYYTestCrashCatcher(); }];

    for (NSDictionary *sec in DYYYSelfTestCatalog()) {
        NSString *sectionName = sec[@"name"];
        for (NSArray *item in sec[@"items"]) {
            [tests addObject:^DYYYSelfTestResult *(void){ return DYYYTestKeyItem(item, sectionName); }];
        }
    }

    self.totalCount = tests.count;
    self.runningIndex = 0;
    [self.tableView reloadData];

    __weak typeof(self) weakSelf = self;
    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        for (NSUInteger i = 0; i < tests.count; i++) {
            __strong typeof(weakSelf) strongSelf = weakSelf;
            if (!strongSelf || strongSelf.isExiting) break;
            @autoreleasepool {
                DYYYSelfTestResult *result = nil;
                @try {
                    result = tests[i]();
                } @catch (NSException *e) {
                    result = DYYYMakeResult(@"检测异常", @"exception", @"基础", DYYYSelfTestStatusFail,
                                            [NSString stringWithFormat:@"%@", e.reason]);
                }
                if (!result) {
                    result = DYYYMakeResult(@"检测异常", @"exception", @"基础", DYYYSelfTestStatusFail, @"返回空结果");
                }
                dispatch_async(dispatch_get_main_queue(), ^{
                    __strong typeof(weakSelf) s = weakSelf;
                    if (!s || s.isExiting || s.finished) return;
                    [s.results addObject:result];
                    s.runningIndex = i + 1;
                    s.summaryLabel.text = [NSString stringWithFormat:@"自检中 %lu/%lu",
                                           (unsigned long)s.runningIndex, (unsigned long)s.totalCount];
                    [s.progressView setProgress:(CGFloat)s.runningIndex / (CGFloat)s.totalCount animated:NO];
                    [s scheduleTableRefresh];
                });
            }
        }
        dispatch_async(dispatch_get_main_queue(), ^{
            __strong typeof(weakSelf) s = weakSelf;
            if (!s || s.isExiting || s.finished) return;
            s.finished = YES;
            [s.progressView setProgress:1.0 animated:YES];
            NSUInteger pass = 0, warn = 0, fail = 0, info = 0, enabled = 0;
            for (DYYYSelfTestResult *r in s.results) {
                if (r.status == DYYYSelfTestStatusPass) {
                    pass++;
                    if ([r.detail hasPrefix:@"开 (YES)"]) enabled++;
                } else if (r.status == DYYYSelfTestStatusWarn) warn++;
                else if (r.status == DYYYSelfTestStatusInfo) info++;
                else fail++;
            }
            s.title = @"自检完成";
            s.summaryLabel.text = [NSString stringWithFormat:
                @"✅ %lu / ⚠️ %lu / ❌ %lu / ℹ️ %lu（共 %lu 项，开关开 %lu）",
                (unsigned long)pass, (unsigned long)warn, (unsigned long)fail,
                (unsigned long)info, (unsigned long)s.results.count, (unsigned long)enabled];
            [s rebuildFilteredResults];
            [s.tableView reloadData];
        });
    });
}

#pragma mark - UITableViewDataSource

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    NSUInteger shown = self.searchText.length ? self.filteredResults.count : self.results.count;
    if (shown < self.totalCount && self.searchText.length == 0) return shown + 1;
    return shown;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    static NSString *identifier = @"SelfTestCell";
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:identifier];
    if (!cell) {
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:identifier];
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
    }
    cell.backgroundColor = [UIColor clearColor];
    cell.contentView.backgroundColor = [UIColor clearColor];

    NSArray *source = self.searchText.length ? self.filteredResults : self.results;
    if (indexPath.row < (NSInteger)source.count) {
        DYYYSelfTestResult *result = source[indexPath.row];
        cell.textLabel.text = [NSString stringWithFormat:@"%@ %@  ·  %@",
                               DYYYMarkForStatus(result.status), result.name, result.key];
        cell.detailTextLabel.text = [NSString stringWithFormat:@"[%@] %@", result.section, result.detail];
        cell.detailTextLabel.numberOfLines = 0;
        cell.textLabel.textColor = [UIColor labelColor];
        cell.detailTextLabel.textColor = [UIColor secondaryLabelColor];
        cell.detailTextLabel.font = [UIFont systemFontOfSize:11];
    } else {
        cell.textLabel.text = @"⏳ 检测中…";
        cell.detailTextLabel.text = @"正在执行下一项";
        cell.textLabel.textColor = [UIColor systemOrangeColor];
        cell.detailTextLabel.textColor = [UIColor secondaryLabelColor];
    }
    return cell;
}

@end

#pragma mark - 入口

@implementation DYYYSelfTest

+ (void)presentFromViewController:(UIViewController *)viewController {
    if (!viewController) return;
    DYYYSelfTestViewController *testVC = [[DYYYSelfTestViewController alloc] init];
    UINavigationController *nav = [[UINavigationController alloc] initWithRootViewController:testVC];
    nav.modalPresentationStyle = UIModalPresentationOverFullScreen;
    nav.view.backgroundColor = [UIColor clearColor];
    [viewController presentViewController:nav animated:YES completion:nil];
}

@end
