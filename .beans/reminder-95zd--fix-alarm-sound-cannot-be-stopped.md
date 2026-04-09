---
# reminder-95zd
title: 'Fix: alarm sound cannot be stopped'
status: completed
type: bug
priority: normal
created_at: 2026-04-09T12:02:41Z
updated_at: 2026-04-09T12:08:17Z
---

Two issues prevent users from stopping the alarm sound:
1. ScreenFlashChannel timeout calls dismiss() but never stops the sound — if user misses the 10s flash window, sound loops forever
2. No dismissal UI for the first ~3 minutes (screen flash fires 180s after first sound; notifications have no action buttons)

## Summary of Changes

- **ScreenFlashChannel.swift**: Fixed timeout handler to call `onAcknowledge()` after dismissing windows. The guard `!overlayWindows.isEmpty` prevents double-acknowledgment if user already clicked a button.
- **SystemNotificationChannel.swift**: Added `categoryIdentifier` and `userInfo[meetingId]` so notifications carry action buttons.
- **ChannelDispatcher.swift**: Added `handleAcknowledge(meetingId:)` and `handleSnooze(meetingId:)` methods that stop the sound and forward to the monitor.
- **AppDelegate.swift**: Registered `MEETING_REMINDER` category with "I'm Joining" and "Snooze 5 min" actions; set as `UNUserNotificationCenterDelegate` to route notification actions to the dispatcher.
