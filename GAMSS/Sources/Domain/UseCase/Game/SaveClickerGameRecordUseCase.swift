//
//  SaveClickerGameRecordUseCase.swift
//  GAMSS
//
//  Created by 이건준 on 11/23/26.
//

import Foundation

protocol SaveClickerGameRecordUseCase {
    func execute(score: Int, elapsedTime: TimeInterval) async throws
}
