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

    /// 유료 토큰 총 구매량 데이터가 서버에 없어 정확한 사용률을 낼 수 없다.
    /// 서버가 해당 필드를 추가하기 전까지 고정값 0으로 둔다 (임의 추정값을 보여주지 않는다).
    let paidPercent = 0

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
