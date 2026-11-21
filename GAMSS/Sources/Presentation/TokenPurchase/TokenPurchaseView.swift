//
//  TokenPurchaseView.swift
//  GAMSS
//
//  Created by cchanmi on 11/8/26.
//

import SwiftUI

struct TokenPurchaseView: View {
    @StateObject private var viewModel: TokenPurchaseViewModel
    @State private var isSettingPresented = false

    init(viewModel: TokenPurchaseViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }

    var body: some View {
        ZStack {
            GeometryReader { geo in
                Image("homeBackgroundPaper")
                    .resizable()
                    .scaledToFill()
                    .frame(width: geo.size.width, height: geo.size.height)
                    .clipped()
            }
            .ignoresSafeArea()

            VStack(alignment: .leading, spacing: 0) {
                NavigationBarView(leading: .logo) {
                    Button {
                        isSettingPresented = true
                    } label: {
                        Image("gear")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 24, height: 24)
                            .foregroundStyle(Color.colorGray900)
                    }
                }

                HStack(spacing: Spacing.spacing200) {
                    ForEach(viewModel.products) { product in
                        productCard(product)
                    }
                }
                .padding(.horizontal, Spacing.spacing350)
                .padding(.top, Spacing.spacing400)

                Spacer()
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .navigationDestination(isPresented: $isSettingPresented) {
            SettingView()
        }
        .safeAreaInset(edge: .bottom) {
            if let toastMessage = viewModel.toastMessage {
                ToastView(message: toastMessage)
                    .padding(.bottom, Spacing.spacing300)
            }
        }
        .animation(.easeInOut(duration: 0.2), value: viewModel.toastMessage)
        .task {
            await viewModel.loadProducts()
        }
    }

    private func productCard(_ product: PurchasableProduct) -> some View {
        Button {
            Task { await viewModel.purchase(productId: product.id) }
        } label: {
            Image(cardImageName(for: product.tokenAmount))
                .resizable()
                .scaledToFit()
                .opacity(viewModel.purchasingProductId == product.id ? 0.5 : 1)
        }
        .buttonStyle(.plain)
        .frame(maxWidth: .infinity)
    }

    private func cardImageName(for tokenAmount: Int) -> String {
        switch tokenAmount {
        case ..<500_000: "shopCard300k"
        case ..<1_000_000: "shopCard500k"
        default: "shopCard1m"
        }
    }
}
