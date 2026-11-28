//
//  TabSelectionCoordinator.swift
//  GAMSS
//
//  Created by cchanmi on 11/21/26.
//

import Combine

/// MainTabView의 선택된 탭을 환경에 공유해, 네비게이션 스택 깊이 들어간 화면(채팅 등)에서도
/// 탭을 바꿀 수 있게 한다.
@MainActor
final class TabSelectionCoordinator: ObservableObject {
    @Published var selectedTab: MainTab = .home
}
