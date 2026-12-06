//
//  AccountViewModelTests.swift
//  GAMSS
//
//  Created by cchanmi on 12/6/26.
//

import XCTest
@testable import GAMSS

private final class StubLogoutUseCase: LogoutUseCase {
    func logout() async throws { fatalError("not used in this test") }
}

private final class StubDeleteMemberUseCase: DeleteMemberUseCase {
    func execute() async throws { fatalError("not used in this test") }
}

private final class MockMemberRepository: MemberRepository {
    var stubbedTokenUsageResult: Result<TokenUsage, Error> = .failure(SummaryError.inferenceFailed())

    func deleteMember() async throws { fatalError("not used in this test") }
    func fetchMyProfile() async throws -> User { fatalError("not used in this test") }
    func updateNickname(_ nickname: String) async throws -> User { fatalError("not used in this test") }

    func fetchTokenUsage() async throws -> TokenUsage {
        try stubbedTokenUsageResult.get()
    }
}

@MainActor
final class AccountViewModelTests: XCTestCase {
    private func makeSUT(tokenUsageResult: Result<TokenUsage, Error>) -> AccountViewModel {
        let repository = MockMemberRepository()
        repository.stubbedTokenUsageResult = tokenUsageResult
        return AccountViewModel(
            logoutUseCase: StubLogoutUseCase(),
            deleteMemberUseCase: StubDeleteMemberUseCase(),
            getTokenUsageUseCase: GetTokenUsageUseCase(memberRepository: repository)
        )
    }

    func test_loadTokenUsage_setsFreePercentOnSuccess() async {
        let usage = TokenUsage(usedTokens: 60000, dailyLimit: 100000, exceeded: false, paidBalance: 5_000_000)
        let sut = makeSUT(tokenUsageResult: .success(usage))

        await sut.loadTokenUsage()

        XCTAssertEqual(sut.tokenUsagePercent, 60)
    }

    func test_loadTokenUsage_leavesPercentNilOnFailure() async {
        let sut = makeSUT(tokenUsageResult: .failure(SummaryError.inferenceFailed()))

        await sut.loadTokenUsage()

        XCTAssertNil(sut.tokenUsagePercent)
    }
}
