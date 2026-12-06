//
//  AccountItem.swift
//  GAMSS
//
//  Created by LEEGEONJUN on 8/13/26.
//

import SwiftUI

enum AccountItem: CaseIterable, Identifiable {
    case changeNickname
    case email
    case tokenUsage
    case logout
    case withdraw

    var id: Self { self }

    var title: String {
        switch self {
        case .changeNickname:
            "닉네임 변경"
        case .email:
            "이메일"
        case .tokenUsage:
            "토큰 사용량"
        case .logout:
            "로그아웃"
        case .withdraw:
            "회원탈퇴"
        }
    }

    var titleColor: Color {
        switch self {
        case .withdraw:
            .colorRed
        case .changeNickname, .email, .tokenUsage, .logout:
            .colorGray950
        }
    }
}
