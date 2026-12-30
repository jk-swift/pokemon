//
//  DetailViewModel.swift
//  pokemon
//
//  Created by Soar on 2026-12-30.
//

import Foundation
import Observation

@Observable
final class DetailViewModel {
    private(set) var detail: PokemonDetail?
    private(set) var isLoading: Bool = false
    private(set) var errorMessage: String?

    private let service = PokeAPIService.shared

    func load(id: Int) async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        do {
            detail = try await service.pokemonDetail(id: id)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
