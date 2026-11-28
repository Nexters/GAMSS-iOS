//
//  TokenUsageResponseDTOTests.swift
//  GAMSS
//
//  Created by cchanmi on 8/18/26.
//

import XCTest
@testable import GAMSS

final class TokenUsageResponseDTOTests: XCTestCase {
    func test_toDomain_mapsAllFields() {
        let dto = TokenUsageResponseDTO(usedTokens: 12000, dailyLimit: 100000, exceeded: false, paidBalance: 300_000)

        let usage = dto.toDomain()

        XCTAssertEqual(usage, TokenUsage(usedTokens: 12000, dailyLimit: 100000, exceeded: false, paidBalance: 300_000))
    }

    func test_decode_fromServerShapedJSON_succeeds() throws {
        let json = """
        {"usedTokens":12000,"dailyLimit":100000,"exceeded":false,"paidBalance":300000}
        """
        let dto = try JSONDecoder().decode(TokenUsageResponseDTO.self, from: Data(json.utf8))

        XCTAssertEqual(dto.toDomain(), TokenUsage(usedTokens: 12000, dailyLimit: 100000, exceeded: false, paidBalance: 300_000))
    }

    func test_decode_exceededTrue_succeeds() throws {
        let json = """
        {"usedTokens":100000,"dailyLimit":100000,"exceeded":true,"paidBalance":0}
        """
        let dto = try JSONDecoder().decode(TokenUsageResponseDTO.self, from: Data(json.utf8))

        XCTAssertTrue(dto.toDomain().exceeded)
    }

    func test_decode_dailyLimitNull_mapsToNilDailyLimit() throws {
        let json = """
        {"usedTokens":12000,"dailyLimit":null,"exceeded":false,"paidBalance":300000}
        """
        let dto = try JSONDecoder().decode(TokenUsageResponseDTO.self, from: Data(json.utf8))

        XCTAssertNil(dto.toDomain().dailyLimit)
    }

    func test_decode_missingPaidBalance_throws() {
        let json = """
        {"usedTokens":12000,"dailyLimit":100000,"exceeded":false}
        """

        XCTAssertThrowsError(try JSONDecoder().decode(TokenUsageResponseDTO.self, from: Data(json.utf8)))
    }
}
