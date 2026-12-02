//
//  DefaultSaveClickerGameRecordUseCase.swift
//  GAMSS
//
//  Created by 이건준 on 11/23/26.
//


import Foundation

struct DefaultSaveClickerGameRecordUseCase: SaveClickerGameRecordUseCase {
    func execute(
        score: Int,
        elapsedTime: TimeInterval
    ) async throws {
        
        Log.info(
            "클리커 기록 저장 요청 score=\(score) elapsedTime=\(String(format: "%.1f", elapsedTime))"
        )
        
        // TODO: 최종 점수 API 전송
    }
}

