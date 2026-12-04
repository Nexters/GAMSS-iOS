//
//  DefaultGameRepository.swift
//  GAMSS
//
//  Created by 이건준 on 12/4/26.
//

import Foundation

final class DefaultGameRepository: GameRepository {
    private let networkManager: NetworkRequesting

    init(networkManager: NetworkRequesting) {
        self.networkManager = networkManager
    }

    func saveRecord(gameType: GameType, score: Int) async throws -> ClickerScoreRecord {
        let response = try await networkManager.request(
            GameEndpoint.saveRecord(
                gameType: gameType.rawValue,
                SaveGameRecordRequestDTO(score: score)
            ),
            responseType: APIResponse<GameRecordResponseDTO>.self
        )
        return response.data.toDomain()
    }

    func fetchMyRecords(
        gameType: GameType,
        sort: GameRecordSort,
        page: Int,
        size: Int
    ) async throws -> [ClickerScoreRecord] {
        let response = try await networkManager.request(
            GameEndpoint.fetchMyRecords(
                gameType: gameType.rawValue,
                sort: sort.rawValue,
                page: page,
                size: size
            ),
            responseType: APIResponse<FetchGameRecordsResponseDTO>.self
        )
        return response.data.content.map { $0.toDomain() }
    }
}
