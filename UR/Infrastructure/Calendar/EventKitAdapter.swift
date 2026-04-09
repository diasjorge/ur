import EventKit
import Observation

@Observable
final class EventKitAdapter {
    private let store = EKEventStore()
    private(set) var isAuthorized = false
    private(set) var calendars: [EKCalendar] = []

    func requestAccess() async throws {
        try await store.requestFullAccessToEvents()
        isAuthorized = EKEventStore.authorizationStatus(for: .event) == .fullAccess
        calendars = store.calendars(for: .event)
    }

    func fetchUpcomingMeetings(within window: TimeInterval, excludingCalendarIDs excludedIDs: Set<String> = []) -> [Meeting] {
        guard isAuthorized else { return [] }
        let now = Date()
        let calendarsToUse: [EKCalendar]? = excludedIDs.isEmpty
            ? nil
            : store.calendars(for: .event).filter { !excludedIDs.contains($0.calendarIdentifier) }
        let predicate = store.predicateForEvents(
            withStart: now,
            end: now.addingTimeInterval(window),
            calendars: calendarsToUse
        )
        return store.events(matching: predicate)
            .filter { !$0.isAllDay }
            .map { event in
                Meeting(
                    id: event.eventIdentifier ?? UUID().uuidString,
                    title: event.title ?? "Untitled",
                    startDate: event.startDate,
                    endDate: event.endDate,
                    calendarName: event.calendar?.title ?? ""
                )
            }
    }
}
