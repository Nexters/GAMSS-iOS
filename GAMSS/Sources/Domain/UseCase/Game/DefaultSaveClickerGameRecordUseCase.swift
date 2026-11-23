//
//  DefaultSaveClickerGameRecordUseCase.swift
//  GAMSS
//
//  Created by 이건준 on 11/23/26.
//

import Foundation

/// 저장 API가 붙기 전까지 요청 시점을 확인하기 위한 구현이다.
struct DefaultSaveClickerGameRecordUseCase: SaveClickerGameRecordUseCase {
    func execute(score: Int, elapsedTime: TimeInterval) async throws {
        Log.info("클리커 기록 저장 요청 score=\(score) elapsedTime=\(String(format: "%.1f", elapsedTime))")
    }
}
