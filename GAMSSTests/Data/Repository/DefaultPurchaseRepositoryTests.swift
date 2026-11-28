//
//  DefaultPurchaseRepositoryTests.swift
//  GAMSS
//
//  Created by cchanmi on 11/8/26.
//

import XCTest
@testable import GAMSS

private final class MockNetworkRequesting: NetworkRequesting {
    var stubbedData: Data?
    var stubbedError: Error?
    private(set) var lastEndpoint: Endpoint?

    func request<T: Decodable & Sendable>(
        _ endpoint: Endpoint,
        responseType: T.Type,
        isRetryAfterReissue: Bool
    ) async throws -> T {
        lastEndpoint = endpoint
        if let stubbedError { throw stubbedError }
        guard let stubbedData else { fatalError("stubbedData not set") }
        return try JSONDecoder().decode(T.self, from: stubbedData)
    }
}

final class DefaultPurchaseRepositoryTests: XCTestCase {
    func test_purchaseResult_forPurchaseInvalid_failsAndFinishes() {
        let error = NetworkError.httpError(statusCode: 400, code: "PURCHASE_INVALID")

        let (result, shouldFinish) = DefaultPurchaseRepository.purchaseResult(for: error)

        XCTAssertTrue(shouldFinish)
        guard case .failed = result else { return XCTFail("expected .failed, got \(result)") }
    }

    func test_purchaseResult_forPurchaseCancelled_failsAndFinishes() {
        let error = NetworkError.httpError(statusCode: 409, code: "PURCHASE_CANCELLED")

        let (result, shouldFinish) = DefaultPurchaseRepository.purchaseResult(for: error)

        XCTAssertTrue(shouldFinish)
        guard case .failed = result else { return XCTFail("expected .failed, got \(result)") }
    }

    func test_purchaseResult_forProductUnavailable_failsWithoutFinishing() {
        let error = NetworkError.httpError(statusCode: 409, code: "PAYMENT_PRODUCT_UNAVAILABLE")

        let (result, shouldFinish) = DefaultPurchaseRepository.purchaseResult(for: error)

        XCTAssertFalse(shouldFinish)
        XCTAssertEqual(result, .failed(reason: "현재 판매 중인 상품이 아니에요"))
    }

    func test_purchaseResult_forStoreUnavailable_failsWithoutFinishing() {
        let error = NetworkError.httpError(statusCode: 503, code: "PAYMENT_STORE_UNAVAILABLE")

        let (result, shouldFinish) = DefaultPurchaseRepository.purchaseResult(for: error)

        XCTAssertFalse(shouldFinish)
        XCTAssertEqual(result, .failed(reason: "일시적으로 결제를 확인할 수 없어요. 잠시 후 다시 시도해주세요"))
    }

    func test_purchaseResult_forInvalidInput_failsWithoutFinishing() {
        let error = NetworkError.httpError(statusCode: 400, code: "INVALID_INPUT")

        let (result, shouldFinish) = DefaultPurchaseRepository.purchaseResult(for: error)

        XCTAssertFalse(shouldFinish)
        XCTAssertEqual(result, .failed(reason: "구매 정보를 확인할 수 없어요. 잠시 후 다시 시도해주세요"))
    }

    func test_purchaseResult_forUnauthorized_failsWithoutFinishing() {
        let error = NetworkError.httpError(statusCode: 401, code: "UNAUTHORIZED")

        let (result, shouldFinish) = DefaultPurchaseRepository.purchaseResult(for: error)

        XCTAssertFalse(shouldFinish)
        XCTAssertEqual(result, .failed(reason: "로그인이 만료됐어요. 다시 로그인해주세요"))
    }

    func test_purchaseResult_forExpiredToken_failsWithoutFinishing() {
        let error = NetworkError.httpError(statusCode: 401, code: "EXPIRED_TOKEN")

        let (result, shouldFinish) = DefaultPurchaseRepository.purchaseResult(for: error)

        XCTAssertFalse(shouldFinish)
        XCTAssertEqual(result, .failed(reason: "로그인이 만료됐어요. 다시 로그인해주세요"))
    }

    func test_purchaseResult_forWithdrawnMember_failsWithoutFinishing() {
        let error = NetworkError.httpError(statusCode: 403, code: "WITHDRAWN_MEMBER")

        let (result, shouldFinish) = DefaultPurchaseRepository.purchaseResult(for: error)

        XCTAssertFalse(shouldFinish)
        XCTAssertEqual(result, .failed(reason: "탈퇴한 계정으로는 구매할 수 없어요"))
    }

    func test_purchaseResult_forPurchaseAccessDenied_failsWithoutFinishing() {
        let error = NetworkError.httpError(statusCode: 403, code: "PURCHASE_ACCESS_DENIED")

        let (result, shouldFinish) = DefaultPurchaseRepository.purchaseResult(for: error)

        XCTAssertFalse(shouldFinish)
        XCTAssertEqual(result, .failed(reason: "구매한 계정과 다른 계정으로 로그인되어 있어요. 구매한 계정으로 로그인하면 지급될 수 있어요"))
    }

    func test_purchaseResult_forNonHTTPError_failsWithoutFinishing() {
        let error = NetworkError.decodingError

        let (result, shouldFinish) = DefaultPurchaseRepository.purchaseResult(for: error)

        XCTAssertFalse(shouldFinish)
        XCTAssertEqual(result, .failed(reason: "구매 처리 중 오류가 발생했어요. 잠시 후 다시 시도해주세요"))
    }

    func test_purchaseResult_forUnknownCode_failsWithoutFinishingUsingGenericMessage() {
        let error = NetworkError.httpError(statusCode: 500, code: "SOMETHING_NEW")

        let (result, shouldFinish) = DefaultPurchaseRepository.purchaseResult(for: error)

        XCTAssertFalse(shouldFinish)
        XCTAssertEqual(result, .failed(reason: "구매 처리 중 오류가 발생했어요. 잠시 후 다시 시도해주세요"))
    }
}
