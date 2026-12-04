//
//  ClickerScoreRecord.swift
//  GAMSS
//

import Foundation

struct ClickerScoreRecord: Identifiable, Equatable {
    let id: Int
    let score: Int
    let date: Date

    var formattedDate: String {
        DateFormatterFactory.fullDateWithDot.string(from: date)
    }
}
