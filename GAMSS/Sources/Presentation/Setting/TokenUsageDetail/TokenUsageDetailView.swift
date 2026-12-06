//
//  TokenUsageDetailView.swift
//  GAMSS
//
//  Created by cchanmi on 12/6/26.
//

import SwiftUI

struct TokenUsageDetailView: View {
    @StateObject private var viewModel: TokenUsageDetailViewModel
    @EnvironmentObject private var tabSelection: TabSelectionCoordinator
    @SwiftUI.Environment(\.dismiss) private var dismiss

    init(viewModel: TokenUsageDetailViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            NavigationBarView(title: "토큰 사용량", onBack: { dismiss() })

            content
                .padding(.horizontal, 18)
                .padding(.top, Spacing.spacing300)

            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Color.colorWhite)
        .hidesTabBar()
        .task { await viewModel.load() }
    }

    @ViewBuilder
    private var content: some View {
        if viewModel.isLoading {
            ProgressView()
                .frame(maxWidth: .infinity)
                .padding(.top, Spacing.spacing600)
        } else if let errorMessage = viewModel.errorMessage {
            errorContent(errorMessage)
        } else if let usage = viewModel.tokenUsage {
            VStack(spacing: Spacing.spacing300) {
                card(title: "무료 토큰", percent: usage.freePercent) {
                    Text("오전 5:00에 초기화")
                        .typography(.caption3)
                        .foregroundStyle(Color.colorGray600)
                }

                card(title: "유료 토큰", percent: viewModel.paidPercent) {
                    Button(action: navigateToShop) {
                        Text("구매하기")
                            .typography(.body5Medium)
                            .foregroundStyle(Color.colorGray900)
                            .underline()
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    @ViewBuilder
    private func card<Trailing: View>(
        title: String,
        percent: Int,
        @ViewBuilder trailing: () -> Trailing
    ) -> some View {
        VStack(alignment: .leading, spacing: Spacing.spacing200) {
            HStack {
                Text(title)
                    .typography(.subtitle4)
                    .foregroundStyle(Color.colorGray900)

                Spacer()

                trailing()
            }

            TokenUsageProgressBarView(percent: percent)

            HStack {
                Spacer()

                Text("\(percent)% 사용됨")
                    .typography(.body5Medium)
                    .foregroundStyle(Color.colorGray900)
            }
        }
        .padding(Spacing.spacing300)
        .overlay(
            Rectangle()
                .strokeBorder(Color.colorGray950, lineWidth: 1)
        )
    }

    private func errorContent(_ message: String) -> some View {
        VStack(spacing: Spacing.spacing200) {
            Text(message)
                .typography(.body5Medium)
                .foregroundStyle(Color.colorGray900)

            Button("다시 시도") {
                Task { await viewModel.load() }
            }
            .typography(.body5Medium)
            .foregroundStyle(Color.colorGray900)
            .buttonStyle(.plain)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, Spacing.spacing600)
    }

    private func navigateToShop() {
        tabSelection.selectedTab = .shop
        dismiss()
    }
}

#Preview {
    NavigationStack {
        TokenUsageDetailView(
            viewModel: TokenUsageDetailViewModel(
                getTokenUsageUseCase: GetTokenUsageUseCase(
                    memberRepository: DefaultMemberRepository(
                        networkManager: NetworkManager.shared,
                        tokenStorage: .shared
                    )
                )
            )
        )
    }
    .environmentObject(TabSelectionCoordinator())
}
