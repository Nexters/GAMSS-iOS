//
//  TokenUsageDetailViewModel.swift
//  GAMSS
//
//  Created by cchanmi on 12/6/26.
//

import Combine
import Foundation

@MainActor
final class TokenUsageDetailViewModel: ObservableObject {
    @Published private(set) var tokenUsage: TokenUsage?
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?

    private let getTokenUsageUseCase: GetTokenUsageUseCase

    init(getTokenUsageUseCase: GetTokenUsageUseCase) {
        self.getTokenUsageUseCase = getTokenUsageUseCase
    }

    func load() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            tokenUsage = try await getTokenUsageUseCase.execute()
        } catch {
            errorMessage = "토큰 사용량을 불러오지 못했어요"
        }
    }
}
