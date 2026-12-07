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
    private static let bonusAnimationFrameInterval: UInt64 = 16
    private static let scoreBoardDelayWithoutBonus: TimeInterval = 0.5

    /// 보너스 연출 타임라인. 모든 시각은 라운드가 끝난 순간 기준이다.
    private enum BonusTimeline {
        static let completionBonusAt: TimeInterval = 0.8
        static let completionCountUpDuration: TimeInterval = 0.6
        static let timeBonusAt: TimeInterval = 2.0
        static let timeCountUpDuration: TimeInterval = 1.2
        static let scoreBoardAt: TimeInterval = 4.0
    }

    @Published private(set) var elapsedTime: TimeInterval = 0
    @Published private(set) var score: Int = 0
    @Published private(set) var displayedScore: Int = 0
    @Published private(set) var isPlaying: Bool = false
    @Published private(set) var isFinished: Bool = false
    @Published private(set) var countdown: Int? = nil
    @Published private(set) var celebrationTrigger: Int = 0
    @Published private(set) var isShowingScoreBoard: Bool = false
    @Published private(set) var visibleCompletionBonus: Int? = nil
    @Published private(set) var visibleTimeBonus: Int? = nil
    @Published private(set) var scoreRecords: [ClickerScoreRecord] = []
    @Published private(set) var isSaveFailed: Bool = false
    @Published private(set) var isSavingRecord: Bool = false

    private let saveClickerGameRecordUseCase: SaveClickerGameRecordUseCase
    private let calculateClickerGameScoreUseCase: CalculateClickerGameScoreUseCase
    private let fetchClickerGameRecordsUseCase: FetchClickerGameRecordsUseCase
    private var timerTask: Task<Void, Never>?
    private var countdownTask: Task<Void, Never>?
    private var scoreAnimationTask: Task<Void, Never>?
    private var hasSavedCurrentRound = false
    private var pendingSaveScore: Int?
    /// 저장 요청 도중 다시하기를 누르면 이전 판의 결과가 새 판 상태를 덮지 않도록 구분한다.
    private var roundID = 0

    init(
        saveClickerGameRecordUseCase: SaveClickerGameRecordUseCase,
        fetchClickerGameRecordsUseCase: FetchClickerGameRecordsUseCase,
        calculateClickerGameScoreUseCase: CalculateClickerGameScoreUseCase =
            DefaultCalculateClickerGameScoreUseCase()
    ) {
        self.saveClickerGameRecordUseCase =
            saveClickerGameRecordUseCase

        self.calculateClickerGameScoreUseCase =
            calculateClickerGameScoreUseCase

        self.fetchClickerGameRecordsUseCase =
            fetchClickerGameRecordsUseCase

        loadScoreRecords()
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
        pendingSaveScore = nil
        isSaveFailed = false
        isSavingRecord = false
        roundID += 1
        isFinished = false
        isPlaying = false
        isShowingScoreBoard = false
        visibleCompletionBonus = nil
        visibleTimeBonus = nil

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

        let result = calculateClickerGameScoreUseCase.execute(
            score: score,
            elapsedTime: elapsedTime
        )
        score = result.totalScore

        if result.hasBonus {
            playBonusSequence(result)
        } else {
            displayedScore = score
            scheduleScoreBoardPresentation(delay: Self.scoreBoardDelayWithoutBonus)
        }

        saveCurrentRound()
    }

    private func playBonusSequence(_ result: ClickerGameScoreResult) {
        scoreAnimationTask?.cancel()
        displayedScore = result.tapScore
        celebrationTrigger += 1

        let clock = ContinuousClock()
        let startedAt = clock.now
        let afterCompletion = result.tapScore + result.completionBonus

        scoreAnimationTask = Task { [weak self] in
            guard let self else { return }

            guard await Self.sleep(until: BonusTimeline.completionBonusAt, from: startedAt, clock: clock) else { return }
            self.visibleCompletionBonus = result.completionBonus
            guard await self.countUpDisplayedScore(
                from: result.tapScore,
                to: afterCompletion,
                duration: BonusTimeline.completionCountUpDuration
            ) else { return }

            guard await Self.sleep(until: BonusTimeline.timeBonusAt, from: startedAt, clock: clock) else { return }
            self.visibleTimeBonus = result.timeBonus
            guard await self.countUpDisplayedScore(
                from: afterCompletion,
                to: result.totalScore,
                duration: BonusTimeline.timeCountUpDuration
            ) else { return }

            guard await Self.sleep(until: BonusTimeline.scoreBoardAt, from: startedAt, clock: clock) else { return }
            self.visibleCompletionBonus = nil
            self.visibleTimeBonus = nil
            self.isShowingScoreBoard = true
            self.scoreAnimationTask = nil
        }
    }

    /// 취소되면 false를 돌려 연출을 중단한다.
    private static func sleep(
        until offset: TimeInterval,
        from start: ContinuousClock.Instant,
        clock: ContinuousClock
    ) async -> Bool {
        try? await clock.sleep(until: start.advanced(by: .milliseconds(Int(offset * 1000))))
        return !Task.isCancelled
    }

    private func countUpDisplayedScore(
        from startScore: Int,
        to endScore: Int,
        duration: TimeInterval
    ) async -> Bool {
        let totalDelta = Double(endScore - startScore)
        let startTime = Date()

        while !Task.isCancelled {
            let progress = min(1.0, Date().timeIntervalSince(startTime) / duration)
            let easedProgress = 1.0 - pow(1.0 - progress, 3)
            displayedScore = startScore + Int((totalDelta * easedProgress).rounded())

            if progress >= 1.0 { return true }

            try? await Task.sleep(for: .milliseconds(Self.bonusAnimationFrameInterval))
        }
        return false
    }

    private func scheduleScoreBoardPresentation(delay: TimeInterval) {
        scoreAnimationTask?.cancel()
        scoreAnimationTask = Task { [weak self] in
            guard let self else { return }

            try? await Task.sleep(for: .milliseconds(Int(delay * 1000)))
            guard !Task.isCancelled else { return }

            self.isShowingScoreBoard = true
            self.scoreAnimationTask = nil
        }
    }

    private func loadScoreRecords() {
        Task { [weak self] in
            guard let self else { return }

            do {
                self.scoreRecords = try await fetchClickerGameRecordsUseCase.execute()
            } catch {
                Log.error("클리커 기록 조회 실패: \(error)")
            }
        }
    }

    func retrySaveRecord() {
        guard isSaveFailed, !isSavingRecord else { return }
        requestSaveRecord()
    }

    private func saveCurrentRound() {
        guard !hasSavedCurrentRound else { return }
        hasSavedCurrentRound = true
        pendingSaveScore = score
        requestSaveRecord()
    }

    /// 실패하면 목록은 마지막으로 성공한 서버 기록을 그대로 두고, 다시 저장할 수 있게 점수를 남겨 둔다.
    private func requestSaveRecord() {
        guard let score = pendingSaveScore else { return }

        let roundID = roundID
        isSavingRecord = true

        Task { [weak self] in
            guard let self else { return }

            do {
                try await saveClickerGameRecordUseCase.execute(score: score)
                guard roundID == self.roundID else { return }
                self.pendingSaveScore = nil
                self.isSaveFailed = false
                self.loadScoreRecords()
            } catch {
                Log.error("클리커 기록 저장 실패: \(error)")
                guard roundID == self.roundID else { return }
                self.isSaveFailed = true
            }

            self.isSavingRecord = false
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
