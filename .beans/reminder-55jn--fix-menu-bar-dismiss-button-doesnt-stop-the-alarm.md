---
# reminder-55jn
title: 'Fix: menu bar Dismiss button doesn''t stop the alarm sound'
status: completed
type: bug
priority: normal
created_at: 2026-04-09T12:17:15Z
updated_at: 2026-04-09T16:16:28Z
---

MeetingRowView's Dismiss button calls monitor.acknowledge(meeting:) directly, which cancels the escalation token but never stops the SoundAlarmChannel. Sound keeps looping.

## Plan

- [x] Make ChannelDispatcher @Observable with isAlarmActive + activeMeetingId
- [x] Add stopAlarm() method to ChannelDispatcher
- [x] Pass dispatcher to StatusItemController and MenuBarView
- [x] Show prominent "Stop Alarm" banner in MenuBarView when isAlarmActive
- [x] Update AppDelegate to wire everything together

## Summary of Changes

- ChannelDispatcher is now @Observable with alarmingMeetingId tracking which meeting's sound alarm is active
- alarmingMeetingId is set when a sound channel fires, cleared on acknowledge/snooze/screenFlash callbacks
- MeetingMonitor.acknowledge now immediately removes the meeting from upcomingMeetings (was waiting up to 60s for next tick)
- StatusItemController and MenuBarView now receive dispatcher + onSnooze callback
- MeetingRowView shows "Stop Alarm" + "Snooze 5 min" buttons when that meeting is the active alarm, replacing the small Dismiss button
