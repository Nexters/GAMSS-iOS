//
//  ClickerGameViewModel.swift
//  GAMSS
//
//  Created by 이건준 on 11/16/26.
//

import Combine
import Foundation

@MainActor
final class ClickerGameViewModel: ObservableObject {
    static let roundDuration: TimeInterval = 30
    static let pointsPerTap = 1
    static let tickInterval: TimeInterval = 0.1
    static let fullFillScore = 300

    @Published private(set) var elapsedTime: TimeInterval
    @Published private(set) var score: Int
    @Published private(set) var isPlaying: Bool
    @Published private(set) var isFinished: Bool

    private let saveClickerGameRecordUseCase: SaveClickerGameRecordUseCase
    private var timerTask: Task<Void, Never>?
    private var hasSavedCurrentRound = false

    init(saveClickerGameRecordUseCase: SaveClickerGameRecordUseCase = DefaultSaveClickerGameRecordUseCase()) {
        self.saveClickerGameRecordUseCase = saveClickerGameRecordUseCase
        elapsedTime = 0
        score = 0
        isPlaying = false
        isFinished = false
    }

    var formattedScore: String {
        String(format: "%05d", score)
    }

    var formattedTime: String {
        String(format: "%.1f초", elapsedTime)
    }

    var fillProgress: Double {
        min(1, Double(score) / Double(Self.fullFillScore))
    }

    /// 화면 진입 시 한 번만 돌린다. 이미 진행 중이거나 끝난 라운드를 다시 시작하지 않는다.
    func start() {
        guard !isPlaying, !isFinished else { return }
        beginRound(resetScore: false)
    }

    func restart() {
        beginRound(resetScore: true)
    }

    /// 화면을 떠나면 타이머를 멈추고 라운드를 끝낸다. 백그라운드에서 점수가 계속 쌓이지 않게 한다.
    func stop() {
        timerTask?.cancel()
        timerTask = nil
        if isPlaying {
            isPlaying = false
            isFinished = true
        }
    }

    func tap() {
        guard isPlaying else { return }
        score += Self.pointsPerTap
        guard fillProgress >= 1 else { return }
        finishRound()
        saveIfGaugeFilled()
    }

    /// 0.1초마다 경과 시간을 올리고, 30초가 되면 입력을 막는다.
    private func advanceTime(by delta: TimeInterval) {
        guard isPlaying else { return }

        elapsedTime = min(Self.roundDuration, elapsedTime + delta)
        if elapsedTime >= Self.roundDuration {
            finishRound()
        }
    }

    private func beginRound(resetScore: Bool) {
        timerTask?.cancel()
        elapsedTime = 0
        if resetScore {
            score = 0
        }
        hasSavedCurrentRound = false
        isFinished = false
        isPlaying = true
        startTimer()
    }

    /// 게이지를 가득 채운 라운드에서만 저장 UseCase를 탄다. 시간은 멈춘 경과 시간이다.
    private func saveIfGaugeFilled() {
        guard !hasSavedCurrentRound else { return }
        hasSavedCurrentRound = true

        let score = score
        let elapsedTime = elapsedTime
        Task { [weak self] in
            do {
                try await self?.saveClickerGameRecordUseCase.execute(
                    score: score,
                    elapsedTime: elapsedTime
                )
            } catch {
                self?.hasSavedCurrentRound = false
                Log.error("클리커 기록 저장 실패: \(error)")
            }
        }
    }

    private func finishRound() {
        isPlaying = false
        isFinished = true
        timerTask?.cancel()
        timerTask = nil
    }

    private func startTimer() {
        timerTask = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .milliseconds(Int(Self.tickInterval * 1000)))
                guard !Task.isCancelled else { return }
                self?.advanceTime(by: Self.tickInterval)
            }
        }
    }
}
