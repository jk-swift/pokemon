//
//  SpeciesCardView.swift
//  pokemon
//
//  Created by Soar on 2026-12-30.
//

import SwiftUI

// One species card on the home page.
struct SpeciesCardView: View {
    let species: Species

    private var colorName: String { species.color?.name ?? "gray" }
    private var background: Color { PokemonColorPalette.color(named: colorName) }
    private var foreground: Color { PokemonColorPalette.foreground(for: colorName) }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            header
            if species.captureRate != nil {
                captureRateBar
            }
            Divider()
            pokemonChips
        }
        .padding(16)
        .background(background, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    // MARK: - Header: sprite + #id + name + capture badge

    private var header: some View {
        HStack(spacing: 12) {
            if let firstPokemon = species.pokemons.first {
                AsyncImage(url: PokemonArtwork.officialArtworkURL(for: firstPokemon.id)) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .padding(3)
                    default:
                        Image(systemName: "pawprint.fill")
                            .foregroundStyle(foreground.opacity(0.35))
                    }
                }
                .frame(width: 60, height: 60)
                .background(foreground.opacity(0.12), in: Circle())
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(String(format: "#%03d", species.id))
                    .font(.caption)
                    .foregroundStyle(foreground.opacity(0.7))
                Text(species.name.pokedexDisplayName)
                    .font(.title2.weight(.bold))
                    .foregroundStyle(foreground)
            }
            Spacer(minLength: 8)
            if let captureRate = species.captureRate {
                Text("\(captureRate) / 255")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(foreground)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(foreground.opacity(0.14), in: Capsule())
            }
        }
    }

    // MARK: - Capture rate progress

    private var captureRateBar: some View {
        VStack(alignment: .leading, spacing: 6) {
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(foreground.opacity(0.18))
                    Capsule()
                        .fill(foreground)
                        .frame(width: geo.size.width * fraction)
                }
            }
            .frame(height: 8)
            Text("Capture rate · \(captureLabel)")
                .font(.caption)
                .foregroundStyle(foreground.opacity(0.8))
        }
    }

    private var fraction: Double {
        guard let rate = species.captureRate else { return 0 }
        return min(1, Double(rate) / 255)
    }

    // Higher capture rate = easier to catch (per PokéAPI docs, max 255).
    private var captureLabel: String {
        guard let rate = species.captureRate else { return "unknown" }
        switch rate {
        case 190...: return "Easy"
        case 120..<190: return "Normal"
        case 60..<120: return "Hard"
        default: return "Very hard"
        }
    }

    // MARK: - Pokémon chips

    private var pokemonChips: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("POKÉMON · \(species.pokemons.count) FORMS")
                .font(.caption.weight(.bold))
                .foregroundStyle(foreground.opacity(0.75))
            FlowLayout(spacing: 8) {
                ForEach(species.pokemons) { pokemon in
                    NavigationLink(value: pokemon) {
                        Text(pokemon.name.pokedexDisplayName)
                            .font(.subheadline)
                            .foregroundStyle(foreground)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 7)
                            .background(foreground.opacity(0.14), in: Capsule())
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        ScrollView {
            SpeciesCardView(
                species: Species(
                    id: 25,
                    name: "pikachu",
                    captureRate: 190,
                    color: PokemonColor(name: "yellow"),
                    pokemons: [
                        Pokemon(id: 25, name: "pikachu"),
                        Pokemon(id: 10080, name: "pikachu-rock-star"),
                        Pokemon(id: 10081, name: "pikachu-belle"),
                    ]
                )
            )
            .padding()
        }
    }
}
