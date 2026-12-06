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

    /// 무료 한도만 기준으로 한 사용률 — 유료 잔액을 분모에 섞지 않는다.
    /// 계정 정보 화면의 요약 행과 토큰 사용량 상세 화면의 "무료 토큰" 카드 전용이며,
    /// 채팅 팝오버가 쓰는 `percent`(무료+유료 합산)와는 다른 값이다.
    var freePercent: Int {
        guard let dailyLimit, dailyLimit > 0 else { return 0 }
        return min(100, (usedTokens * 100) / dailyLimit)
    }

    /// 오늘 기준 유료 토큰 사용률 — 오늘 유료로 빠져나간 몫(usedTokens - dailyLimit)과
    /// 남은 유료 잔액(paidBalance)을 더해 "오늘 기준 유료 가용량"을 구성하고, 그중
    /// 사용분의 비율을 구한다. `percent`(무료+유료 합산)와 달리 무료 한도는 분모에서
    /// 아예 뺀 "유료만" 기준값이다. 평생 누적 구매량이 아니라 "오늘" 기준이라는 한계가
    /// 있다 — 서버가 누적 구매량 필드를 추가하면 그 값으로 교체되어야 한다.
    var paidPercent: Int {
        guard let dailyLimit else { return 0 }
        let paidUsedToday = max(usedTokens - dailyLimit, 0)
        let todayPaidCapacity = paidUsedToday + paidBalance
        guard todayPaidCapacity > 0 else { return 0 }
        return min(100, (paidUsedToday * 100) / todayPaidCapacity)
    }
}
