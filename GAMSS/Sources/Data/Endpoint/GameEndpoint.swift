//
//  GameEndpoint.swift
//  GAMSS
//
//  Created by 이건준 on 12/4/26.
//

import Foundation

enum GameEndpoint: Endpoint {
    case saveRecord(gameType: String, SaveGameRecordRequestDTO)
    case fetchMyRecords(gameType: String, sort: String, page: Int, size: Int)

    var path: String {
        switch self {
        case let .saveRecord(gameType, _):
            return "/api/games/\(gameType)/records"
        case let .fetchMyRecords(gameType, _, _, _):
            return "/api/games/\(gameType)/records/me"
        }
    }

    var method: HTTPMethod {
        switch self {
        case .saveRecord:
            return .post
        case .fetchMyRecords:
            return .get
        }
    }

    var parameters: [RequestParameter] {
        switch self {
        case let .saveRecord(_, request):
            return [.body(request)]
        case let .fetchMyRecords(_, sort, page, size):
            return [.query([
                "sort": sort,
                "page": String(page),
                "size": String(size)
            ])]
        }
    }

    var header: HTTPHeader {
        .authorization
    }
}
