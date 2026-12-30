//
//  String+Pokedex.swift
//  pokemon
//
//  Created by Soar on 2026-12-30.
//

import Foundation

extension String {
    /// "pikachu-rock-star" -> "Pikachu-rock-star" (capitalize the first letter only).
    var pokedexDisplayName: String {
        prefix(1).uppercased() + dropFirst()
    }
}
