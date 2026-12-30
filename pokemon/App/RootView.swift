//
//  RootView.swift
//  pokemon
//
//  Created by Soar on 2026-12-30.
//

import SwiftUI

struct RootView: View {
    @State private var searchViewModel = SearchViewModel()

    var body: some View {
        NavigationStack {
            SearchView(viewModel: searchViewModel)
                .navigationDestination(for: Pokemon.self) { pokemon in
                    DetailView(pokemon: pokemon)
                }
        }
    }
}

#Preview {
    RootView()
}
