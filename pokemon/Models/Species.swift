//
//  Species.swift
//  pokemon
//
//  Created by Soar on 2026-12-30.
//

import Foundation

// MARK: - Search response models (pokemonspecies query — home page)

struct SpeciesSearchResponse: Codable {
    let pokemonspecies: [Species]
    let pokemonspeciesAggregate: SpeciesAggregate?

    enum CodingKeys: String, CodingKey {
        case pokemonspecies
        case pokemonspeciesAggregate = "pokemonspecies_aggregate"
    }
}

struct SpeciesAggregate: Codable {
    let aggregate: AggregateCount?
}

struct AggregateCount: Codable {
    let count: Int
}

struct Species: Codable, Identifiable, Hashable {
    let id: Int
    let name: String
    let captureRate: Int?
    let color: PokemonColor?
    let pokemons: [Pokemon]

    enum CodingKeys: String, CodingKey {
        case id, name
        case captureRate = "capture_rate"
        case color = "pokemoncolor"
        case pokemons
    }
}

struct PokemonColor: Codable, Hashable {
    let name: String
}

struct Pokemon: Codable, Identifiable, Hashable {
    let id: Int
    let name: String
}
