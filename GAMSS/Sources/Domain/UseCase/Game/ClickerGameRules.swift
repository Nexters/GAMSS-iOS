//
//  ClickerGameRules.swift
//  GAMSS
//
//  Created by LEEGEONJUN on 11/30/26.
//

import Foundation

enum ClickerGameRules {
    static let roundDuration: TimeInterval = 30
    static let fullFillScore = 100
    static let pointsPerTap = 1

    static let completionBonus = 100
    static let timeBonusUnit: TimeInterval = 0.1
    static let pointsPerTimeBonusUnit = 10

    static let maxRecordCount = 10
    static let recordsStorageKey = "clicker_game_score_records"
}

