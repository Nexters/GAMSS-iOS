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
            Image("angry_clicker_background")
                .resizable()
                .scaledToFit()

            character
                .padding(64)
        }
        .frame(width: boardSize, height: boardSize)
        .animation(.easeOut(duration: 0.12), value: fillProgress)
    }

    private var character: some View {
        Image("angry_clicker_empty")
            .resizable()
            .scaledToFit()
            .overlay {
                GeometryReader { geo in
                    let fillWidth = geo.size.width * (394.0 / 405.0)
                    let fillHeight = geo.size.height * (380.0 / 385.0)

                    ZStack(alignment: .trailing) {
                        Image("angry_clicker_fill")
                            .resizable()
                            .frame(width: fillWidth, height: fillHeight)

                        Image("angry_clicker_outline")
                            .resizable()
                            .frame(width: geo.size.width, height: geo.size.height)
                    }
                    .frame(width: geo.size.width, height: geo.size.height)
                    .mask {
                        VStack(spacing: 0) {
                            Spacer(minLength: 0)
                            Rectangle()
                                .frame(height: geo.size.height * fillProgress)
                        }
                    }
                }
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
