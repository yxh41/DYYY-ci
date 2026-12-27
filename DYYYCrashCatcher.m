#import "DYYYCrashCatcher.h"
#import "DYYYConstants.h"
#import "DYYYPaths.h"

#define DYYY_MAX_CRASH_LOGS 5

static NSUncaughtExceptionHandler *gDYYYPreviousExceptionHandler = NULL;
static volatile BOOL gDYYYCrashHandling = NO;

static NSString *DYYYCrashLogDirectory(void) {
    NSString *dir = [DYYYPaths logsDir];
    [[NSFileManager defaultManager] createDirectoryAtPath:dir withIntermediateDirectories:YES attributes:nil error:nil];
    return dir;
}

static void DYYYCleanupOldCrashLogs(void) {
    NSFileManager *fm = [NSFileManager defaultManager];
    NSString *dir = DYYYCrashLogDirectory();
    NSArray<NSString *> *files = [fm contentsOfDirectoryAtPath:dir error:nil];
    NSMutableArray<NSString *> *crashNames = [NSMutableArray array];
    for (NSString *name in files) {
        if ([name hasPrefix:@"Crash_"] && [name hasSuffix:@".txt"]) {
            [crashNames addObject:name];
        }
    }
    if (crashNames.count <= DYYY_MAX_CRASH_LOGS) return;
    [crashNames sortUsingSelector:@selector(compare:)];
    NSUInteger removeCount = crashNames.count - DYYY_MAX_CRASH_LOGS;
    for (NSUInteger i = 0; i < removeCount; i++) {
        [fm removeItemAtPath:[dir stringByAppendingPathComponent:crashNames[i]] error:nil];
    }
}

static void DYYYUncaughtExceptionHandler(NSException *exception) {
    if (gDYYYCrashHandling) return;
    gDYYYCrashHandling = 1;

    @try {
        NSString *dir = DYYYCrashLogDirectory();
        NSDate *now = [NSDate date];
        long long micros = (long long)([now timeIntervalSince1970] * 1000000.0);
        NSString *name = [NSString stringWithFormat:@"Crash_%lld.txt", micros];
        NSString *path = [dir stringByAppendingPathComponent:name];

        NSArray<NSString *> *stack = [exception callStackSymbols];
        NSString *stackText = stack.count ? [stack componentsJoinedByString:@"\n"] : @"(无调用栈)";
        NSString *userInfo = exception.userInfo ? [exception.userInfo description] : @"(无)";
        NSString *content = [NSString stringWithFormat:
            @"===== DYYY 崩溃日志 =====\n"
            @"时间: %@ (unix %lld)\n"
            @"插件版本: %@\n"
            @"bundleID: %@\n"
            @"进程: %@\n"
            @"系统: %@\n"
            @"异常名: %@\n"
            @"原因: %@\n"
            @"userInfo: %@\n"
            @"\n调用栈:\n%@\n"
            @"\n说明: 本日志仅捕获未捕获 ObjC 异常；致命信号不接管，"
            @"此类崩溃请查看系统 .ips 崩溃报告。\n",
            now, micros, DYYY_VERSION,
            [[NSBundle mainBundle] bundleIdentifier] ?: @"未知",
            [[NSProcessInfo processInfo] processName] ?: @"未知",
            [[NSProcessInfo processInfo] operatingSystemVersionString] ?: @"未知",
            exception.name ?: @"(未知)",
            exception.reason ?: @"(无原因)",
            userInfo, stackText];
        [content writeToFile:path atomically:YES encoding:NSUTF8StringEncoding error:nil];
        DYYYCleanupOldCrashLogs();
    } @catch (NSException *ignored) {
        // 崩溃现场写日志失败则放弃，绝不引发二次崩溃
        (void)ignored;
    }

    // 链式交还宿主 / 其他 SDK 原有的异常处理器；为 NULL 时直接返回，由系统正常 terminate
    NSUncaughtExceptionHandler *previous = gDYYYPreviousExceptionHandler;
    if (previous) {
        previous(exception);
    }
}

@implementation DYYYCrashCatcher

+ (void)install {
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        DYYYCleanupOldCrashLogs();
        gDYYYPreviousExceptionHandler = NSGetUncaughtExceptionHandler();
        NSSetUncaughtExceptionHandler(&DYYYUncaughtExceptionHandler);
    });
}

+ (NSArray<NSString *> *)savedLogFilePaths {
    NSFileManager *fm = [NSFileManager defaultManager];
    NSString *dir = DYYYCrashLogDirectory();
    NSArray<NSString *> *files = [fm contentsOfDirectoryAtPath:dir error:nil];
    NSMutableArray<NSString *> *crashNames = [NSMutableArray array];
    for (NSString *name in files) {
        if ([name hasPrefix:@"Crash_"] && [name hasSuffix:@".txt"]) {
            [crashNames addObject:name];
        }
    }
    [crashNames sortUsingSelector:@selector(compare:)];
    NSMutableArray<NSString *> *paths = [NSMutableArray array];
    for (NSString *name in crashNames) {
        [paths addObject:[dir stringByAppendingPathComponent:name]];
    }
    return paths;
}

+ (nullable NSString *)latestCrashLogText {
    NSArray<NSString *> *paths = [self savedLogFilePaths];
    if (paths.count == 0) return nil;
    return [NSString stringWithContentsOfFile:paths.lastObject encoding:NSUTF8StringEncoding error:nil];
}

@end
