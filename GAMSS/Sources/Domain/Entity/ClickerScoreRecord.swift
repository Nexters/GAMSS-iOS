//
//  ClickerScoreRecord.swift
//  GAMSS
//

import Foundation

struct ClickerScoreRecord: Identifiable, Codable, Equatable {
    let id: UUID
    let score: Int
    let date: Date

    init(id: UUID = UUID(), score: Int, date: Date = Date()) {
        self.id = id
        self.score = score
        self.date = date
    }

    var formattedDate: String {
        DateFormatterFactory.fullDateWithDot.string(from: date)
    }
}
