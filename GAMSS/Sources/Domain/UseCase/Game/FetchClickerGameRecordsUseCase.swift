//
//  FetchClickerGameRecordsUseCase.swift
//  GAMSS
//

import Foundation

protocol FetchClickerGameRecordsUseCase {
    func execute() async throws -> [ClickerScoreRecord]
}
