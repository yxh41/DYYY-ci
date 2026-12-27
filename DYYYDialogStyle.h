#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

/**
 * DYYY 弹窗统一视觉风格（b40）
 * 参照 pxx 自定义数据弹窗：0.6 黑遮罩 + 85% 宽 20pt 圆角卡片 + 20pt 粗标题 +
 * 0.5pt 分割线 + 12pt 圆角灰/蓝双按钮 + 缩放淡入动画。
 * 仅负责样式，不接管任何弹出/回调逻辑。
 */
@interface DYYYDialogStyle : NSObject

+ (CGFloat)cardWidth;
+ (CGFloat)contentOffsetX;
+ (UIColor *)dimColor;
+ (UIColor *)cardColor;
+ (UIColor *)titleColor;
+ (UIColor *)secondaryColor;
+ (UIColor *)separatorColor;
+ (UIColor *)accentColor;

+ (void)applyDim:(UIView *)root;
+ (void)applyCard:(UIView *)card;
+ (void)applyTitle:(UILabel *)label;

+ (UIButton *)buttonWithTitle:(NSString *)title primary:(BOOL)primary target:(id)target action:(SEL)action;
+ (void)layoutDualButtonsIn:(UIView *)container cancel:(UIButton *)cancel confirm:(UIButton *)confirm;
+ (void)layoutSingleButtonIn:(UIView *)container button:(UIButton *)button;

// 内容区（原 300 宽坐标）居中偏移、全宽分割线/按钮容器拉齐卡片宽度、卡片高度与居中收尾
+ (void)finalizeCard:(UIView *)card titleLabel:(UILabel *)titleLabel buttonContainer:(UIView *)buttonContainer;

+ (void)showRoot:(UIView *)root card:(UIView *)card completion:(nullable void (^)(void))completion;
+ (void)dismissRoot:(UIView *)root card:(UIView *)card completion:(nullable void (^)(void))completion;

@end

NS_ASSUME_NONNULL_END
