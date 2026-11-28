//
//  TokenBalanceCenter.swift
//  GAMSS
//
//  Created by cchanmi on 11/29/26.
//

import Combine

/// 유료 토큰 구매가 성공해 잔액이 바뀌었음을 알린다. 구매 화면과 채팅 화면이 서로 다른
/// ViewModel이고 탭 전환만으로는 채팅 화면이 다시 로드되지 않기 때문에, 이미 떠 있는
/// 채팅 화면이 캐시된 토큰 사용량을 들고 있지 않도록 이 신호로 재조회를 트리거한다.
final class TokenBalanceCenter {
    static let shared = TokenBalanceCenter()

    let didChange = PassthroughSubject<Void, Never>()

    private init() {}
}
