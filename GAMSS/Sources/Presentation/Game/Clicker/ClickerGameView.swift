//
//  ClickerGameView.swift
//  GAMSS
//
//  Created by 이건준 on 11/16/26.
//

import SwiftUI

struct ClickerGameView: View {
    @StateObject private var viewModel: ClickerGameViewModel
    @SwiftUI.Environment(\.dismiss) private var dismiss
    
    init(viewModel: ClickerGameViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }
    
    var body: some View {
        ZStack {
            VStack(spacing: 0) {
                NavigationBarView(leading: .backButton, onBack: { dismiss() })
                
                statsRow
                    .padding(.horizontal, Spacing.spacing600)
                    .padding(.top, 30)

                bonusLabels
                    .padding(.top, Spacing.spacing300)
                
                GeometryReader { geo in
                    let boardSize = min(geo.size.width - 40, geo.size.height)
                    ClickerCharacterBoardView(
                        fillProgress: viewModel.fillProgress,
                        boardSize: boardSize,
                        celebrationTrigger: viewModel.celebrationTrigger
                    )
                        .frame(width: geo.size.width, height: geo.size.height)
                }
                
                keysRow
                    .padding(.bottom, 42)
            }
            
            if let countdown = viewModel.countdown {
                countdownOverlay(count: countdown)
            }
            
            if viewModel.isShowingScoreBoard {
                ClickerScoreBoardOverlay(
                    records: viewModel.scoreRecords,
                    isSaveFailed: viewModel.isSaveFailed,
                    isSavingRecord: viewModel.isSavingRecord,
                    onRetrySave: viewModel.retrySaveRecord,
                    onRestart: viewModel.restart,
                    onExit: { dismiss() }
                )
                .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.25), value: viewModel.isShowingScoreBoard)
        .hidesTabBar()
        .onAppear(perform: viewModel.start)
        .onDisappear(perform: viewModel.stop)
    }
    
    private func countdownOverlay(count: Int) -> some View {
        ZStack {
            Color.colorBlack
                .opacity(0.6)
                .ignoresSafeArea()
            
            Image("clicker_countdown_\(count)")
                .id(count)
                .transition(.scale(scale: 1.2).combined(with: .opacity))
        }
        .animation(.easeOut(duration: 0.25), value: count)
    }
    
    private var statsRow: some View {
        HStack(alignment: .center, spacing: 36) {
            timerColumn
                .frame(maxWidth: .infinity)
            
            scoreBox
            
            restartColumn
                .frame(maxWidth: .infinity)
        }
    }
    
    private var timerColumn: some View {
        VStack(spacing: Spacing.spacing025) {
            Image("clock")
                .frame(width: 24, height: 24)
                .foregroundStyle(Color.colorGray900)
            Text(viewModel.formattedTime)
                .typography(.subtitle3)
                .monospacedDigit()
                .foregroundStyle(Color.colorGray900)
        }
    }
    
    private var scoreBox: some View {
        Text("\(viewModel.formattedScore) 점")
            .typography(.title2)
            .monospacedDigit()
            .foregroundStyle(Color.colorGray900)
            .lineLimit(1)
            .fixedSize(horizontal: true, vertical: false)
            .padding(Spacing.spacing300)
            .overlay(
                Rectangle()
                    .stroke(Color.colorGray950, lineWidth: 1.5)
            )
    }

    /// 문구가 나타나도 아래 보드가 밀리지 않도록 두 줄 자리를 항상 차지하고, 투명도만 바꾼다.
    private var bonusLabels: some View {
        VStack(spacing: Spacing.spacing050) {
            bonusLabel(viewModel.visibleCompletionBonus.map { "클리어 보너스 +\($0)" })
            bonusLabel(viewModel.visibleTimeBonus.map { "시간 보너스 +\($0)" })
        }
        .animation(.easeOut(duration: 0.2), value: viewModel.visibleCompletionBonus)
        .animation(.easeOut(duration: 0.2), value: viewModel.visibleTimeBonus)
    }

    private func bonusLabel(_ text: String?) -> some View {
        Text(text ?? " ")
            .typography(.subtitle4)
            .monospacedDigit()
            .foregroundStyle(Color.colorGray900)
            .opacity(text == nil ? 0 : 1)
    }
    
    private var restartColumn: some View {
        Button(action: viewModel.restart) {
            VStack(spacing: Spacing.spacing025) {
                Image("arrow_clock_wise")
                    .frame(width: 24, height: 24)
                    .foregroundStyle(Color.colorGray900)
                Text("다시하기")
                    .typography(.subtitle3)
                    .foregroundStyle(Color.colorGray900)
            }
        }
        .buttonStyle(.plain)
    }
    
