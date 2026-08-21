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

final class CPUMetricsTests: XCTestCase {
    func testZeroBreakdownIsFullyIdle() {
        XCTAssertEqual(CPULoadBreakdown.zero.activeUsage, 0)
        XCTAssertEqual(CPULoadBreakdown.zero.idle, 100)
    }

    func testActiveUsageSumsUserAndSystem() {
        let breakdown = CPULoadBreakdown(user: 20, system: 15, idle: 65)
        XCTAssertEqual(breakdown.activeUsage, 35, accuracy: 0.0001)
    }

    func testActiveUsageIsClampedToPercentageRange() {
        XCTAssertEqual(CPULoadBreakdown(user: 80, system: 80, idle: 0).activeUsage, 100)
        XCTAssertEqual(CPULoadBreakdown(user: -30, system: -30, idle: 100).activeUsage, 0)
    }

    func testNormalizedSegmentsSumToOne() {
        let segments = CPULoadBreakdown(user: 30, system: 20, idle: 50).normalizedSegments
        XCTAssertEqual(segments.user, 0.3, accuracy: 0.0001)
        XCTAssertEqual(segments.system, 0.2, accuracy: 0.0001)
        XCTAssertEqual(segments.idle, 0.5, accuracy: 0.0001)
        XCTAssertEqual(segments.user + segments.system + segments.idle, 1, accuracy: 0.0001)
    }

    func testNormalizedSegmentsAreScaleInvariant() {
        let small = CPULoadBreakdown(user: 1, system: 1, idle: 2).normalizedSegments
        let large = CPULoadBreakdown(user: 25, system: 25, idle: 50).normalizedSegments
        XCTAssertEqual(small.user, large.user, accuracy: 0.0001)
        XCTAssertEqual(small.idle, large.idle, accuracy: 0.0001)
    }

    func testNormalizedSegmentsSurviveAnAllZeroBreakdown() {
        let segments = CPULoadBreakdown(user: 0, system: 0, idle: 0).normalizedSegments
        XCTAssertEqual(segments.user, 0)
        XCTAssertEqual(segments.system, 0)
        XCTAssertEqual(segments.idle, 0)
    }

    func testNormalizedSegmentsClampNegativeValues() {
        let segments = CPULoadBreakdown(user: -10, system: 10, idle: 100).normalizedSegments
        XCTAssertEqual(segments.user, 0)
        XCTAssertGreaterThan(segments.idle, 0)
    }

    func testLoadAverageZeroIsAllZeroes() {
        XCTAssertEqual(LoadAverage.zero, LoadAverage(oneMinute: 0, fiveMinutes: 0, fifteenMinutes: 0))
    }
}
