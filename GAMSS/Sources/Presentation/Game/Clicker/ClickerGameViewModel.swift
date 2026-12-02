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
    private static let initialCountdown: Int = 3
    private static let bonusAnimationDuration: TimeInterval = 1.2
    private static let bonusAnimationFrameInterval: UInt64 = 16

    @Published private(set) var elapsedTime: TimeInterval = 0
    @Published private(set) var score: Int = 0
    @Published private(set) var displayedScore: Int = 0
    @Published private(set) var isPlaying: Bool = false
    @Published private(set) var isFinished: Bool = false
    @Published private(set) var countdown: Int? = nil

    private let saveClickerGameRecordUseCase: SaveClickerGameRecordUseCase
    private let calculateClickerGameScoreUseCase: CalculateClickerGameScoreUseCase
    private var timerTask: Task<Void, Never>?
    private var countdownTask: Task<Void, Never>?
    private var scoreAnimationTask: Task<Void, Never>?
    private var hasSavedCurrentRound = false

    init(
        saveClickerGameRecordUseCase: SaveClickerGameRecordUseCase =
            DefaultSaveClickerGameRecordUseCase(),

        calculateClickerGameScoreUseCase: CalculateClickerGameScoreUseCase =
            DefaultCalculateClickerGameScoreUseCase()
    ) {
        self.saveClickerGameRecordUseCase =
            saveClickerGameRecordUseCase

        self.calculateClickerGameScoreUseCase =
            calculateClickerGameScoreUseCase
    }

    var formattedScore: String {
        String(format: "%05d", displayedScore)
    }

    var formattedTime: String {
        String(
            format: "%.1f초",
            max(0, ClickerGameRules.roundDuration - elapsedTime)
        )
    }

    var fillProgress: Double {
        min(
            1,
            Double(score) / Double(ClickerGameRules.fullFillScore)
        )
    }

    func start() {
        guard !isPlaying, !isFinished, countdown == nil else { return }
        beginCountdown(resetScore: false)
    }

    func restart() {
        beginCountdown(resetScore: true)
    }

    func stop() {
        countdownTask?.cancel()
        countdownTask = nil
        countdown = nil

        scoreAnimationTask?.cancel()
        scoreAnimationTask = nil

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
        displayedScore = score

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

    private func beginCountdown(resetScore: Bool) {
        countdownTask?.cancel()
        countdownTask = nil
        scoreAnimationTask?.cancel()
        scoreAnimationTask = nil
        timerTask?.cancel()
        timerTask = nil

        elapsedTime = 0

        if resetScore {
            score = 0
            displayedScore = 0
        }

        hasSavedCurrentRound = false
        isFinished = false
        isPlaying = false

        countdownTask = Task { [weak self] in
            guard let self else { return }

            for value in stride(from: Self.initialCountdown, through: 1, by: -1) {
                self.countdown = value

                try? await Task.sleep(for: .seconds(1))

                guard !Task.isCancelled else { return }
            }

            self.countdown = nil
            self.countdownTask = nil
            self.beginRound()
        }
    }

    private func beginRound() {
        timerTask?.cancel()
        isPlaying = true
        startTimer()
    }

    private func finishRound() {
        guard isPlaying else { return }

        isPlaying = false
        isFinished = true

        timerTask?.cancel()
        timerTask = nil

        // 보너스 적용 전 점수
        let previousScore = score
        Log.info("보너스 적용 전: \(previousScore)")

        // 보너스가 합산된 최종 점수 반영
        score = calculateClickerGameScoreUseCase.execute(
            score: previousScore,
            elapsedTime: elapsedTime
        )

        // 보너스 적용 후 점수
        Log.info("보너스 적용 후: \(score)")

        animateDisplayedScore(from: previousScore, to: score)

        saveCurrentRound()
    }

    private func animateDisplayedScore(from startScore: Int, to endScore: Int) {
        scoreAnimationTask?.cancel()
        scoreAnimationTask = nil

        guard endScore > startScore else {
            displayedScore = endScore
            return
        }

        let totalDelta = Double(endScore - startScore)
        let duration = Self.bonusAnimationDuration
        let startTime = Date()

        scoreAnimationTask = Task { [weak self] in
            guard let self else { return }

            while !Task.isCancelled {
                let elapsed = Date().timeIntervalSince(startTime)
                let progress = min(1.0, elapsed / duration)
                let easedProgress = 1.0 - pow(1.0 - progress, 3)

                self.displayedScore = startScore + Int((totalDelta * easedProgress).rounded())

                if progress >= 1.0 {
                    self.displayedScore = endScore
                    self.scoreAnimationTask = nil
                    return
                }

                try? await Task.sleep(for: .milliseconds(Self.bonusAnimationFrameInterval))
            }
        }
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
