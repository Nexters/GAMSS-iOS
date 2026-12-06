//
//  TokenUsageTests.swift
//  GAMSS
//
//  Created by cchanmi on 8/18/26.
//

import XCTest
@testable import GAMSS

final class TokenUsageTests: XCTestCase {
    func test_percent_computesFromUsedAndDailyLimit() {
        let usage = TokenUsage(usedTokens: 12000, dailyLimit: 100000, exceeded: false)

        XCTAssertEqual(usage.percent, 12)
    }

    func test_percent_truncatesDecimalRatherThanRounding() {
        let usage = TokenUsage(usedTokens: 999, dailyLimit: 1000, exceeded: false)

        XCTAssertEqual(usage.percent, 99)
    }

    func test_percent_clampsAtOneHundredWhenUsedExceedsLimit() {
        let usage = TokenUsage(usedTokens: 150000, dailyLimit: 100000, exceeded: true)

        XCTAssertEqual(usage.percent, 100)
    }

    func test_percent_dailyLimitZero_returnsZeroWithoutCrashing() {
        let usage = TokenUsage(usedTokens: 0, dailyLimit: 0, exceeded: false)

        XCTAssertEqual(usage.percent, 0)
    }

    func test_percent_dailyLimitNil_returnsZeroWithoutCrashing() {
        let usage = TokenUsage(usedTokens: 12000, dailyLimit: nil, exceeded: false)

        XCTAssertEqual(usage.percent, 0)
    }

    func test_paidBalance_defaultsToZeroWhenNotSpecified() {
        let usage = TokenUsage(usedTokens: 0, dailyLimit: 100000, exceeded: false)

        XCTAssertEqual(usage.paidBalance, 0)
    }

    func test_paidBalance_retainsProvidedValue() {
        let usage = TokenUsage(usedTokens: 0, dailyLimit: 100000, exceeded: false, paidBalance: 300_000)

        XCTAssertEqual(usage.paidBalance, 300_000)
    }

    func test_percent_whenPaidBalanceRemains_doesNotShowFullAtDailyLimit() {
        let usage = TokenUsage(usedTokens: 100000, dailyLimit: 100000, exceeded: false, paidBalance: 500_000)

        XCTAssertEqual(usage.percent, 16, "무료 한도를 다 썼어도 유료 잔액이 남아있으면 100%로 보이면 안 됨")
    }

    func test_percent_whenPaidTokensAlreadyPartiallyUsed_computesAgainstReconstructedTotalCapacity() {
        let usage = TokenUsage(usedTokens: 150000, dailyLimit: 100000, exceeded: false, paidBalance: 450_000)

        XCTAssertEqual(usage.percent, 25, "오늘 유료 지갑에서 빠져나간 몫을 되돌려 더한 총 가용량 기준으로 계산해야 함")
    }

    func test_percent_whenPaidBalanceFullyExhausted_returnsOneHundred() {
        let usage = TokenUsage(usedTokens: 600000, dailyLimit: 100000, exceeded: true, paidBalance: 0)

        XCTAssertEqual(usage.percent, 100)
    }

    func test_percent_negativePaidBalanceFromRefund_doesNotInflatePercent() {
        let usage = TokenUsage(usedTokens: 50000, dailyLimit: 100000, exceeded: false, paidBalance: -50000)

        XCTAssertEqual(usage.percent, 50, "환불로 음수가 된 유료 잔액이 분모를 줄여 퍼센트를 부풀리면 안 됨")
    }

    func test_freePercent_computesAgainstDailyLimitOnly() {
        let usage = TokenUsage(usedTokens: 60000, dailyLimit: 100000, exceeded: false, paidBalance: 5_000_000)

        XCTAssertEqual(usage.freePercent, 60)
    }

    func test_freePercent_clampsAt100WhenUsedExceedsDailyLimit() {
        let usage = TokenUsage(usedTokens: 150000, dailyLimit: 100000, exceeded: true, paidBalance: 0)

        XCTAssertEqual(usage.freePercent, 100)
    }

    func test_freePercent_returnsZeroWhenDailyLimitIsNil() {
        let usage = TokenUsage(usedTokens: 500, dailyLimit: nil, exceeded: false)

        XCTAssertEqual(usage.freePercent, 0)
    }

    func test_paidPercent_computesAgainstTodayPaidCapacityOnly() {
        let usage = TokenUsage(usedTokens: 7299, dailyLimit: 1200, exceeded: false, paidBalance: 10_551_121)

        XCTAssertEqual(usage.paidPercent, 0, "유료 잔액이 워낙 커서 오늘 쓴 몫 비중이 반올림하면 0%")
    }

    func test_paidPercent_returns100WhenPaidBalanceFullyExhausted() {
        let usage = TokenUsage(usedTokens: 5000, dailyLimit: 1200, exceeded: true, paidBalance: 0)

        XCTAssertEqual(usage.paidPercent, 100, "오늘 유료로 쓴 몫이 있는데 잔액이 0이면 유료 가용량을 다 쓴 것")
    }

    func test_paidPercent_returnsZeroWhenNoPaidUsageAndNoBalance() {
        let usage = TokenUsage(usedTokens: 500, dailyLimit: 1200, exceeded: false, paidBalance: 0)

        XCTAssertEqual(usage.paidPercent, 0, "무료 한도 안에서만 썼고 유료 잔액도 없으면 0 (분모 0 가드)")
    }

    func test_paidPercent_returnsZeroWhenDailyLimitIsNil() {
        let usage = TokenUsage(usedTokens: 500, dailyLimit: nil, exceeded: false, paidBalance: 1000)

        XCTAssertEqual(usage.paidPercent, 0)
    }
}
