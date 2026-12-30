//
//  PokemonDetail.swift
//  pokemon
//
//  Created by Soar on 2026-12-30.
//

import Foundation

// MARK: - Detail response models (pokemon query — detail page)

struct PokemonDetailResponse: Codable {
    let pokemon: [PokemonDetail]
}

struct PokemonDetail: Codable {
    let id: Int
    let name: String
    let height: Int?
    let weight: Int?
    let abilities: [PokemonAbility]

    enum CodingKeys: String, CodingKey {
        case id, name, height, weight
        case abilities = "pokemonabilities"
    }
}

struct PokemonAbility: Codable, Hashable {
    let isHidden: Bool
    let slot: Int
    let ability: AbilityRef

    enum CodingKeys: String, CodingKey {
        case isHidden = "is_hidden"
        case slot
        case ability
    }
}

struct AbilityRef: Codable, Hashable {
    let name: String
}
