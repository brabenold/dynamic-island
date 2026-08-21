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

import XCTest
@testable import Atoll

final class MusicControlButtonTests: XCTestCase {
    func testDefaultLayoutsFillEverySlot() {
        XCTAssertEqual(MusicControlButton.defaultLayout.count, MusicControlButton.slotCount)
        XCTAssertEqual(MusicControlButton.minimalLayout.count, MusicControlButton.slotCount)
    }

    func testPickerOptionsExcludeTheEmptySlot() {
        XCTAssertFalse(MusicControlButton.pickerOptions.contains(.none))
        XCTAssertEqual(Set(MusicControlButton.pickerOptions).count, MusicControlButton.pickerOptions.count)
    }

    func testEveryButtonExceptEmptySlotHasAnIcon() {
        for button in MusicControlButton.allCases where button != .none {
            XCTAssertFalse(button.iconName.isEmpty, "\(button.rawValue) is missing an icon")
            XCTAssertFalse(button.label.isEmpty, "\(button.rawValue) is missing a label")
        }
        XCTAssertTrue(MusicControlButton.none.iconName.isEmpty)
    }

    func testIdentifierMatchesRawValue() {
        for button in MusicControlButton.allCases {
            XCTAssertEqual(button.id, button.rawValue)
        }
    }

    func testOnlyAirPlayIsAppleMusicExclusive() {
        let exclusive = MusicControlButton.allCases.filter(\.isAppleMusicExclusive)
        XCTAssertEqual(exclusive, [.airPlay])
    }

    func testOnlyPlayPausePrefersLargeScale() {
        let large = MusicControlButton.allCases.filter(\.prefersLargeScale)
        XCTAssertEqual(large, [.playPause])
    }

    func testNormalizedKeepsSupportedLayoutUntouched() {
        let layout = MusicControlButton.defaultLayout
        XCTAssertEqual(layout.normalized(allowingMediaOutput: true), layout)
    }

    func testNormalizedClearsMediaOutputWhenUnavailable() {
        let layout: [MusicControlButton] = [.mediaOutput, .trackBackward, .playPause, .trackForward, .mediaOutput]
        XCTAssertEqual(
            layout.normalized(allowingMediaOutput: false),
            [.none, .trackBackward, .playPause, .trackForward, .none]
        )
    }

    func testNormalizedClearsAirPlayWhenAppleMusicIsInactive() {
        let layout: [MusicControlButton] = [.airPlay, .trackBackward, .playPause, .trackForward, .lyrics]
        XCTAssertEqual(
            layout.normalized(allowingMediaOutput: true, isAppleMusicActive: false),
            [.none, .trackBackward, .playPause, .trackForward, .lyrics]
        )
        XCTAssertEqual(layout.normalized(allowingMediaOutput: true, isAppleMusicActive: true), layout)
    }

    func testNormalizedPadsShortLayoutsWithEmptySlots() {
        XCTAssertEqual(
            [MusicControlButton.playPause].normalized(allowingMediaOutput: true),
            [.playPause, .none, .none, .none, .none]
        )
        XCTAssertEqual([MusicControlButton]().normalized(allowingMediaOutput: true).count, MusicControlButton.slotCount)
    }

    func testNormalizedTruncatesOversizedLayouts() {
        let layout: [MusicControlButton] = [.shuffle, .trackBackward, .playPause, .trackForward, .repeatMode, .lyrics, .airPlay]
        let normalized = layout.normalized(allowingMediaOutput: true)
        XCTAssertEqual(normalized, Array(layout.prefix(MusicControlButton.slotCount)))
    }

    func testInitFromAuxiliaryControlMapsEveryCase() {
        XCTAssertEqual(MusicControlButton(auxiliaryControl: .shuffle), .shuffle)
        XCTAssertEqual(MusicControlButton(auxiliaryControl: .repeatMode), .repeatMode)
        XCTAssertEqual(MusicControlButton(auxiliaryControl: .mediaOutput), .mediaOutput)
        XCTAssertEqual(MusicControlButton(auxiliaryControl: .lyrics), .lyrics)
    }

    func testCodableRoundTrip() throws {
        let layout = MusicControlButton.defaultLayout
        let decoded = try JSONDecoder().decode([MusicControlButton].self, from: JSONEncoder().encode(layout))
        XCTAssertEqual(decoded, layout)
    }
}
