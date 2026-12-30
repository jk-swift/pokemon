//
//  SearchViewModel.swift
//  pokemon
//
//  Created by Soar on 2026-12-30.
//

import Foundation
import Observation

@Observable
final class SearchViewModel {
    private let pageSize = 20

    var keyword: String = ""

    private(set) var results: [Species] = []
    private(set) var totalCount: Int = 0
    /// 0-based index of the last loaded page.
    private(set) var currentPage: Int = 0
    private(set) var isLoading: Bool = false
    private(set) var errorMessage: String?
    private(set) var hasSearched: Bool = false

    private let service = PokeAPIService.shared

    var totalPages: Int {
        max(1, Int((Double(totalCount) + Double(pageSize) - 1) / Double(pageSize)))
    }

    var canLoadMore: Bool {
        !isLoading && hasSearched && !results.isEmpty && currentPage + 1 < totalPages
    }

    /// search from page 1
    func search() async {
        let trimmed = keyword.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        isLoading = true
        errorMessage = nil
        defer {
            isLoading = false
            hasSearched = true
        }
        do {
            let response = try await service.searchSpecies(
                keyword: trimmed, limit: pageSize, offset: 0
            )
            results = response.pokemonspecies
            totalCount = response.pokemonspeciesAggregate?.aggregate?.count ?? results.count
            currentPage = 0
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    /// load the next page
    func loadNextPage() async {
        guard canLoadMore else { return }
        let trimmed = keyword.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        isLoading = true
        defer { isLoading = false }
        do {
            let offset = (currentPage + 1) * pageSize
            let response = try await service.searchSpecies(
                keyword: trimmed, limit: pageSize, offset: offset
            )
            // De-duplicate by id so a row is never rendered twice.
            let knownIDs = Set(results.map(\.id))
            results += response.pokemonspecies.filter { !knownIDs.contains($0.id) }
            currentPage += 1
            if let count = response.pokemonspeciesAggregate?.aggregate?.count {
                totalCount = count
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
