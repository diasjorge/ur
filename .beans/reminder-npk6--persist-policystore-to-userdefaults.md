---
# reminder-npk6
title: Persist PolicyStore to UserDefaults
status: todo
type: feature
priority: normal
created_at: 2026-04-09T01:07:17Z
updated_at: 2026-04-09T01:07:17Z
parent: reminder-6nyb
---

PolicyStore is in-memory only. Add Codable conformance to EscalationPolicy, EscalationStep, NotificationChannel and persist globalPolicy + overrides to UserDefaults so settings survive restarts.
