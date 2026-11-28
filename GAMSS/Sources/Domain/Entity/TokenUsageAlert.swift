//
//  TokenUsageAlert.swift
//  GAMSS
//
//  Created by cchanmi on 11/21/26.
//

/// 토큰 사용량이 임계치를 넘었을 때 채팅방 스낵바로 안내할 상태.
enum TokenUsageAlert: Equatable {
    /// 오늘 사용 가능한 토큰이 10% 이하로 남음.
    case low
    /// 오늘 사용 가능한 토큰을 전부 사용함.
    case exhausted
}
