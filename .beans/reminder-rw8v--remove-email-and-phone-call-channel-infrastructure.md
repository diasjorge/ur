---
# reminder-rw8v
title: Remove email and phone call channel infrastructure
status: completed
type: task
priority: normal
created_at: 2026-04-09T16:20:17Z
updated_at: 2026-04-09T16:20:59Z
---

Remove EmailChannel, PhoneCallChannel, and their dispatcher cases since these channels are no longer in the default policy and have no UI. Email only opens Mail.app with no useful effect; phone calls only work via FaceTime/Handoff which is too limited.

## Summary of Changes

- Removed  and  cases from  enum
- Removed email and phone call dispatch from 
- Deleted  and 
- Removed email/phone call cases from  in 
