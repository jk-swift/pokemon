//
//  PokemonColorPalette.swift
//  pokemon
//
//  Created by Soar on 2026-12-30.
//

import SwiftUI

/// Maps `pokemon_v2_pokemoncolor.name` values to UI colors.
///
/// The API returns only the color *name* (e.g. "yellow"); the app owns the
/// actual color values. This is exactly what the requirement asks for:
/// "use pokemon_v2_pokemoncolor.name as the list item's background color".
enum PokemonColorPalette {
    static func color(named name: String) -> Color {
        switch name.lowercased() {
        case "black":  return Color(red: 0.23, green: 0.23, blue: 0.24)
        case "blue":   return Color(red: 0.36, green: 0.55, blue: 0.94)
        case "brown":  return Color(red: 0.66, green: 0.44, blue: 0.29)
        case "gray":   return Color(red: 0.60, green: 0.60, blue: 0.62)
        case "green":  return Color(red: 0.40, green: 0.73, blue: 0.42)
        case "pink":   return Color(red: 0.96, green: 0.56, blue: 0.69)
        case "purple": return Color(red: 0.58, green: 0.46, blue: 0.80)
        case "red":    return Color(red: 0.94, green: 0.33, blue: 0.31)
        case "white":  return Color(red: 0.96, green: 0.96, blue: 0.97)
        case "yellow": return Color(red: 1.00, green: 0.87, blue: 0.35)
        default:       return Color(red: 0.60, green: 0.60, blue: 0.62) // unknown -> gray
        }
    }

    /// Pick readable foreground text for a given background color name.
    static func foreground(for named: String) -> Color {
        switch named.lowercased() {
        case "white", "yellow", "pink":
            return Color(red: 0.23, green: 0.18, blue: 0.0) // dark text on light backgrounds
        default:
            return .white
        }
    }
}
