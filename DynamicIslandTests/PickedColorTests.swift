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

final class PickedColorTests: XCTestCase {
    private func color(red: Double, green: Double, blue: Double, alpha: Double = 1.0) -> PickedColor {
        PickedColor(red: red, green: green, blue: blue, alpha: alpha, point: .zero)
    }

    func testHexStringOmitsAlphaWhenOpaque() {
        XCTAssertEqual(color(red: 1, green: 0, blue: 0).hexString, "#FF0000")
        XCTAssertEqual(color(red: 0, green: 1, blue: 0).hexString, "#00FF00")
        XCTAssertEqual(color(red: 0, green: 0, blue: 0).hexString, "#000000")
        XCTAssertEqual(color(red: 1, green: 1, blue: 1).hexString, "#FFFFFF")
    }

    func testHexStringIncludesAlphaWhenTranslucent() {
        XCTAssertEqual(color(red: 1, green: 0, blue: 0, alpha: 0.5).hexString, "#FF00007F")
        XCTAssertEqual(color(red: 0, green: 0, blue: 0, alpha: 0).hexString, "#00000000")
    }

    func testRgbAndRgbaStrings() {
        XCTAssertEqual(color(red: 1, green: 0.5, blue: 0).rgbString, "rgb(255, 127, 0)")
        XCTAssertEqual(color(red: 1, green: 0.5, blue: 0, alpha: 0.25).rgbaString, "rgba(255, 127, 0, 0.25)")
    }

    func testHslStringForPrimaryAndAchromaticColors() {
        XCTAssertEqual(color(red: 1, green: 0, blue: 0).hslString, "hsl(0, 100%, 50%)")
        XCTAssertEqual(color(red: 0, green: 1, blue: 0).hslString, "hsl(120, 100%, 50%)")
        XCTAssertEqual(color(red: 0, green: 0, blue: 1).hslString, "hsl(240, 100%, 50%)")
        // Achromatic colors report no hue and no saturation.
        XCTAssertEqual(color(red: 0.5, green: 0.5, blue: 0.5).hslString, "hsl(0, 0%, 50%)")
    }

    func testHslaStringCarriesAlpha() {
        XCTAssertEqual(color(red: 1, green: 0, blue: 0, alpha: 0.5).hslaString, "hsla(0, 100%, 50%, 0.50)")
    }

    func testHsvStringUsesMaxComponentAsValue() {
        XCTAssertEqual(color(red: 1, green: 0, blue: 0).hsvString, "hsv(0, 100%, 100%)")
        XCTAssertEqual(color(red: 0.5, green: 0, blue: 0).hsvString, "hsv(0, 100%, 50%)")
        XCTAssertEqual(color(red: 0, green: 0, blue: 0).hsvString, "hsv(0, 0%, 0%)")
    }

    func testHueWrapsForMagentaWhenBlueExceedsGreen() {
        // green < blue takes the +6 branch of the red-dominant hue formula.
        XCTAssertEqual(color(red: 1, green: 0, blue: 0.5).hslString, "hsl(330, 100%, 50%)")
    }

    func testCodeSnippetFormats() {
        let picked = color(red: 0.25, green: 0.5, blue: 0.75, alpha: 0.5)
        XCTAssertEqual(picked.swiftUIString, "Color(red: 0.250, green: 0.500, blue: 0.750, opacity: 0.500)")
        XCTAssertEqual(picked.uiColorString, "UIColor(red: 0.250, green: 0.500, blue: 0.750, alpha: 0.500)")
    }

    func testAllFormatsExposesEveryRepresentationOnce() {
        let picked = color(red: 0.1, green: 0.2, blue: 0.3)
        let names = picked.allFormats.map(\.name)
        XCTAssertEqual(names, ["HEX", "RGB", "RGBA", "HSL", "HSLA", "HSV", "SwiftUI", "UIColor"])
        for format in picked.allFormats {
            XCTAssertEqual(format.value, format.copyValue)
            XCTAssertFalse(format.value.isEmpty)
        }
    }

    func testEachSampleColorHasDistinctIdentity() {
        let samples = PickedColor.sampleColors
        XCTAssertEqual(Set(samples.map(\.id)).count, samples.count)
    }
}
