#import "SurfaceApplePlugin.h"
#if TARGET_OS_IOS
#import <UserNotifications/UserNotifications.h>
#endif

SURFACE_APPLE_PLUGIN(notifications, ^(NSString *op, NSDictionary *args, SurfaceCompletion done) {
#if TARGET_OS_IOS
    if (![op isEqualToString:@"show"] || ![args[@"title"] isKindOfClass:NSString.class] ||
        ![args[@"body"] isKindOfClass:NSString.class]) { done(nil, @"Invalid notification"); return; }
    UNUserNotificationCenter *center = UNUserNotificationCenter.currentNotificationCenter;
    [center requestAuthorizationWithOptions:UNAuthorizationOptionAlert | UNAuthorizationOptionSound completionHandler:^(BOOL granted, NSError *error) {
        if (error) { done(nil, error.localizedDescription); return; }
        if (!granted) { done(@NO, nil); return; }
        UNMutableNotificationContent *content = [UNMutableNotificationContent new];
        content.title = args[@"title"];
        content.body = args[@"body"];
        content.sound = UNNotificationSound.defaultSound;
        UNNotificationRequest *request = [UNNotificationRequest requestWithIdentifier:NSUUID.UUID.UUIDString content:content trigger:nil];
        [center addNotificationRequest:request withCompletionHandler:^(NSError *failure) {
            done(failure ? nil : @YES, failure.localizedDescription);
        }];
    }];
#else
    done(nil, @"Local alert notifications unavailable on tvOS");
#endif
})
