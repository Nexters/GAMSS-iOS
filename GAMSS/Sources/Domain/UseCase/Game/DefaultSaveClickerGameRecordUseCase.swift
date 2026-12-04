//
//  DefaultSaveClickerGameRecordUseCase.swift
//  GAMSS
//
//  Created by 이건준 on 11/23/26.
//

import Foundation

struct DefaultSaveClickerGameRecordUseCase: SaveClickerGameRecordUseCase {
    private let gameRepository: GameRepository

    init(gameRepository: GameRepository) {
        self.gameRepository = gameRepository
    }

    /// 한 번도 누르지 않은 판은 기록으로 남기지 않는다.
    func execute(score: Int) async throws {
        guard score > 0 else {
            Log.info("클리커 기록 저장 생략 score=0")
            return
        }

        Log.info("클리커 기록 저장 요청 score=\(score)")
        let record = try await gameRepository.saveRecord(gameType: .clicker, score: score)
        Log.info("클리커 기록 저장 완료 id=\(record.id) score=\(record.score)")
    }
}
