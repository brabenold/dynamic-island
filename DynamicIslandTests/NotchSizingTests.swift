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

final class NotchSizingTests: XCTestCase {
    func testRecommendedMinimumWidthGrowsWithTabCount() {
        XCTAssertEqual(recommendedMinimumNotchWidth(forTabCount: 0), 640)
        XCTAssertEqual(recommendedMinimumNotchWidth(forTabCount: 4), 640)
        XCTAssertEqual(recommendedMinimumNotchWidth(forTabCount: 5), 690)
        XCTAssertEqual(recommendedMinimumNotchWidth(forTabCount: 6), 770)
        XCTAssertEqual(recommendedMinimumNotchWidth(forTabCount: 12), 770)
    }

    func testRecommendedMinimumWidthIsMonotonic() {
        let widths = (0...8).map { recommendedMinimumNotchWidth(forTabCount: $0) }
        XCTAssertEqual(widths, widths.sorted())
    }

    func testMaxAllowedNotchWidthFallsBackForUnknownScreen() {
        XCTAssertEqual(maxAllowedNotchWidth(for: "A Screen That Does Not Exist"), 900)
    }

    func testMaxAllowedNotchWidthNeverDropsBelowFloor() {
        XCTAssertGreaterThanOrEqual(maxAllowedNotchWidth(), 400)
    }

    func testShadowPaddingDependsOnMinimalisticMode() {
        XCTAssertEqual(notchShadowPaddingValue(isMinimalistic: false), notchShadowPaddingStandard)
        XCTAssertEqual(notchShadowPaddingValue(isMinimalistic: true), notchShadowPaddingMinimalistic)
        XCTAssertLessThan(notchShadowPaddingMinimalistic, notchShadowPaddingStandard)
    }

    func testAddShadowPaddingOnlyGrowsHeight() {
        let base = CGSize(width: 500, height: 200)
        let padded = addShadowPadding(to: base, isMinimalistic: false)
        XCTAssertEqual(padded.width, base.width)
        XCTAssertEqual(padded.height, base.height + notchShadowPaddingStandard)

        let minimalistic = addShadowPadding(to: base, isMinimalistic: true)
        XCTAssertEqual(minimalistic.height, base.height + notchShadowPaddingMinimalistic)
    }

    func testStatsAdjustedSizeIsUnchangedWhenStatsTabIsInactive() {
        let base = CGSize(width: 640, height: 200)
        XCTAssertEqual(statsAdjustedNotchSize(from: base, isStatsTabActive: false, secondRowProgress: 1), base)
    }

    func testTerminalCornerRadiiInsetInnerRadiusByBottomPadding() {
        let padding = notchTerminalContentEdgePadding.bottom

        let openScaled = notchTerminalBottomCornerRadii(
            isDynamicIslandMode: false,
            notchState: .open,
            cornerRadiusScaling: true,
            enableMinimalisticUI: false,
            closedNotchHeight: 32
        )
        XCTAssertEqual(openScaled.outerBottom, cornerRadiusInsets.opened.bottom)
        XCTAssertEqual(openScaled.innerBottom, cornerRadiusInsets.opened.bottom - padding)

        let openUnscaled = notchTerminalBottomCornerRadii(
            isDynamicIslandMode: false,
            notchState: .open,
            cornerRadiusScaling: false,
            enableMinimalisticUI: false,
            closedNotchHeight: 32
        )
        XCTAssertEqual(openUnscaled.outerBottom, cornerRadiusInsets.closed.bottom)
        XCTAssertEqual(openUnscaled.innerBottom, cornerRadiusInsets.closed.bottom - padding)
    }

    func testTerminalCornerRadiiUseMinimalisticRadiusWhenOpened() {
        let radii = notchTerminalBottomCornerRadii(
            isDynamicIslandMode: false,
            notchState: .open,
            cornerRadiusScaling: true,
            enableMinimalisticUI: true,
            closedNotchHeight: 32
        )
        XCTAssertEqual(radii.outerBottom, minimalisticCornerRadiusInsets.opened.bottom)
        XCTAssertEqual(radii.innerBottom, minimalisticCornerRadiusInsets.opened.bottom - notchTerminalContentEdgePadding.bottom)
    }

    func testTerminalCornerRadiiInDynamicIslandModeUseCapsuleRadius() {
        let opened = notchTerminalBottomCornerRadii(
            isDynamicIslandMode: true,
            notchState: .open,
            cornerRadiusScaling: true,
            enableMinimalisticUI: false,
            closedNotchHeight: 32
        )
        XCTAssertEqual(opened.outerBottom, dynamicIslandPillCornerRadiusInsets.opened)

        // Closed pills use half the notch height when that is larger than the standard radius.
        let closedTall = notchTerminalBottomCornerRadii(
            isDynamicIslandMode: true,
            notchState: .closed,
            cornerRadiusScaling: true,
            enableMinimalisticUI: false,
            closedNotchHeight: 60
        )
        XCTAssertEqual(closedTall.outerBottom, 30)

        let closedShort = notchTerminalBottomCornerRadii(
            isDynamicIslandMode: true,
            notchState: .closed,
            cornerRadiusScaling: true,
            enableMinimalisticUI: false,
            closedNotchHeight: 10
        )
        XCTAssertEqual(closedShort.outerBottom, dynamicIslandPillCornerRadiusInsets.closed.standard)
    }

    func testTerminalInnerRadiusNeverGoesNegative() {
        let radii = notchTerminalBottomCornerRadii(
            isDynamicIslandMode: true,
            notchState: .closed,
            cornerRadiusScaling: true,
            enableMinimalisticUI: false,
            closedNotchHeight: 0
        )
        XCTAssertGreaterThanOrEqual(radii.innerBottom, 0)
    }
}
