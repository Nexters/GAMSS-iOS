//
//  CalculateClickerGameScoreUseCase.swift
//  GAMSS
//
//  Created by LEEGEONJUN on 12/1/26.
//

import Foundation

protocol CalculateClickerGameScoreUseCase {
    func execute(
        score: Int,
        elapsedTime: TimeInterval
    ) -> ClickerGameScoreResult
}
