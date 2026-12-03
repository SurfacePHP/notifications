# SurfacePHP Notifications

Optional MIT-licensed Android plugin for immediate, local notifications.

```sh
composer require surfacephp/notifications
```

From a foreground app action:

```php
use Surface\Notifications\Notifications;

Notifications::show('Reminder', 'Your task is ready.')->then(
    fn ($posted) => print 'Notification posted',
    fn ($error) => print $error->getMessage(),
);
```

Call the operation from an explicit foreground user action. On Android 13+
the plugin requests `POST_NOTIFICATIONS` through the system dialog if necessary. Notifications use
the **Local notifications** channel. Cancellation and permission denial
resolve to `false`. Disabled notifications and operational errors reject the request.

A successful result is `true`, meaning the notification was submitted to
Android. Delivery visibility depends on system notification settings.
There is no remote push, scheduled delivery, or background service.
This plugin requires a packaged Android app with the plugin installed.
