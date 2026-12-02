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
    ) -> Int {
        var finalScore = score

        let isCompleted =
            score >= ClickerGameRules.fullFillScore &&
            elapsedTime < ClickerGameRules.roundDuration

        if isCompleted {
            let remainingTime = max(
                0,
                ClickerGameRules.roundDuration - elapsedTime
            )

            let remainingTicks = Int(
                (remainingTime / ClickerGameRules.timeBonusUnit)
                    .rounded()
            )

            finalScore += ClickerGameRules.completionBonus
            finalScore += remainingTicks *
                ClickerGameRules.pointsPerTimeBonusUnit
        }

        return finalScore
    }
}
