//
//  TokenUsageProgressBarView.swift
//  GAMSS
//
//  Created by cchanmi on 12/6/26.
//

import SwiftUI

struct TokenUsageProgressBarView: View {
    let percent: Int

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                Rectangle()
                    .fill(Color.colorGray075)
                    .overlay(
                        Rectangle()
                            .strokeBorder(Color.colorGray900, lineWidth: 1)
                    )

                Rectangle()
                    .fill(Color.colorGray800)
                    .overlay(
                        Rectangle()
                            .strokeBorder(Color.colorGray900, lineWidth: 1)
                    )
                    .frame(width: geometry.size.width * CGFloat(percent) / 100)
            }
        }
        .frame(height: 8)
    }
}

#Preview {
    VStack(spacing: 16) {
        TokenUsageProgressBarView(percent: 0)
        TokenUsageProgressBarView(percent: 60)
        TokenUsageProgressBarView(percent: 100)
    }
    .padding()
}
