//
//  GameRepository.swift
//  GAMSS
//
//  Created by 이건준 on 12/4/26.
//

import Foundation

protocol GameRepository {
    func saveRecord(gameType: GameType, score: Int) async throws -> ClickerScoreRecord
    func fetchMyRecords(
        gameType: GameType,
        sort: GameRecordSort,
        page: Int,
        size: Int
    ) async throws -> [ClickerScoreRecord]
}
