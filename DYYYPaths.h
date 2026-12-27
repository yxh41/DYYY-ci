#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/**
 * DYYY 文件路径集中管理（b37）
 * 插件产生的文件统一归入 Documents/DYYY 分类目录，临时/日志归入系统临时目录。
 * 读取侧提供「新路径优先、旧路径回退」helper，保证老用户存量文件不丢。
 */
@interface DYYYPaths : NSObject

+ (NSString *)documentsDir;
+ (NSString *)dyyyRootDir;    // Documents/DYYY
+ (NSString *)iconsDir;       // Documents/DYYY/Icons（自定义图标/头像）
+ (NSString *)abTestDir;      // Documents/DYYY/ABTest（ABTest 配置 json）
+ (NSString *)backupDir;      // Documents/DYYY/Backup（设置备份 json）
+ (NSString *)dataDir;        // Documents/DYYY/Data（ Ward 等数据文件）
+ (NSString *)tempDir;        // NSTemporaryDirectory()/DYYY（缓存与临时文件）
+ (NSString *)logsDir;        // NSTemporaryDirectory()/DYYY/Logs（运行日志）

// 读取路径解析：新路径存在用新路径，旧路径存在回退旧路径，否则返回新路径并确保目录存在
+ (NSString *)pathForIconFile:(NSString *)fileName;
+ (NSString *)pathForABTestFile:(NSString *)fileName;
+ (NSString *)pathForDataFile:(NSString *)fileName;

// 旧文件一次性迁移（幂等；失败保留原地由读取侧回退）
+ (void)runLegacyMigrationIfNeeded;

@end

NS_ASSUME_NONNULL_END
