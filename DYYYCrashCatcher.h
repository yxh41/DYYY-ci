#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/**
 * DYYY 崩溃日志自动抓取（b39）
 *
 * 仅捕获未捕获的 ObjC 异常（NSException），写入 Documents/DYYY/Logs/Crash_*.txt。
 * 严格不安装 signal()/sigaction()/Mach 异常端口，不抢占宿主与其他 tweak 共用的
 * 进程级信号资源；安装时链式保存并透传宿主原有的 NSUncaughtExceptionHandler。
 */
@interface DYYYCrashCatcher : NSObject

+ (void)install;

// 已保存的崩溃日志文件路径（按文件名升序）
+ (NSArray<NSString *> *)savedLogFilePaths;

// 最新一份崩溃日志的全文，没有则返回 nil
+ (nullable NSString *)latestCrashLogText;

@end

NS_ASSUME_NONNULL_END
