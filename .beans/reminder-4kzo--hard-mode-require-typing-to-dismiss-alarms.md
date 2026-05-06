---
# reminder-4kzo
title: 'Hard mode: require typing to dismiss alarms'
status: completed
type: feature
priority: normal
created_at: 2026-05-06T12:18:32Z
updated_at: 2026-05-06T12:21:55Z
---

When hard mode is enabled, stop/snooze buttons are replaced with a text field. User must type the meeting title to dismiss the alarm. No snooze available. Notification action buttons are hidden.

## Summary of Changes

- **PolicyStore**: Added `hardModeEnabled` bool setting, persisted to UserDefaults
- **SettingsView**: Added Hard Mode toggle with description
- **MenuBarView**: In hard mode, alarming rows show a text field requiring the meeting name instead of Stop/Snooze buttons
- **AcknowledgmentView**: In hard mode, full-screen overlay shows text field instead of buttons, auto-focused
- **ScreenFlashChannel**: Passes hard mode flag, disables auto-dismiss timer in hard mode
- **ChannelDispatcher**: Passes policyStore/hardMode to notification and screen flash channels
- **SystemNotificationChannel**: Uses action-less notification category in hard mode
- **AppDelegate**: Registers second notification category (MEETING_REMINDER_HARD) with no actions
