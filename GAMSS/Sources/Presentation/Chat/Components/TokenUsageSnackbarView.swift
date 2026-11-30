//
//  TokenUsageSnackbarView.swift
//  GAMSS
//
//  Created by cchanmi on 11/21/26.
//

import SwiftUI

/// 토큰 사용량 임계치(LOW/EXHAUSTED)를 ChatComposerView 바로 위에 안내하는 배너.
/// 자동으로 사라지지 않는다 — EXHAUSTED는 구매하기로 이어지고, LOW는 안내만 한다.
struct TokenUsageSnackbarView: View {
    let alert: TokenUsageAlert
    let onPurchase: () -> Void

    var body: some View {
        HStack(spacing: Spacing.spacing050) {
            Image(alert.iconName)
                .resizable()
                .frame(width: 20, height: 20)

            Text(alert.message)
                .typography(.body4Medium)
                .foregroundStyle(Color.colorWhite)
                .fixedSize(horizontal: false, vertical: true)

            if alert == .exhausted {
                Spacer(minLength: Spacing.spacing100)

                Button(action: onPurchase) {
                    Text("구매하기")
                        .typography(.body5Medium)
                        .foregroundStyle(Color.colorWhite)
                }
            }
        }
        .padding(.horizontal, Spacing.spacing200)
        .frame(height: 40)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.colorGray900)
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .padding(.horizontal, Spacing.spacing350)
    }
}

private extension TokenUsageAlert {
    var message: String {
        switch self {
        case .low: "오늘 사용 가능한 토큰이 10% 남았어요."
        case .exhausted: "오늘 사용 가능한 토큰을 전부 사용했어요."
        }
    }

    var iconName: String {
        switch self {
        case .low: "iconTokenWarningLow"
        case .exhausted: "iconTokenWarning"
        }
    }
}

#Preview("낮음") {
    TokenUsageSnackbarView(alert: .low, onPurchase: {})
}

#Preview("소진") {
    TokenUsageSnackbarView(alert: .exhausted, onPurchase: {})
}
