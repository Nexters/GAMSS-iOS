//
//  ClickerCharacterBoardView.swift
//  GAMSS
//
//  Created by 이건준 on 11/16/26.
//

import SwiftUI

/// 외곽선 아래에 실루엣을 두고, 클릭 진행도만큼 발부터 머리 쪽으로 올린다.
struct ClickerCharacterBoardView: View {
    let fillProgress: Double
    var boardSize: CGFloat = 268

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: Radius.radius050)
                .fill(Color.colorWhite)
                .shadow(color: Color.colorBlack.opacity(0.08), radius: 10, y: 4)
                .overlay(
                    RoundedRectangle(cornerRadius: Radius.radius050)
                        .stroke(Color.colorGray950, lineWidth: 1.5)
                )

            character
                .padding(boardSize * 0.14)
        }
        .frame(width: boardSize, height: boardSize)
        .rotationEffect(.degrees(3))
        .animation(.easeOut(duration: 0.12), value: fillProgress)
    }

    private var character: some View {
        ZStack {
            Image("angry_clicker_background")
                .resizable()
                .scaledToFit()
                .opacity(0)

            Image("angry_clicker_fill")
                .resizable()
                .scaledToFit()
                .mask {
                    GeometryReader { geo in
                        VStack(spacing: 0) {
                            Spacer(minLength: 0)
                            Rectangle()
                                .frame(height: geo.size.height * fillProgress)
                        }
                    }
                }

            Image("angry_clicker_outline")
                .resizable()
                .scaledToFit()
        }
    }
}

#Preview {
    VStack(spacing: 24) {
        ClickerCharacterBoardView(fillProgress: 0)
        ClickerCharacterBoardView(fillProgress: 0.45)
        ClickerCharacterBoardView(fillProgress: 1)
    }
    .padding()
    .background(Color.colorGray025)
}
