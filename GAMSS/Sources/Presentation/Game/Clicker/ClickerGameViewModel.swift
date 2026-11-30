//
//  ClickerGameViewModel.swift
//  GAMSS
//
//  Created by 이건준 on 11/16/26.
//


import Foundation
import Combine

@MainActor
final class ClickerGameViewModel: ObservableObject {
    private static let tickInterval: TimeInterval = 0.1

    @Published private(set) var elapsedTime: TimeInterval = 0
    @Published private(set) var score: Int = 0
    @Published private(set) var isPlaying: Bool = false
    @Published private(set) var isFinished: Bool = false

    private let saveClickerGameRecordUseCase: SaveClickerGameRecordUseCase
    private var timerTask: Task<Void, Never>?
    private var hasSavedCurrentRound = false

    init(
        saveClickerGameRecordUseCase: SaveClickerGameRecordUseCase =
            DefaultSaveClickerGameRecordUseCase()
    ) {
        self.saveClickerGameRecordUseCase = saveClickerGameRecordUseCase
    }

    var formattedScore: String {
        String(format: "%05d", score)
    }

    var formattedTime: String {
        String(format: "%.1f초", elapsedTime)
    }

    var fillProgress: Double {
        min(
            1,
            Double(score) / Double(ClickerGameRules.fullFillScore)
        )
    }

    func start() {
        guard !isPlaying, !isFinished else { return }
        beginRound(resetScore: false)
    }

    func restart() {
        beginRound(resetScore: true)
    }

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

        score += ClickerGameRules.pointsPerTap

        if fillProgress >= 1 {
            finishRound()
        }
    }

    private func advanceTime(by delta: TimeInterval) {
        guard isPlaying else { return }

        elapsedTime = min(
            ClickerGameRules.roundDuration,
            elapsedTime + delta
        )

        if elapsedTime >= ClickerGameRules.roundDuration {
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

    private func finishRound() {
        guard isPlaying else { return }

        isPlaying = false
        isFinished = true

        timerTask?.cancel()
        timerTask = nil

        saveCurrentRound()
    }

    private func saveCurrentRound() {
        guard !hasSavedCurrentRound else { return }
        hasSavedCurrentRound = true

        let score = score
        let elapsedTime = elapsedTime

        Task { [weak self] in
            guard let self else { return }

            do {
                try await saveClickerGameRecordUseCase.execute(
                    score: score,
                    elapsedTime: elapsedTime
                )
            } catch {
                Log.error("클리커 기록 저장 실패: \(error)")
            }
        }
    }

    private func startTimer() {
        timerTask = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(
                    for: .milliseconds(
                        Int(Self.tickInterval * 1000)
                    )
                )

                guard !Task.isCancelled else { return }

                self?.advanceTime(by: Self.tickInterval)
            }
        }
    }
}
