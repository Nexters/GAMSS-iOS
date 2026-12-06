//
//  GameType.swift
//  GAMSS
//
//  Created by 이건준 on 12/4/26.
//

import Foundation

enum GameType: String {
    case clicker = "CLICKER"
}

/// 점수가 같으면 서버가 최신 기록을 먼저 내려준다.
enum GameRecordSort: String {
    case latest = "LATEST"
    case scoreDesc = "SCORE_DESC"
    case scoreAsc = "SCORE_ASC"
}
