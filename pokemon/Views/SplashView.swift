//
//  SplashView.swift
//  pokemon
//
//  Created by Soar on 2026-12-30.
//

import SwiftUI

struct SplashView: View {
    var onFinished: () -> Void

    var body: some View {
        VStack(spacing: 14) {
            Spacer()
            Image(systemName: "sparkles")
                .font(.system(size: 52))
                .foregroundStyle(.yellow)
            Text("Pokémon")
                .font(.system(size: 48, weight: .heavy, design: .rounded))
            Text("Search")
                .font(.system(size: 34, weight: .light, design: .rounded))
                .foregroundStyle(.secondary)
            Text("Powered by PokéAPI GraphQL")
                .font(.footnote)
                .foregroundStyle(.tertiary)
            Spacer()
            ProgressView()
                .padding(.bottom, 64)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemGroupedBackground))
        .task {
            try? await Task.sleep(for: .seconds(1.8))
            onFinished()
        }
    }
}

#Preview {
    SplashView {}
}
