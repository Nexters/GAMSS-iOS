//
//  TokenUsageDetailViewModelTests.swift
//  GAMSS
//
//  Created by cchanmi on 12/6/26.
//

import XCTest
@testable import GAMSS

private final class MockMemberRepository: MemberRepository {
    var stubbedResult: Result<TokenUsage, Error> = .failure(SummaryError.inferenceFailed())

    func deleteMember() async throws { fatalError("not used in this test") }
    func fetchMyProfile() async throws -> User { fatalError("not used in this test") }
    func updateNickname(_ nickname: String) async throws -> User { fatalError("not used in this test") }

    func fetchTokenUsage() async throws -> TokenUsage {
        try stubbedResult.get()
    }
}

@MainActor
final class TokenUsageDetailViewModelTests: XCTestCase {
    private func makeSUT(result: Result<TokenUsage, Error>) -> TokenUsageDetailViewModel {
        let repository = MockMemberRepository()
        repository.stubbedResult = result
        return TokenUsageDetailViewModel(getTokenUsageUseCase: GetTokenUsageUseCase(memberRepository: repository))
    }

    func test_load_setsTokenUsageOnSuccess() async {
        let usage = TokenUsage(usedTokens: 60000, dailyLimit: 100000, exceeded: false)
        let sut = makeSUT(result: .success(usage))

        await sut.load()

        XCTAssertEqual(sut.tokenUsage, usage)
        XCTAssertNil(sut.errorMessage)
        XCTAssertFalse(sut.isLoading)
    }

    func test_load_setsErrorMessageOnFailure() async {
        let sut = makeSUT(result: .failure(SummaryError.inferenceFailed()))

        await sut.load()

        XCTAssertEqual(sut.errorMessage, "토큰 사용량을 불러오지 못했어요")
        XCTAssertNil(sut.tokenUsage)
    }

    func test_paidPercent_isFixedPlaceholderZero() {
        let sut = makeSUT(result: .failure(SummaryError.inferenceFailed()))

        XCTAssertEqual(sut.paidPercent, 0)
    }
}
