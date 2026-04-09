protocol RouterDelegate: AnyObject {
    func router(_ router: EscalationRouter, shouldFire channels: [NotificationChannel], for meeting: Meeting)
}
