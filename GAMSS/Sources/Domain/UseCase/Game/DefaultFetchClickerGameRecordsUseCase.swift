//
//  DefaultFetchClickerGameRecordsUseCase.swift
//  GAMSS
//

import Foundation

struct DefaultFetchClickerGameRecordsUseCase: FetchClickerGameRecordsUseCase {
    private let userDefaults: UserDefaults

    init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
    }

    func execute() async throws -> [ClickerScoreRecord] {
        guard let data = userDefaults.data(forKey: ClickerGameRules.recordsStorageKey),
              let records = try? JSONDecoder().decode([ClickerScoreRecord].self, from: data) else {
            return []
        }

        return Array(
            records
                .sorted {
                    if $0.score != $1.score {
                        return $0.score > $1.score
                    }
                    return $0.date > $1.date
                }
                .prefix(ClickerGameRules.maxRecordCount)
        )
    }
}
