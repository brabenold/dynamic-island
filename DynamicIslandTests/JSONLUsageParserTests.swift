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

final class JSONLUsageParserTests: XCTestCase {
    func testParsesNestedMessageUsage() throws {
        let line = """
        {"timestamp":"2026-03-02T10:00:00.000Z","message":{"id":"msg_1","model":"claude-sonnet-4","usage":{"input_tokens":10,"output_tokens":5}},"requestId":"req_1"}
        """
        let record = try XCTUnwrap(JSONLUsageParser.parseLine(line))
        XCTAssertEqual(record.model, "claude-sonnet-4")
        XCTAssertEqual(record.inputTokens, 10)
        XCTAssertEqual(record.outputTokens, 5)
        XCTAssertEqual(record.dedupKey, "msg_1-req_1")
    }

    func testSumsCachedInputTokens() throws {
        let line = """
        {"timestamp":"2026-03-02T10:00:00Z","model":"gpt-5","usage":{"input_tokens":10,"cache_creation_input_tokens":3,"cache_read_input_tokens":7,"output_tokens":1}}
        """
        let record = try XCTUnwrap(JSONLUsageParser.parseLine(line))
        XCTAssertEqual(record.inputTokens, 20)
        XCTAssertEqual(record.outputTokens, 1)
    }

    func testAcceptsTimestampWithAndWithoutFractionalSeconds() throws {
        let fractional = """
        {"timestamp":"2026-03-02T10:00:00.123Z","usage":{"input_tokens":1,"output_tokens":1}}
        """
        let plain = """
        {"timestamp":"2026-03-02T10:00:00Z","usage":{"input_tokens":1,"output_tokens":1}}
        """
        let fractionalRecord = try XCTUnwrap(JSONLUsageParser.parseLine(fractional))
        let plainRecord = try XCTUnwrap(JSONLUsageParser.parseLine(plain))
        XCTAssertEqual(
            fractionalRecord.timestamp.timeIntervalSince(plainRecord.timestamp),
            0.123,
            accuracy: 0.001
        )
    }

    func testFallsBackToUnknownModelWhenAbsent() throws {
        let line = """
        {"timestamp":"2026-03-02T10:00:00Z","usage":{"input_tokens":1,"output_tokens":0}}
        """
        let record = try XCTUnwrap(JSONLUsageParser.parseLine(line))
        XCTAssertEqual(record.model, "unknown")
        XCTAssertNil(record.dedupKey)
    }

    func testAcceptsSnakeCasedRequestIdentifier() throws {
        let line = """
        {"timestamp":"2026-03-02T10:00:00Z","request_id":"req_9","usage":{"input_tokens":1,"output_tokens":1}}
        """
        let record = try XCTUnwrap(JSONLUsageParser.parseLine(line))
        XCTAssertEqual(record.dedupKey, "-req_9")
    }

    func testReadsTimestampFromMessageWhenTopLevelIsMissing() throws {
        let line = """
        {"message":{"timestamp":"2026-03-02T10:00:00Z","usage":{"input_tokens":2,"output_tokens":2}}}
        """
        let record = try XCTUnwrap(JSONLUsageParser.parseLine(line))
        XCTAssertEqual(record.inputTokens, 2)
    }

    func testRejectsMalformedOrEmptyLines() {
        XCTAssertNil(JSONLUsageParser.parseLine(""))
        XCTAssertNil(JSONLUsageParser.parseLine("not json"))
        XCTAssertNil(JSONLUsageParser.parseLine("[]"))
    }

    func testRejectsLinesWithoutUsage() {
        let line = """
        {"timestamp":"2026-03-02T10:00:00Z","message":{"model":"gpt-5"}}
        """
        XCTAssertNil(JSONLUsageParser.parseLine(line))
    }

    func testRejectsZeroTokenUsage() {
        let line = """
        {"timestamp":"2026-03-02T10:00:00Z","usage":{"input_tokens":0,"output_tokens":0}}
        """
        XCTAssertNil(JSONLUsageParser.parseLine(line))
    }

    func testRejectsUnparseableTimestamp() {
        let line = """
        {"timestamp":"yesterday","usage":{"input_tokens":5,"output_tokens":5}}
        """
        XCTAssertNil(JSONLUsageParser.parseLine(line))
    }
}
