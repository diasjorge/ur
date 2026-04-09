---
# reminder-55jn
title: 'Fix: menu bar Dismiss button doesn''t stop the alarm sound'
status: in-progress
type: bug
created_at: 2026-04-09T12:17:15Z
updated_at: 2026-04-09T12:17:15Z
---

MeetingRowView's Dismiss button calls monitor.acknowledge(meeting:) directly, which cancels the escalation token but never stops the SoundAlarmChannel. Sound keeps looping.
