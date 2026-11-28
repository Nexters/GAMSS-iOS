//
//  TokenUsage.swift
//  GAMSS
//
//  Created by cchanmi on 8/18/26.
//

struct TokenUsage: Equatable {
    let usedTokens: Int
    let dailyLimit: Int?
    let exceeded: Bool
    let paidBalance: Int

    init(usedTokens: Int, dailyLimit: Int?, exceeded: Bool, paidBalance: Int = 0) {
        self.usedTokens = usedTokens
        self.dailyLimit = dailyLimit
        self.exceeded = exceeded
        self.paidBalance = paidBalance
    }

    var percent: Int {
        guard let dailyLimit, dailyLimit > 0 else { return 0 }
        return min(100, (usedTokens * 100) / dailyLimit)
    }
}
