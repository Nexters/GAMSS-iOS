//
//  DefaultFetchClickerGameRecordsUseCase.swift
//  GAMSS
//

import Foundation

/// 점수판에는 내 최고 기록 상위 N개만 보여주므로 점수 높은 순 첫 페이지만 가져온다.
struct DefaultFetchClickerGameRecordsUseCase: FetchClickerGameRecordsUseCase {
    private let gameRepository: GameRepository

    init(gameRepository: GameRepository) {
        self.gameRepository = gameRepository
    }

    func execute() async throws -> [ClickerScoreRecord] {
        try await gameRepository.fetchMyRecords(
            gameType: .clicker,
            sort: .scoreDesc,
            page: 0,
            size: ClickerGameRules.maxRecordCount
        )
    }
}
