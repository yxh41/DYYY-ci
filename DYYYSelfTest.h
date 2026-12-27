#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

/**
 * DYYY 一键自检页（b36）
 * 从设置页唤起，实时逐项检测环境与 233 项设置 key 清单，支持搜索与复制报告。
 */
@interface DYYYSelfTest : NSObject

+ (void)presentFromViewController:(UIViewController *)viewController;

@end

NS_ASSUME_NONNULL_END
