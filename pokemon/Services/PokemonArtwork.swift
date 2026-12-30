//
//  PokemonArtwork.swift
//  pokemon
//
//  Created by Soar on 2026-12-30.
//

import Foundation

/// Pokémon images url
enum PokemonArtwork {
    static func spriteURL(for id: Int) -> URL {
        URL(string: "https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/\(id).png")!
    }

    static func officialArtworkURL(for id: Int) -> URL {
        URL(string: "https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/\(id).png")!
    }
}
