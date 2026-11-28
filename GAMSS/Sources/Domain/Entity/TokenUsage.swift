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

    /// 무료 한도 소진 후 유료 토큰으로 넘어간 사용량까지 하나의 막대로 이어 보여주기 위한 퍼센트.
    /// 오늘 유료 잔액에서 이미 빠져나간 몫(usedTokens - dailyLimit)을 되돌려 더해 "오늘 기준 총
    /// 가용량"을 하루 동안 고정값으로 재구성한다 — 그래야 유료 토큰을 쓸수록 분모가 같이 줄어
    /// 완전히 소진되기 전에 퍼센트가 100%를 넘어버리는 일이 없다.
    var percent: Int {
        guard let dailyLimit, dailyLimit > 0 else { return 0 }
        let paidUsedToday = max(usedTokens - dailyLimit, 0)
        let totalCapacity = max(dailyLimit + paidUsedToday + paidBalance, dailyLimit)
        return min(100, (usedTokens * 100) / totalCapacity)
    }
}
