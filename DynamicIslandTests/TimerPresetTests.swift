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

import SwiftUI
import XCTest
@testable import Atoll

final class TimerPresetTests: XCTestCase {
    func testComponentsSplitDurationIntoHoursMinutesSeconds() {
        let components = TimerPreset.components(for: 3725)
        XCTAssertEqual(components.hours, 1)
        XCTAssertEqual(components.minutes, 2)
        XCTAssertEqual(components.seconds, 5)
    }

    func testComponentsClampNegativeDurationsToZero() {
        let components = TimerPreset.components(for: -120)
        XCTAssertEqual(components.hours, 0)
        XCTAssertEqual(components.minutes, 0)
        XCTAssertEqual(components.seconds, 0)
    }

    func testComponentsTruncateFractionalSeconds() {
        XCTAssertEqual(TimerPreset.components(for: 59.9).seconds, 59)
    }

    func testDurationFromComponentsRoundTrips() {
        let original: TimeInterval = 2 * 3600 + 34 * 60 + 56
        let components = TimerPreset.components(for: original)
        XCTAssertEqual(TimerPreset.duration(from: components), original)
    }

    func testDurationFromComponentsSumsUnits() {
        let components = TimerPreset.DurationComponents(hours: 1, minutes: 30, seconds: 15)
        XCTAssertEqual(TimerPreset.duration(from: components), 5415)
    }

    func testFormattedDurationIncludesHoursOnlyForLongTimers() {
        let short = TimerPreset(name: "Short", duration: 90, colorData: .init(red: 0, green: 0, blue: 0))
        let long = TimerPreset(name: "Long", duration: 3661, colorData: .init(red: 0, green: 0, blue: 0))
        XCTAssertEqual(short.formattedDuration.filter { $0 == ":" }.count, 1)
        XCTAssertEqual(long.formattedDuration.filter { $0 == ":" }.count, 2)
    }

    func testColorDataPreservesComponents() {
        let preset = TimerPreset(
            name: "Focus",
            duration: 60,
            color: Color(red: 0.25, green: 0.5, blue: 0.75, opacity: 0.5)
        )
        XCTAssertEqual(preset.colorData.red, 0.25, accuracy: 0.01)
        XCTAssertEqual(preset.colorData.green, 0.5, accuracy: 0.01)
        XCTAssertEqual(preset.colorData.blue, 0.75, accuracy: 0.01)
        XCTAssertEqual(preset.colorData.alpha, 0.5, accuracy: 0.01)
    }

    func testUpdateColorReplacesStoredColorData() {
        var preset = TimerPreset(name: "Focus", duration: 60, colorData: .init(red: 1, green: 0, blue: 0))
        preset.updateColor(Color(red: 0, green: 0, blue: 1))
        XCTAssertEqual(preset.colorData.red, 0, accuracy: 0.01)
        XCTAssertEqual(preset.colorData.blue, 1, accuracy: 0.01)
    }

    func testCodableRoundTripPreservesIdentityAndPayload() throws {
        let preset = TimerPreset(name: "Deep Work", duration: 2700, colorData: .init(red: 0.1, green: 0.2, blue: 0.3, alpha: 0.4))
        let decoded = try JSONDecoder().decode(TimerPreset.self, from: JSONEncoder().encode(preset))
        XCTAssertEqual(decoded, preset)
        XCTAssertEqual(decoded.id, preset.id)
    }

    func testDefaultPresetsHaveUniqueIdentifiersAndPositiveDurations() {
        let presets = TimerPreset.defaultPresets
        XCTAssertEqual(presets.count, 3)
        XCTAssertEqual(Set(presets.map(\.id)).count, presets.count)
        XCTAssertTrue(presets.allSatisfy { $0.duration > 0 })
        XCTAssertTrue(presets.allSatisfy { !$0.name.isEmpty })
    }
}
