//
//  GameRecordResponseDTO.swift
//  GAMSS
//
//  Created by 이건준 on 12/4/26.
//

import Foundation

struct GameRecordResponseDTO: Decodable {
    let id: Int
    let score: Int
    let playedAt: String

    /// playedAt 파싱에 실패해도 점수는 유효하므로 기록을 버리지 않고 현재 시각으로 대체한다.
    func toDomain() -> ClickerScoreRecord {
        ClickerScoreRecord(
            id: id,
            score: score,
            date: DateFormatterFactory.dateTimeWithMilliseconds.date(from: playedAt) ?? Date()
        )
    }
}

struct FetchGameRecordsResponseDTO: Decodable {
    let content: [GameRecordResponseDTO]
    let page: Int
    let size: Int
    let totalElements: Int
    let totalPages: Int
}
