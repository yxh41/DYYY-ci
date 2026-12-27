#import "DYYYPaths.h"

@implementation DYYYPaths

#pragma mark - 目录定义

+ (NSString *)documentsDir {
    return NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES).firstObject
               ?: NSHomeDirectory();
}

+ (NSString *)dyyyRootDir {
    return [[self documentsDir] stringByAppendingPathComponent:@"DYYY"];
}

+ (NSString *)iconsDir {
    return [[self dyyyRootDir] stringByAppendingPathComponent:@"Icons"];
}

+ (NSString *)abTestDir {
    return [[self dyyyRootDir] stringByAppendingPathComponent:@"ABTest"];
}

+ (NSString *)backupDir {
    return [[self dyyyRootDir] stringByAppendingPathComponent:@"Backup"];
}

+ (NSString *)dataDir {
    return [[self dyyyRootDir] stringByAppendingPathComponent:@"Data"];
}

+ (NSString *)tempDir {
    NSString *tmp = NSTemporaryDirectory() ?: @"/tmp";
    return [tmp stringByAppendingPathComponent:@"DYYY"];
}

+ (NSString *)logsDir {
    return [[self tempDir] stringByAppendingPathComponent:@"Logs"];
}

#pragma mark - 读取路径解析（新路径优先，旧路径回退）

+ (NSString *)resolveFile:(NSString *)fileName inNewDir:(NSString *)newDir {
    NSFileManager *fm = [NSFileManager defaultManager];
    NSString *newPath = [newDir stringByAppendingPathComponent:fileName];
    if ([fm fileExistsAtPath:newPath]) {
        return newPath;
    }
    NSString *legacyPath = [[self dyyyRootDir] stringByAppendingPathComponent:fileName];
    if ([fm fileExistsAtPath:legacyPath]) {
        return legacyPath;
    }
    [fm createDirectoryAtPath:newDir withIntermediateDirectories:YES attributes:nil error:nil];
    return newPath;
}

+ (NSString *)pathForIconFile:(NSString *)fileName {
    return [self resolveFile:fileName inNewDir:[self iconsDir]];
}

+ (NSString *)pathForABTestFile:(NSString *)fileName {
    return [self resolveFile:fileName inNewDir:[self abTestDir]];
}

+ (NSString *)pathForDataFile:(NSString *)fileName {
    return [self resolveFile:fileName inNewDir:[self dataDir]];
}

#pragma mark - 旧文件一次性迁移

+ (void)ensureDirectories {
    NSFileManager *fm = [NSFileManager defaultManager];
    for (NSString *dir in @[[self dyyyRootDir], [self iconsDir], [self abTestDir],
                            [self backupDir], [self dataDir], [self tempDir], [self logsDir]]) {
        [fm createDirectoryAtPath:dir withIntermediateDirectories:YES attributes:nil error:nil];
    }
}

+ (void)moveIfNeededFrom:(NSString *)oldPath to:(NSString *)newPath {
    NSFileManager *fm = [NSFileManager defaultManager];
    if (![fm fileExistsAtPath:oldPath] || [fm fileExistsAtPath:newPath]) {
        return;
    }
    [fm moveItemAtPath:oldPath toPath:newPath error:nil];
}

+ (void)runLegacyMigrationIfNeeded {
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        [self ensureDirectories];
        NSFileManager *fm = [NSFileManager defaultManager];
        NSString *root = [self dyyyRootDir];
        NSArray<NSString *> *rootFiles = [fm contentsOfDirectoryAtPath:root error:nil];

        for (NSString *name in rootFiles) {
            NSString *oldPath = [root stringByAppendingPathComponent:name];
            BOOL isDir = NO;
            if (![fm fileExistsAtPath:oldPath isDirectory:&isDir] || isDir) {
                continue;
            }
            NSString *ext = name.pathExtension.lowercaseString;
            if ([@[@"png", @"gif", @"jpg", @"jpeg"] containsObject:ext]) {
                [self moveIfNeededFrom:oldPath to:[[self iconsDir] stringByAppendingPathComponent:name]];
            } else if ([name hasPrefix:@"abtest_"] && [ext isEqualToString:@"json"]) {
                [self moveIfNeededFrom:oldPath to:[[self abTestDir] stringByAppendingPathComponent:name]];
            } else if ([name hasPrefix:@"DYYY_Backup_"] && [ext isEqualToString:@"json"]) {
                [self moveIfNeededFrom:oldPath to:[[self backupDir] stringByAppendingPathComponent:name]];
            } else if ([ext isEqualToString:@"json"]) {
                [self moveIfNeededFrom:oldPath to:[[self dataDir] stringByAppendingPathComponent:name]];
            }
        }

        // 旧运行日志目录 NSTemporaryDirectory()/DYYYLogs → tempDir/Logs
        NSString *legacyLogs = [NSTemporaryDirectory() stringByAppendingPathComponent:@"DYYYLogs"];
        NSArray<NSString *> *logFiles = [fm contentsOfDirectoryAtPath:legacyLogs error:nil];
        for (NSString *name in logFiles) {
            NSString *oldPath = [legacyLogs stringByAppendingPathComponent:name];
            NSString *newPath = [[self logsDir] stringByAppendingPathComponent:name];
            if (![fm fileExistsAtPath:newPath]) {
                [fm moveItemAtPath:oldPath toPath:newPath error:nil];
            } else {
                [fm removeItemAtPath:oldPath error:nil];
            }
        }
        NSArray<NSString *> *remainingLogs = [fm contentsOfDirectoryAtPath:legacyLogs error:nil];
        if (remainingLogs.count == 0) {
            [fm removeItemAtPath:legacyLogs error:nil];
        }
    });
}

@end
