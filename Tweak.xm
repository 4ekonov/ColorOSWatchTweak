#import <UIKit/UIKit.h>
#import <objc/message.h>
#import <objc/runtime.h>
#import "Prefs.h"
#import "COCClockView.h"

#pragma clang diagnostic ignored "-Warc-performSelector-leaks"

@interface CSCoverSheetViewController : UIViewController
@end
@interface CSMainPageContentViewController : UIViewController
@end
@interface CSCombinedListViewController : UIViewController
@end
@interface SBUIProudLockIconView : UIView
@end
@interface _UIStatusBarStringView : UILabel
@end

static NSHashTable *COCClocks;   // наши view часов
static NSHashTable *COCHidden;   // скрытые штатные view часов
static NSHashTable *COCLists;    // контроллеры списка уведомлений
static NSHashTable *COCLocks;    // значки замка Face ID
static NSHashTable *COCCarriers; // подписи оператора в строке состояния, которые мы скрыли

static BOOL COCEnabled(void) {
    return COCB(@"enabled", YES);
}


// ---- Замок при разблокировке ---------------------------------------------------------
// Замок — тот же штатный вид, мы его только двигаем; его анимацию (открылся замок и т. д.) не трогаем.
// Единственное, что делаем сами: когда экран блокировки УЖЕ разблокирован и уходит, плавно гасим замок вместе
// с ним, чтобы он не висел над рабочим столом. Пока устройство заблокировано (в том числе сразу после
// Face ID, до свайпа) замок не трогаем вообще.
static NSMapTable *COCLockAlpha;   // замок -> его прозрачность до нашего затухания

static BOOL COCDeviceUILocked(void) {
    Class c = NSClassFromString(@"SBLockScreenManager");
    id m = [c respondsToSelector:@selector(sharedInstance)] ? [c performSelector:@selector(sharedInstance)] : nil;
    if (m && [m respondsToSelector:@selector(isUILocked)]) {
        BOOL (*f)(id, SEL) = (BOOL (*)(id, SEL))objc_msgSend;
        return f(m, @selector(isUILocked));
    }
    return YES;    // не уверены — не вмешиваемся
}

static void COCFadeLocks(BOOL animated) {
    if (!(COCEnabled() && COCB(@"lockInStatusBar", YES))) return;
    if (COCDeviceUILocked()) return;
    for (UIView *l in COCLocks.allObjects) {
        if (!l.window || l.alpha < 0.05) continue;
        if (![COCLockAlpha objectForKey:l]) [COCLockAlpha setObject:@(l.alpha) forKey:l];
        if (!animated) { l.alpha = 0; continue; }
        [UIView animateWithDuration:0.3 delay:0
                            options:UIViewAnimationOptionBeginFromCurrentState | UIViewAnimationOptionAllowUserInteraction | UIViewAnimationOptionCurveEaseOut
                         animations:^{ l.alpha = 0; } completion:nil];
    }
}

// Вернуть прозрачность (экран блокировки снова показан или полностью ушёл) — без анимации
static void COCRestoreLocks(void) {
    for (UIView *l in COCLocks.allObjects) {
        NSNumber *a = [COCLockAlpha objectForKey:l];
        if (!a) continue;
        [COCLockAlpha removeObjectForKey:l];
        [l.layer removeAnimationForKey:@"opacity"];
        [UIView performWithoutAnimation:^{ l.alpha = a.doubleValue; }];
    }
}

// Разбудить привод анимации часов (список уведомлений поменялся / экран показан)
static void COCPoke(void) {
    for (COCClockView *v in COCClocks.allObjects) [v wake];
}

#pragma mark - Установка наших часов

static void COCInstall(UIView *host) {
    if (!host) return;
    for (UIView *v in host.subviews) {
        if ([v isKindOfClass:[COCClockView class]]) return;
    }
    COCClockView *clock = [[COCClockView alloc] initWithFrame:host.bounds];
    clock.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    // Снизу, чтобы уведомления рисовались поверх часов при прокрутке
    [host insertSubview:clock atIndex:0];
    [COCClocks addObject:clock];
    [clock installLongPressOn:host];
}

%group MainPage
%hook CSMainPageContentViewController
- (void)viewDidLoad {
    %orig;
    COCInstall(self.view);
}
%end
%end

