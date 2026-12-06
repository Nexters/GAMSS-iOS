//
//  AccountViewModel.swift
//  GAMSS
//
//  Created by LEEGEONJUN on 8/13/26.
//

import Combine
import Foundation

@MainActor
final class AccountViewModel: ObservableObject {
    private let logoutUseCase: LogoutUseCase
    private let deleteMemberUseCase: DeleteMemberUseCase
    private let getTokenUsageUseCase: GetTokenUsageUseCase
    private let userManager: UserManager
    private var toastDismissTask: Task<Void, Never>?

    @Published var errorMessage: String?
    @Published var toastMessage: String?
    @Published private(set) var tokenUsagePercent: Int?

    init(
        logoutUseCase: LogoutUseCase,
        deleteMemberUseCase: DeleteMemberUseCase,
        getTokenUsageUseCase: GetTokenUsageUseCase,
        userManager: UserManager = .shared
    ) {
        self.logoutUseCase = logoutUseCase
        self.deleteMemberUseCase = deleteMemberUseCase
        self.getTokenUsageUseCase = getTokenUsageUseCase
        self.userManager = userManager
    }

    func deleteMember() async {
        do {
            try await deleteMemberUseCase.execute()
        } catch NetworkError.noConnection {
            showToast("네트워크 연결을 확인해주세요")
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func logout() async {
        do {
            try await logoutUseCase.logout()
            userManager.user = nil
        } catch NetworkError.noConnection {
            showToast("네트워크 연결을 확인해주세요")
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    /// 계정 정보 화면의 "토큰 사용량" 요약 행 표시용 — 실패해도 별도 에러 UI 없이
    /// trailing text가 비어있는 상태로 둔다(요약 행은 상세 화면 진입을 막지 않는다).
    func loadTokenUsage() async {
        guard let usage = try? await getTokenUsageUseCase.execute() else { return }
        tokenUsagePercent = usage.freePercent
    }

    private func showToast(_ message: String) {
        toastMessage = message
        toastDismissTask?.cancel()
        toastDismissTask = Task { [weak self] in
            try? await Task.sleep(for: .seconds(2))
            guard !Task.isCancelled else { return }
            self?.toastMessage = nil
        }
    }
}
