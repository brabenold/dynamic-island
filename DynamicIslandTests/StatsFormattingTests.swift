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

final class StatsFormattingTests: XCTestCase {
    func testPercentageKeepsOneFractionDigit() {
        XCTAssertEqual(StatsFormatting.percentage(0), "0.0%")
        XCTAssertEqual(StatsFormatting.percentage(12.34), "12.3%")
        XCTAssertEqual(StatsFormatting.percentage(99.99), "100.0%")
    }

    func testThroughputPicksMegabyteUnitAtOrAboveOneMegabyte() {
        XCTAssertTrue(StatsFormatting.throughput(1).hasSuffix(" MB/s"))
        XCTAssertTrue(StatsFormatting.throughput(125.5).hasSuffix(" MB/s"))
    }

    func testThroughputPicksKilobyteUnitBelowOneMegabyte() {
        let value = StatsFormatting.throughput(0.5)
        XCTAssertTrue(value.hasSuffix(" KB/s"), "Expected KB/s, got \(value)")
    }

    func testThroughputPicksByteUnitBelowOneKilobyte() {
        let value = StatsFormatting.throughput(1.0 / 1_048_576 * 512)
        XCTAssertTrue(value.hasSuffix(" B/s"), "Expected B/s, got \(value)")
        XCTAssertFalse(value.hasSuffix(" KB/s"))
    }

    func testThroughputReturnsZeroForSubByteRates() {
        XCTAssertEqual(StatsFormatting.throughput(0), "0 B/s")
        XCTAssertEqual(StatsFormatting.throughput(1e-9), "0 B/s")
    }

    func testThroughputTightensPrecisionAsMagnitudeGrows() {
        // Large values collapse to a single fraction digit, small ones keep two.
        XCTAssertEqual(fractionDigits(in: StatsFormatting.throughput(12.345)), 1)
        XCTAssertEqual(fractionDigits(in: StatsFormatting.throughput(1.2345)), 2)
    }

    func testMbPerSecondAlwaysUsesMegabyteUnit() {
        XCTAssertTrue(StatsFormatting.mbPerSecond(0).hasSuffix(" MB/s"))
        XCTAssertEqual(fractionDigits(in: StatsFormatting.mbPerSecond(1.239)), 2)
        XCTAssertEqual(fractionDigits(in: StatsFormatting.mbPerSecond(12.39)), 1)
    }

    func testGigabytesAppendsUnitAndTightensPrecision() {
        XCTAssertTrue(StatsFormatting.gigabytes(4.5).hasSuffix(" GB"))
        XCTAssertEqual(fractionDigits(in: StatsFormatting.gigabytes(1.234)), 2)
        XCTAssertEqual(fractionDigits(in: StatsFormatting.gigabytes(12.34)), 1)
    }

    func testBytesFormatsUsingMegabyteOrGigabyteUnits() {
        let megabytes = StatsFormatting.bytes(64 * 1024 * 1024)
        XCTAssertTrue(megabytes.contains("MB"), "Expected MB unit, got \(megabytes)")

        let gigabytes = StatsFormatting.bytes(16 * 1024 * 1024 * 1024)
        XCTAssertTrue(gigabytes.contains("GB"), "Expected GB unit, got \(gigabytes)")
    }

    func testAbbreviatedDurationUsesAtMostTwoUnits() {
        let duration: TimeInterval = 172_800 + 10_800 + 240 // 2d 3h 4m
        let formatted = StatsFormatting.abbreviatedDuration(duration)
        XCTAssertFalse(formatted.isEmpty)
        XCTAssertNotEqual(formatted, "—")
        XCTAssertTrue(formatted.contains("2"))
        XCTAssertTrue(formatted.contains("3"))
        XCTAssertFalse(formatted.contains("4"))
    }

    /// Counts digits after the decimal separator of the numeric prefix of a formatted value.
    private func fractionDigits(in formatted: String) -> Int {
        let numeric = formatted.prefix { $0.isNumber || $0 == "." || $0 == "," }
        guard let separatorIndex = numeric.lastIndex(where: { $0 == "." || $0 == "," }) else { return 0 }
        return numeric.distance(from: numeric.index(after: separatorIndex), to: numeric.endIndex)
    }
}
