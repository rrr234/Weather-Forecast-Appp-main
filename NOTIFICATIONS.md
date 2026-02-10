# Local Notifications Integration

This document describes how to use the local notifications feature in the Weather Forecast App.

## Overview

The app now includes the `flutter_local_notifications` package which provides local notifications support for **Android and iOS**. Note that Web is not supported.

## Setup

### Dependencies Added

- `flutter_local_notifications: ^16.3.0` - Main notifications package
- `timezone: ^0.9.3` - For scheduled notifications support

### Platform Configuration

#### Android
- Added `POST_NOTIFICATIONS` permission to `AndroidManifest.xml`
- Notifications are configured with default channel "Default Notifications"

#### iOS
- Notifications are initialized with alert, badge, and sound permissions
- Users will be prompted to grant notification permissions on first app launch

## Usage

### 1. Show Immediate Notification

```dart
import 'notification_service.dart';

NotificationService().showNotification(
  id: 1,
  title: 'Notification Title',
  body: 'Notification body text',
  payload: 'optional_payload', // Optional
);
```

### 2. Schedule a Delayed Notification

```dart
final scheduledTime = DateTime.now().add(Duration(seconds: 5));

NotificationService().scheduleNotification(
  id: 2,
  title: 'Scheduled Title',
  body: 'This notification appears later',
  scheduledDateTime: scheduledTime,
  payload: 'optional_payload', // Optional
);
```

### 3. Cancel a Specific Notification

```dart
NotificationService().cancelNotification(1);
```

### 4. Cancel All Notifications

```dart
NotificationService().cancelAllNotifications();
```

## NotificationService Class

The `NotificationService` is a singleton that handles all notification operations:

- `initNotifications()` - Initializes the notification system (called in main.dart)
- `showNotification()` - Shows an immediate notification
- `scheduleNotification()` - Schedules a notification for a specific time
- `cancelNotification(id)` - Cancels a specific notification
- `cancelAllNotifications()` - Cancels all pending notifications
- `onDidReceiveNotificationResponse()` - Handles notification taps

## Example Implementation

See [lib/home_screen.dart](lib/home_screen.dart) for example usage with buttons to:
- Send an immediate notification
- Send a delayed notification (5 seconds)

## Permission Handling

### iOS
The app requests notification permissions on startup. Users will see a system prompt.

### Android
The `POST_NOTIFICATIONS` permission is automatically handled by Android 12 and above. For Android 11 and below, notifications are sent without runtime permission requests.

## Notification IDs

Each notification must have a unique ID. This allows you to:
- Cancel specific notifications
- Update existing notifications
- Track notification state

## Notes

- Web platform is NOT supported by `flutter_local_notifications`
- Scheduled notifications require the `timezone` package
- Notifications can include optional payloads for deep linking or custom actions
- The notification service is a singleton, so you can safely call it from anywhere using `NotificationService()`

## Common Patterns

### Weather Alert Notification

```dart
NotificationService().showNotification(
  id: 100,
  title: 'Weather Alert',
  body: 'Heavy rain expected in 2 hours',
  payload: 'weather_alert',
);
```

### Daily Reminder with Scheduling

```dart
final reminderTime = DateTime(
  DateTime.now().year,
  DateTime.now().month,
  DateTime.now().day,
  9, // 9 AM
  0,
);

NotificationService().scheduleNotification(
  id: 101,
  title: 'Daily Reminder',
  body: 'Check the weather forecast',
  scheduledDateTime: reminderTime,
);
```

## Troubleshooting

1. **Notifications not showing on Android**: Ensure the app has the `POST_NOTIFICATIONS` permission granted
2. **Notifications not showing on iOS**: Make sure you authorized notifications when prompted
3. **Scheduled notifications not firing**: Check that the `timezone` package is properly configured
