#import <UIKit/UIKit.h>

// THU NGHIEM: chay trong tien trinh "pointeruid" (tien trinh ve con tro chuot).
// Muc dich: kiem tra xem co an duoc con tro khong. Chua chon app, chua tat/bat theo game.

static void logLine(NSString *s) {
    NSArray *paths = @[@"/var/tmp/pointerhide.log", @"/var/mobile/pointerhide.log", @"/tmp/pointerhide.log"];
    for (NSString *p in paths) {
        NSFileHandle *h = [NSFileHandle fileHandleForWritingAtPath:p];
        if (!h) {
            [@"" writeToFile:p atomically:YES encoding:NSUTF8StringEncoding error:nil];
            h = [NSFileHandle fileHandleForWritingAtPath:p];
        }
        if (h) {
            [h seekToEndOfFile];
            [h writeData:[[s stringByAppendingString:@"\n"] dataUsingEncoding:NSUTF8StringEncoding]];
            [h closeFile];
            return;
        }
    }
}

%hook UIWindow
- (void)setAlpha:(CGFloat)a {
    %orig(0.0);
}
- (void)layoutSubviews {
    %orig;
    self.layer.opacity = 0.0;
}
%end

%ctor {
    logLine([NSString stringWithFormat:@"loaded in %@", NSProcessInfo.processInfo.processName]);
    dispatch_async(dispatch_get_main_queue(), ^{
        [NSTimer scheduledTimerWithTimeInterval:0.5 repeats:YES block:^(NSTimer *t) {
            UIApplication *app = UIApplication.sharedApplication;
            if (!app) return;
            for (UIWindow *w in app.windows) {
                w.layer.opacity = 0.0;
            }
        }];
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 3 * NSEC_PER_SEC), dispatch_get_main_queue(), ^{
            UIApplication *app = UIApplication.sharedApplication;
            NSMutableString *s = [NSMutableString stringWithFormat:@"UIApplication=%@ windows=%lu:", app ? @"yes" : @"no", (unsigned long)app.windows.count];
            for (UIWindow *w in app.windows) [s appendFormat:@" %@", NSStringFromClass([w class])];
            logLine(s);
        });
    });
}
