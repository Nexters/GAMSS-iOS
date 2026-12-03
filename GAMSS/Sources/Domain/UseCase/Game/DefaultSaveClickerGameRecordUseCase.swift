//
//  DefaultSaveClickerGameRecordUseCase.swift
//  GAMSS
//
//  Created by 이건준 on 11/23/26.
//


import Foundation

struct DefaultSaveClickerGameRecordUseCase: SaveClickerGameRecordUseCase {
    private let userDefaults: UserDefaults

    init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
    }

    func execute(
        score: Int,
        elapsedTime: TimeInterval
    ) async throws {
        Log.info(
            "클리커 기록 저장 요청 score=\(score) elapsedTime=\(String(format: "%.1f", elapsedTime))"
        )

        var records: [ClickerScoreRecord] = []
        if let data = userDefaults.data(forKey: ClickerGameRules.recordsStorageKey),
           let decoded = try? JSONDecoder().decode([ClickerScoreRecord].self, from: data) {
            records = decoded
        }

        records.append(ClickerScoreRecord(score: score, date: Date()))
        records.sort {
            if $0.score != $1.score {
                return $0.score > $1.score
            }
            return $0.date > $1.date
        }

        let topRecords = Array(records.prefix(ClickerGameRules.maxRecordCount))
        let encoded = try JSONEncoder().encode(topRecords)
        userDefaults.set(encoded, forKey: ClickerGameRules.recordsStorageKey)

        // TODO: 최종 점수 API 전송
    }
}

