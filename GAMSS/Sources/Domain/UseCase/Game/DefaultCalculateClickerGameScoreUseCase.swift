//
//  DefaultCalculateClickerGameScoreUseCase.swift
//  GAMSS
//
//  Created by LEEGEONJUN on 12/1/26.
//

import Foundation

struct DefaultCalculateClickerGameScoreUseCase:
    CalculateClickerGameScoreUseCase {

    func execute(
        score: Int,
        elapsedTime: TimeInterval
    ) -> ClickerGameScoreResult {
        let isCompleted =
            score >= ClickerGameRules.fullFillScore &&
            elapsedTime < ClickerGameRules.roundDuration

        guard isCompleted else {
            return ClickerGameScoreResult(
                tapScore: score,
                completionBonus: 0,
                timeBonus: 0
            )
        }

        let remainingTime = max(
            0,
            ClickerGameRules.roundDuration - elapsedTime
        )

        let remainingTicks = Int(
            (remainingTime / ClickerGameRules.timeBonusUnit)
                .rounded()
        )

        return ClickerGameScoreResult(
            tapScore: score,
            completionBonus: ClickerGameRules.completionBonus,
            timeBonus: remainingTicks * ClickerGameRules.pointsPerTimeBonusUnit
        )
    }
}
