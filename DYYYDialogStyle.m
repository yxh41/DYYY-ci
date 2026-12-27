#import "DYYYDialogStyle.h"

@implementation DYYYDialogStyle

+ (CGFloat)cardWidth {
    CGFloat w = UIScreen.mainScreen.bounds.size.width;
    return MIN(w * 0.85, 340.0);
}

+ (CGFloat)contentOffsetX {
    return ([self cardWidth] - 300.0) / 2.0;
}

+ (UIColor *)dimColor {
    return [UIColor colorWithWhite:0 alpha:0.6];
}

+ (UIColor *)cardColor {
    if (@available(iOS 13.0, *)) {
        return [UIColor systemBackgroundColor];
    }
    return [UIColor whiteColor];
}

+ (UIColor *)titleColor {
    if (@available(iOS 13.0, *)) {
        return [UIColor labelColor];
    }
    return [UIColor colorWithRed:45 / 255.0 green:47 / 255.0 blue:56 / 255.0 alpha:1.0];
}

+ (UIColor *)secondaryColor {
    if (@available(iOS 13.0, *)) {
        return [UIColor secondaryLabelColor];
    }
    return [UIColor colorWithRed:124 / 255.0 green:124 / 255.0 blue:130 / 255.0 alpha:1.0];
}

+ (UIColor *)separatorColor {
    if (@available(iOS 13.0, *)) {
        return [UIColor systemGray3Color];
    }
    return [UIColor colorWithRed:200 / 255.0 green:200 / 255.0 blue:200 / 255.0 alpha:0.6];
}

+ (UIColor *)accentColor {
    return [UIColor colorWithRed:11 / 255.0 green:223 / 255.0 blue:154 / 255.0 alpha:1.0];
}

+ (void)applyDim:(UIView *)root {
    // 初始全透明，show 动画渐变到 0.6 黑遮罩
    root.backgroundColor = [UIColor colorWithWhite:0 alpha:0.0];
}

+ (void)applyCard:(UIView *)card {
    card.backgroundColor = [self cardColor];
    card.layer.cornerRadius = 20.0;
    card.layer.masksToBounds = YES;
    card.alpha = 0.0;
    card.transform = CGAffineTransformMakeScale(0.8, 0.8);
}

+ (void)applyTitle:(UILabel *)label {
    label.font = [UIFont systemFontOfSize:20 weight:UIFontWeightBold];
    label.textColor = [self titleColor];
    label.textAlignment = NSTextAlignmentCenter;
}

+ (UIButton *)buttonWithTitle:(NSString *)title primary:(BOOL)primary target:(id)target action:(SEL)action {
    UIButton *button = [UIButton buttonWithType:UIButtonTypeSystem];
    [button setTitle:title forState:UIControlStateNormal];
    [button.titleLabel setFont:[UIFont systemFontOfSize:16 weight:UIFontWeightSemibold]];
    button.layer.cornerRadius = 12.0;
    button.layer.masksToBounds = YES;
    if (primary) {
        if (@available(iOS 13.0, *)) {
            button.backgroundColor = [UIColor systemBlueColor];
        } else {
            button.backgroundColor = [UIColor colorWithRed:0 green:122 / 255.0 blue:1.0 alpha:1.0];
        }
        [button setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    } else {
        if (@available(iOS 13.0, *)) {
            button.backgroundColor = [UIColor systemGray5Color];
        } else {
            button.backgroundColor = [UIColor colorWithRed:230 / 255.0 green:230 / 255.0 blue:230 / 255.0 alpha:1.0];
        }
        [button setTitleColor:[self titleColor] forState:UIControlStateNormal];
    }
    [button addTarget:target action:action forControlEvents:UIControlEventTouchUpInside];
    return button;
}

+ (void)layoutDualButtonsIn:(UIView *)container cancel:(UIButton *)cancel confirm:(UIButton *)confirm {
    CGFloat cardW = [self cardWidth];
    container.frame = CGRectMake(0, container.frame.origin.y, cardW, 80.0);
    CGFloat btnW = (cardW - 40.0 - 12.0) / 2.0;
    cancel.frame = CGRectMake(20.0, 15.0, btnW, 50.0);
    confirm.frame = CGRectMake(20.0 + btnW + 12.0, 15.0, btnW, 50.0);
}

+ (void)layoutSingleButtonIn:(UIView *)container button:(UIButton *)button {
    CGFloat cardW = [self cardWidth];
    container.frame = CGRectMake(0, container.frame.origin.y, cardW, 80.0);
    button.frame = CGRectMake(20.0, 15.0, cardW - 40.0, 50.0);
}

+ (void)finalizeCard:(UIView *)card titleLabel:(UILabel *)titleLabel buttonContainer:(UIView *)buttonContainer {
    CGFloat cardW = [self cardWidth];
    CGFloat dx = [self contentOffsetX];
    if (titleLabel && ![card viewWithTag:999]) {
        UIView *titleSep = [[UIView alloc] initWithFrame:CGRectMake(0, CGRectGetMaxY(titleLabel.frame) + 8.0, cardW, 0.5)];
        titleSep.backgroundColor = [self separatorColor];
        titleSep.tag = 999;
        [card insertSubview:titleSep atIndex:0];
    }
    for (UIView *v in card.subviews) {
        if (v == buttonContainer) {
            v.frame = CGRectMake(0, v.frame.origin.y, cardW, 80.0);
        } else if (v.frame.size.height <= 1.0 && v.frame.size.width >= 299.0) {
            // 全宽分割线拉齐卡片宽度
            v.frame = CGRectMake(0, v.frame.origin.y, cardW, v.frame.size.height);
        } else {
            // 原 300 宽内容区整体居中偏移
            v.frame = CGRectOffset(v.frame, dx, 0);
        }
    }
    card.frame = CGRectMake(0, 0, cardW, CGRectGetMaxY(buttonContainer.frame) + 10.0);
    card.center = CGPointMake(UIScreen.mainScreen.bounds.size.width / 2.0,
                              UIScreen.mainScreen.bounds.size.height / 2.0);
}

+ (void)showRoot:(UIView *)root card:(UIView *)card completion:(nullable void (^)(void))completion {
    [UIView animateWithDuration:0.25
                     animations:^{
                       root.backgroundColor = [self dimColor];
                       card.alpha = 1.0;
                       card.transform = CGAffineTransformIdentity;
                     }
                     completion:^(BOOL finished) {
                       if (completion) completion();
                     }];
}

+ (void)dismissRoot:(UIView *)root card:(UIView *)card completion:(nullable void (^)(void))completion {
    [UIView animateWithDuration:0.2
                     animations:^{
                       root.backgroundColor = [UIColor colorWithWhite:0 alpha:0.0];
                       card.alpha = 0.0;
                       card.transform = CGAffineTransformMakeScale(0.8, 0.8);
                     }
                     completion:^(BOOL finished) {
                       if (completion) completion();
                       [root removeFromSuperview];
                     }];
}

@end
