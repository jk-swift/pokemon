//
//  SearchView.swift
//  pokemon
//
//  Created by Soar on 2026-12-30.
//

import SwiftUI

struct SearchView: View {
    @Bindable var viewModel: SearchViewModel
    // Tracks the search field's focus so an outside tap can resign it.
    @FocusState private var isSearchFocused: Bool

    var body: some View {
        VStack(spacing: 0) {
            title
                .simultaneousGesture(dismissKeyboard)
            searchBar
            content
                .simultaneousGesture(dismissKeyboard)
        }
        .toolbar(.hidden, for: .navigationBar)
        .background(Color(.systemGroupedBackground))
    }

    // Tapping anywhere outside the search field dismisses the keyboard.
    private var dismissKeyboard: some Gesture {
        TapGesture().onEnded { isSearchFocused = false }
    }

    // MARK: - Title (in content, since the nav bar is hidden)

    private var title: some View {
        HStack {
            Text("Pokémon Search")
                .font(.largeTitle.weight(.bold))
            Spacer()
        }
        .padding(.horizontal)
        .padding(.top, 8)
    }

    // MARK: - Search bar

    private var searchBar: some View {
        HStack(spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(.secondary)
                TextField("Search species name…", text: $viewModel.keyword)
                    .textFieldStyle(.plain)
                    .focused($isSearchFocused)
                    .submitLabel(.search)
                    .onSubmit { Task { await viewModel.search() } }
                if !viewModel.keyword.isEmpty {
                    Button {
                        viewModel.keyword = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(.secondary)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Clear")
                }
            }
            .padding(10)
            .background(Color(.secondarySystemGroupedBackground), in: Capsule())

            Button("Search") {
                Task { await viewModel.search() }
            }
            .buttonStyle(.borderedProminent)
            .tint(.yellow)
            .disabled(viewModel.keyword.trimmingCharacters(in: .whitespaces).isEmpty)
        }
        .padding()
    }

    // MARK: - Content states

    @ViewBuilder
    private var content: some View {
        if viewModel.isLoading, viewModel.results.isEmpty {
            VStack(spacing: 12) {
                Spacer()
                ProgressView()
                Text("Searching PokéAPI…")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                Spacer()
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else if !viewModel.hasSearched {
            VStack(spacing: 12) {
                Spacer()
                Image(systemName: "sparkles")
                    .font(.system(size: 44))
                    .foregroundStyle(.yellow)
                Text("Search Pokémon species")
                    .font(.headline)
                Text("Type a name fragment above and tap Search.\nThe button stays gray until you type something.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                Spacer()
                Spacer()
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else if viewModel.results.isEmpty {
            if let error = viewModel.errorMessage {
                ContentUnavailableView(
                    "Search failed",
                    systemImage: "exclamationmark.triangle",
                    description: Text(error)
                )
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ContentUnavailableView(
                    "No results",
                    systemImage: "magnifyingglass",
                    description: Text("No species matched “\(viewModel.keyword)”.")
                )
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        } else {
            resultsList
        }
    }

    // MARK: - Results list

    private var resultsList: some View {
        VStack(spacing: 10) {
            HStack {
                Text(resultCountText)
                Spacer()
                if viewModel.totalPages > 1 {
                    Text("Page \(viewModel.currentPage + 1) / \(viewModel.totalPages)")
                }
            }
            .font(.footnote)
            .foregroundStyle(.secondary)
            .padding(.horizontal)

            if let error = viewModel.errorMessage {
                Text(error)
                    .font(.caption)
                    .foregroundStyle(.red)
                    .padding(.horizontal)
            }

            ScrollView {
                LazyVStack(spacing: 14) {
                    ForEach(viewModel.results) { species in
                        SpeciesCardView(species: species)
                            .onAppear {
                                if species.id == viewModel.results.last?.id {
                                    Task { await viewModel.loadNextPage() }
                                }
                            }
                    }
                    if viewModel.isLoading {
                        ProgressView()
                            .padding(.vertical, 14)
                    }
                }
                .padding(.horizontal)
                .padding(.bottom, 24)
            }
        }
    }

    private var resultCountText: String {
        let count = viewModel.totalCount
        return "\(count) result\(count == 1 ? "" : "s")"
    }
}

#Preview {
    NavigationStack {
        SearchView(viewModel: SearchViewModel())
    }
}