// Экран блокировки показывается — часы должны проснуться и сразу встать в нужное состояние
%hook CSCoverSheetViewController
- (void)viewWillAppear:(BOOL)animated {
    %orig;
    [COCClockView registerCoverSheet:self];
    COCRestoreLocks();
    COCPoke();
}
- (void)viewWillDisappear:(BOOL)animated {
    %orig;
    COCFadeLocks(animated);
}
- (void)viewDidDisappear:(BOOL)animated {
    %orig;
    COCRestoreLocks();
}
%end

// Запасной вариант, если класса главной страницы нет
%group Fallback
%hook CSCoverSheetViewController
- (void)viewDidLoad {
    %orig;
    COCInstall(self.view);
}
%end
%end

#pragma mark - Отступы для уведомлений

%hook CSCombinedListViewController
- (void)viewDidLoad {
    %orig;
    [COCLists addObject:self];
    // Подсказка часам, где искать ячейки уведомлений
    [COCClockView registerListView:self.view];
    [COCClockView registerListController:self];
}
- (void)viewDidLayoutSubviews {
    %orig;
    COCPoke();
}
- (UIEdgeInsets)_listViewDefaultContentInsets {
    UIEdgeInsets i = %orig;
    if (COCEnabled()) {
        i.top += COCF(@"notifTop", 0);
        i.bottom += COCF(@"notifBottom", 0);
    }
    return i;
}
%end

#pragma mark - Замок Face ID в строке состояния

static BOOL COCLockBusy;

// Переносим замок влево от выреза на высоту значков строки состояния.
// Центр значков по вертикали ≈ половина верхней безопасной зоны (44 → 22, 47 → 23,5, 59 → 29,5).
static void COCPlaceLock(UIView *lock) {
    if (COCLockBusy || !lock.superview || !lock.window) return;
    if (!(COCEnabled() && COCB(@"lockInStatusBar", YES))) return;
    UIWindow *w = lock.window;
    CGSize ws = w.bounds.size;
    if (ws.width > ws.height) return;                 // горизонтально не трогаем
    CGFloat top = w.safeAreaInsets.top;
    if (top < 30) return;                             // нет выреза — оставляем как есть
    CGPoint target = CGPointMake(ws.width * 0.13, top / 2.0);
    CGPoint p = [lock.superview convertPoint:target fromView:w];
    if (fabs(lock.center.x - p.x) < 0.5 && fabs(lock.center.y - p.y) < 0.5) return;
    COCLockBusy = YES;
    lock.center = p;
    COCLockBusy = NO;
    // Если родитель обрезает по своим границам — замок за пределами пропал бы
    UIView *v = lock.superview;
    for (int i = 0; v && v != w && i < 4; i++, v = v.superview) {
        CGRect r = [lock.superview convertRect:lock.frame toView:v];
        if (v.clipsToBounds && !CGRectContainsRect(v.bounds, r)) v.clipsToBounds = NO;
    }
}

%hook SBUIProudLockIconView
- (void)layoutSubviews {
    %orig;
    [COCLocks addObject:self];
    COCPlaceLock(self);
}
- (void)setCenter:(CGPoint)c {
    %orig;
    COCPlaceLock(self);
}
- (void)setFrame:(CGRect)f {
    %orig;
    COCPlaceLock(self);
}
%end

#pragma mark - Название оператора в строке состояния

// Слева в строке состояния на экране блокировки пишется название сети («Ростелеком») —
// оно лезет на замок. Скрываем текстовую подпись в левой части экрана, кроме времени (есть «:»).
static BOOL COCIsCarrierLabel(UILabel *l) {
    if (!(COCEnabled() && COCB(@"hideCarrier", YES))) return NO;
    UIWindow *w = l.window;
    if (!w || !COCLocks) return NO;
    NSString *t = l.text;
    if (t.length == 0 || [t containsString:@":"]) return NO;
    CGRect r = [l convertRect:l.bounds toView:w];
    return CGRectGetMidX(r) < w.bounds.size.width * 0.42 && CGRectGetMinY(r) < w.safeAreaInsets.top + 20;
}