    private var keysRow: some View {
        HStack {
            ClickerKeycapView(
                isEnabled: viewModel.isPlaying,
                action: handleTap
            )
            Spacer()
            ClickerKeycapView(
                isEnabled: viewModel.isPlaying,
                action: handleTap
            )
        }
        .padding(.horizontal, Spacing.spacing350)
    }
    
    private func handleTap() {
        viewModel.tap()
    }
}

private struct ClickerScoreBoardOverlay: View {
    let records: [ClickerScoreRecord]
    let isSaveFailed: Bool
    let isSavingRecord: Bool
    let onRetrySave: () -> Void
    let onRestart: () -> Void
    let onExit: () -> Void
    
    var body: some View {
        ZStack {
            Color.colorBlack
                .opacity(0.6)
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                Text("내 점수")
                    .typography(.subtitle2)
                    .foregroundStyle(Color.colorGray900)
                    .padding(.top, 28)
                    .padding(.bottom, isSaveFailed ? 12 : 24)

                if isSaveFailed {
                    saveFailureNotice
                        .padding(.bottom, 16)
                }
                
                dashedDivider
                    .padding(.bottom, 18)
                
                VStack(spacing: 12) {
                    ForEach(0..<10, id: \.self) { index in
                        let record = index < records.count ? records[index] : nil
                        scoreRow(rank: index + 1, record: record)
                    }
                }
                .padding(.horizontal, 12)
                .padding(.bottom, 18)
                
                dashedDivider
                    .padding(.bottom, 24)
                
                HStack(spacing: 8) {
                    Button(action: onRestart) {
                        Text("다시하기")
                            .typography(.title5)
                            .foregroundStyle(Color.colorGray600)
                            .frame(maxWidth: .infinity)
                            .frame(height: 52)
                            .background(Color.colorGray100)
                            .clipShape(RoundedRectangle(cornerRadius: Radius.radius200))
                    }
                    .buttonStyle(.plain)
                    
                    Button(action: onExit) {
                        Text("종료")
                            .typography(.title5)
                            .foregroundStyle(Color.colorWhite)
                            .frame(maxWidth: .infinity)
                            .frame(height: 52)
                            .background(Color.colorGray950)
                            .clipShape(RoundedRectangle(cornerRadius: Radius.radius200))
                    }
                    .buttonStyle(.plain)
                }
                .padding(.bottom, 40)
            }
            .padding(.horizontal, 28)
            .background {
                Image("clicker_result_background")
                    .resizable()
            }
            .padding(.horizontal, 18)
        }
    }
    
    private var saveFailureNotice: some View {
        HStack(spacing: 8) {
            Text("이번 기록을 저장하지 못했어요")
                .typography(.body5Medium)
                .foregroundStyle(Color.colorRed)

            Button(action: onRetrySave) {
                Text(isSavingRecord ? "저장 중..." : "다시 저장")
                    .typography(.body5Medium)
                    .foregroundStyle(Color.colorGray900)
                    .underline()
            }
            .buttonStyle(.plain)
            .disabled(isSavingRecord)
        }
    }

    private var dashedDivider: some View {
        GeometryReader { geo in
            Path { path in
                path.move(to: CGPoint(x: 0, y: 0.5))
                path.addLine(to: CGPoint(x: geo.size.width, y: 0.5))
            }
            .stroke(
                Color.colorGray300,
                style: StrokeStyle(lineWidth: 1, dash: [4, 4])
            )
        }
        .frame(height: 1)
    }
    
    private func scoreRow(rank: Int, record: ClickerScoreRecord?) -> some View {
        HStack {
            Text("\(rank)")
                .typography(.body4Regular)
                .monospacedDigit()
                .foregroundStyle(Color.colorGray800)
                .frame(width: 28, alignment: .leading)
            
            Spacer()
            
            Text(record.map { "\($0.score)점" } ?? "0점")
                .typography(.body4Regular)
                .monospacedDigit()
                .foregroundStyle(Color.colorGray800)
            
            Spacer()
            
            Text(record?.formattedDate ?? "-")
                .typography(.body4Regular)
                .monospacedDigit()
                .foregroundStyle(Color.colorGray800)
                .frame(width: 92, alignment: .trailing)
        }
    }
}

#Preview {
    NavigationStack {
        let gameRepository = DefaultGameRepository(networkManager: NetworkManager.shared)
        ClickerGameView(
            viewModel: ClickerGameViewModel(
                saveClickerGameRecordUseCase: DefaultSaveClickerGameRecordUseCase(gameRepository: gameRepository),
                fetchClickerGameRecordsUseCase: DefaultFetchClickerGameRecordsUseCase(gameRepository: gameRepository)
            )
        )
            .background(NavigationBarHider())
    }
}
