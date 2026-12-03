#import <UserNotifications/UserNotifications.h>
#define PLUGIN_ID "notifications"
#include "abi.h"
#include "requests.h"

@interface SurfaceNotificationsDelegate : NSObject <UNUserNotificationCenterDelegate>
@end

@implementation SurfaceNotificationsDelegate
- (void)userNotificationCenter:(UNUserNotificationCenter *)center
      willPresentNotification:(UNNotification *)notification
        withCompletionHandler:(void (^)(UNNotificationPresentationOptions))completionHandler {
    completionHandler(UNNotificationPresentationOptionBanner | UNNotificationPresentationOptionSound);
}
@end

static NSDictionary *dispatch(NSString *operation, NSDictionary *payload) {
    if (!NSThread.isMainThread) return failure(@"Notifications require the app main thread.");
    if ([operation isEqualToString:@"poll"]) return poll_request(payload);
    if (![operation isEqualToString:@"show"]) return failure(@"Unknown notifications operation.");
    NSString *title = text(payload, @"title");
    NSString *body = text(payload, @"body");
    if (!title || !body) return failure(@"Invalid notification text.");
    if (!NSBundle.mainBundle.bundleIdentifier.length) return failure(@"Notifications require an application bundle.");
    UNUserNotificationCenter *center = UNUserNotificationCenter.currentNotificationCenter;
    // The center's delegate is weak; retain our delegate for the app lifetime.
    // Respect a notification delegate already installed by the host.
    static SurfaceNotificationsDelegate *delegate;
    if (!center.delegate) {
        if (!delegate) delegate = [[SurfaceNotificationsDelegate alloc] init];
        center.delegate = delegate;
    }
    NSString *token = begin_request();
    if (!token) return failure(@"Too many uncollected notification requests.");
    @try {
        [center requestAuthorizationWithOptions:UNAuthorizationOptionAlert | UNAuthorizationOptionSound
        completionHandler:^(BOOL granted, NSError *error) {
            if (error || !granted) {
                finish_request(token, error ? failure(@"Notification authorization failed.") : success(@NO));
                return;
            }
            UNMutableNotificationContent *content = [[UNMutableNotificationContent alloc] init];
            content.title = title;
            content.body = body;
            content.sound = UNNotificationSound.defaultSound;
            UNNotificationRequest *request = [UNNotificationRequest requestWithIdentifier:NSUUID.UUID.UUIDString
                content:content trigger:nil];
            [center addNotificationRequest:request withCompletionHandler:^(NSError *error) {
                finish_request(token, error ? failure(@"Cannot schedule notification.") : success(@YES));
            }];
        }];
    } @catch (NSException *exception) {
        finish_request(token, failure(@"Cannot request notification authorization."));
    }
    return success(@{@"request": token});
}
