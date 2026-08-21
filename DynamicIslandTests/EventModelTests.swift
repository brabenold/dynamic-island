/*
 * Atoll (DynamicIsland)
 * Copyright (C) 2024-2026 Atoll Contributors
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program. If not, see <https://www.gnu.org/licenses/>.
 */

import AppKit
import XCTest
@testable import Atoll

final class EventModelTests: XCTestCase {
    private let calendar = CalendarModel(
        accountName: "work@example.com",
        id: "calendar-1",
        title: "Work",
        color: .systemBlue,
        isSubscribed: false,
        isReminder: false
    )

    private func event(
        id: String = "event-1",
        start: Date,
        end: Date,
        type: EventType = .event(.accepted),
        participants: [Participant] = [],
        hasRecurrenceRules: Bool = false,
        isAllDay: Bool = false
    ) -> EventModel {
        EventModel(
            id: id,
            start: start,
            end: end,
            title: "Standup",
            location: nil,
            notes: nil,
            url: nil,
            isAllDay: isAllDay,
            type: type,
            calendar: calendar,
            participants: participants,
            timeZone: TimeZone(identifier: "UTC"),
            hasRecurrenceRules: hasRecurrenceRules,
            priority: nil,
            conferenceURL: nil
        )
    }

    func testEventStatusReflectsTheEventWindow() {
        let now = Date()
        let upcoming = event(start: now.addingTimeInterval(600), end: now.addingTimeInterval(1200))
        let inProgress = event(start: now.addingTimeInterval(-600), end: now.addingTimeInterval(600))
        let ended = event(start: now.addingTimeInterval(-1200), end: now.addingTimeInterval(-600))

        XCTAssertEqual(upcoming.eventStatus, .upcoming)
        XCTAssertEqual(inProgress.eventStatus, .inProgress)
        XCTAssertEqual(ended.eventStatus, .ended)
    }

    func testAttendanceFallsBackToUnknownForNonEvents() {
        let now = Date()
        XCTAssertEqual(event(start: now, end: now, type: .event(.maybe)).attendance, .maybe)
        XCTAssertEqual(event(start: now, end: now, type: .birthday).attendance, .unknown)
        XCTAssertEqual(event(start: now, end: now, type: .reminder(completed: false)).attendance, .unknown)
    }

    func testIsMeetingRequiresParticipants() {
        let now = Date()
        XCTAssertFalse(event(start: now, end: now).isMeeting)
        let participant = Participant(name: "Ada", status: .accepted, isOrganizer: true, isCurrentUser: false)
        XCTAssertTrue(event(start: now, end: now, participants: [participant]).isMeeting)
    }

    func testEventTypePredicatesAreMutuallyExclusive() {
        let types: [EventType] = [.event(.pending), .birthday, .reminder(completed: true)]
        for type in types {
            let flags = [type.isEvent, type.isBirthday, type.isReminder].filter { $0 }
            XCTAssertEqual(flags.count, 1, "\(type) matched more than one predicate")
        }
        XCTAssertTrue(EventType.event(.declined).isEvent)
        XCTAssertTrue(EventType.birthday.isBirthday)
        XCTAssertTrue(EventType.reminder(completed: false).isReminder)
    }

    func testAttendanceStatusOrdersAcceptedFirstAndUnknownLast() {
        let sorted: [AttendanceStatus] = [.unknown, .declined, .pending, .maybe, .accepted].sorted()
        XCTAssertEqual(sorted, [.accepted, .maybe, .declined, .pending, .unknown])
    }

    func testCalendarURLForRemindersUsesTheRemindersScheme() {
        let now = Date()
        let reminder = event(id: "reminder-42", start: now, end: now, type: .reminder(completed: false))
        withThirdPartyCalendarDisabled {
            XCTAssertEqual(
                reminder.calendarAppURL()?.absoluteString,
                "x-apple-reminderkit://remcdreminder/reminder-42"
            )
        }
    }

    func testCalendarURLForOneOffEventOmitsTheDateComponent() {
        let now = Date()
        let single = event(id: "abc123", start: now, end: now.addingTimeInterval(60))
        withThirdPartyCalendarDisabled {
            XCTAssertEqual(
                single.calendarAppURL()?.absoluteString,
                "ical://ekevent/abc123?method=show&options=more"
            )
        }
    }

    func testCalendarURLForRecurringEventIncludesTheStartDate() {
        let start = Date(timeIntervalSince1970: 1_700_000_000)
        let recurring = event(id: "abc123", start: start, end: start.addingTimeInterval(60), hasRecurrenceRules: true)
        withThirdPartyCalendarDisabled {
            let urlString = recurring.calendarAppURL()?.absoluteString
            XCTAssertNotNil(urlString)
            XCTAssertTrue(urlString?.hasPrefix("ical://ekevent/2023-11-14T22:13:20+0000/abc123") ?? false, "\(urlString ?? "nil")")
        }
    }

    /// `EventModel.calendarAppURL()` reads the third-party calendar toggle from the shared user
    /// defaults, so pin it to the Apple Calendar path for the duration of the assertion.
    private func withThirdPartyCalendarDisabled(_ body: () -> Void) {
        let key = "enableThirdPartyCalendarApp"
        let previous = UserDefaults.standard.object(forKey: key)
        UserDefaults.standard.set(false, forKey: key)
        defer {
            if let previous {
                UserDefaults.standard.set(previous, forKey: key)
            } else {
                UserDefaults.standard.removeObject(forKey: key)
            }
        }
        body()
    }
}