%hook _UIStatusBarStringView
- (void)layoutSubviews {
    %orig;
    if (COCIsCarrierLabel(self)) {
        [COCCarriers addObject:self];
        self.alpha = 0;
    } else if ([COCCarriers containsObject:self]) {
        [COCCarriers removeObject:self];
        self.alpha = 1;
    }
}
- (void)setAlpha:(CGFloat)a {
    if ([COCCarriers containsObject:self] && COCEnabled() && COCB(@"hideCarrier", YES)) a = 0;
    %orig(a);
}
- (void)setText:(NSString *)t {
    %orig;
    [self setNeedsLayout];
}
%end

#pragma mark - Скрытие штатных часов

// Подменяем layoutSubviews у штатных view времени/даты. Если у класса нет своего
// layoutSubviews — метод добавляется только этому классу (UIView не трогаем).
static void COCHideStock(NSString *className) {
    Class c = NSClassFromString(className);
    if (!c) return;
    SEL sel = @selector(layoutSubviews);
    Method m = class_getInstanceMethod(c, sel);
    if (!m) return;
    IMP orig = method_getImplementation(m);
    IMP imp = imp_implementationWithBlock(^(UIView *s) {
        ((void (*)(id, SEL))orig)(s, sel);
        // Горизонтально с включённым «скрывать часы» наши часы убраны — штатные оставляем
        UIWindow *win = s.window;
        BOOL landOff = COCB(@"landscapeHide", NO) && win && win.bounds.size.width > win.bounds.size.height + 1;
        if (COCEnabled() && COCB(@"hideStock", YES) && !landOff) {
            s.hidden = YES;
            [COCHidden addObject:s];
        } else if ([COCHidden containsObject:s]) {
            s.hidden = NO;
            [COCHidden removeObject:s];
        }
    });
    if (!class_addMethod(c, sel, imp, method_getTypeEncoding(m))) {
        method_setImplementation(m, imp);
    }
}

#pragma mark - Реакция на изменение настроек

static void COCPrefsChanged(CFNotificationCenterRef center, void *observer, CFStringRef name,
                            const void *object, CFDictionaryRef userInfo) {
    CFPreferencesAppSynchronize((__bridge CFStringRef)COC_DOMAIN);
    dispatch_async(dispatch_get_main_queue(), ^{
        for (COCClockView *v in COCClocks.allObjects) [v reloadPrefs];
        for (UIView *v in COCHidden.allObjects) [v setNeedsLayout];
        for (UIView *v in COCLocks.allObjects) { COCPlaceLock(v); [v.superview setNeedsLayout]; }
        for (UIView *v in COCCarriers.allObjects) [v setNeedsLayout];
        for (UIViewController *vc in COCLists.allObjects) {
            SEL s = NSSelectorFromString(@"_updateListViewContentInset");
            if ([vc respondsToSelector:s]) [vc performSelector:s];
            [vc.view setNeedsLayout];
        }
    });
}

%ctor {
    @autoreleasepool {
        if (![[NSProcessInfo processInfo].processName isEqualToString:@"SpringBoard"]) return;

        COCClocks = [NSHashTable weakObjectsHashTable];
        COCHidden = [NSHashTable weakObjectsHashTable];
        COCLists  = [NSHashTable weakObjectsHashTable];
        COCLocks  = [NSHashTable weakObjectsHashTable];
        COCCarriers = [NSHashTable weakObjectsHashTable];
        COCLockAlpha = [NSMapTable weakToStrongObjectsMapTable];

        %init;
        if (NSClassFromString(@"CSMainPageContentViewController")) {
            %init(MainPage);
        } else {
            %init(Fallback);
        }

        // Кандидаты штатных часов/даты (iOS 15; на iOS 16/17 список уточняется по логам)
        NSArray *stock = @[ @"SBFLockScreenDateView",
                            @"SBFLockScreenDateSubtitleView",
                            @"CSProminentTimeView",
                            @"CSProminentSubtitleDateView" ];
        for (NSString *n in stock) COCHideStock(n);

        CFNotificationCenterAddObserver(CFNotificationCenterGetDarwinNotifyCenter(), NULL,
                                        COCPrefsChanged, CFSTR(COC_NOTIFY), NULL,
                                        CFNotificationSuspensionBehaviorDeliverImmediately);
    }
}
