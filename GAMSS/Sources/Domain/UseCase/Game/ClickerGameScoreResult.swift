//
//  ClickerGameScoreResult.swift
//  GAMSS
//
//  Created by 이건준 on 12/4/26.
//

import Foundation

struct ClickerGameScoreResult: Equatable {
    let tapScore: Int
    let completionBonus: Int
    let timeBonus: Int

    var totalScore: Int {
        tapScore + completionBonus + timeBonus
    }

    var hasBonus: Bool {
        completionBonus > 0 || timeBonus > 0
    }
}
