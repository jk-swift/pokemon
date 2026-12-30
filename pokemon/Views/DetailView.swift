//
//  DetailView.swift
//  pokemon
//
//  Created by Soar on 2026-12-30.
//

import SwiftUI


struct DetailView: View {
    let pokemon: Pokemon

    @State private var viewModel = DetailViewModel()

    var body: some View {
        Group {
            if viewModel.isLoading {
                ProgressView("Loading…")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if let detail = viewModel.detail {
                content(detail)
            } else {
                ContentUnavailableView(
                    "Unavailable",
                    systemImage: "exclamationmark.triangle",
                    description: Text(viewModel.errorMessage ?? "Could not load this Pokémon.")
                )
            }
        }
        .navigationTitle(pokemon.name.pokedexDisplayName)
        .navigationBarTitleDisplayMode(.inline)
        .background(Color(.systemGroupedBackground))
        .task(id: pokemon.id) {
            await viewModel.load(id: pokemon.id)
        }
    }

    // MARK: - Content

    @ViewBuilder
    private func content(_ detail: PokemonDetail) -> some View {
        ScrollView {
            VStack(spacing: 18) {
                hero(for: pokemon)
                abilitiesCard(detail.abilities)
                if let height = detail.height, let weight = detail.weight {
                    physicalRow(heightCm: height, weightKg: weight)
                }
            }
            .padding()
        }
    }

    private func hero(for pokemon: Pokemon) -> some View {
        VStack(spacing: 10) {
            AsyncImage(url: PokemonArtwork.officialArtworkURL(for: pokemon.id)) { phase in
                switch phase {
                case .success(let image):
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                case .failure:
                    Image(systemName: "questionmark.photo")
                        .font(.system(size: 44))
                        .foregroundStyle(.secondary)
                default:
                    ProgressView()
                }
            }
            .frame(width: 180, height: 180)
            Text(String(format: "#%03d", pokemon.id))
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 20)
        .frame(maxWidth: .infinity)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    private func abilitiesCard(_ abilities: [PokemonAbility]) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("ABILITIES")
                .font(.caption.weight(.bold))
                .foregroundStyle(.secondary)
            ForEach(abilities, id: \.self) { ability in
                HStack(spacing: 8) {
                    Text(ability.ability.name.pokedexDisplayName)
                        .font(.headline)
                    Spacer(minLength: 8)
                    if ability.isHidden {
                        Text("Hidden")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.purple)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.purple.opacity(0.15), in: Capsule())
                    }
                    Text("Slot \(ability.slot)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color(.systemFill), in: Capsule())
                }
                .padding(12)
                .background(Color(.systemBackground), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func physicalRow(heightCm: Int, weightKg: Int) -> some View {
        HStack(spacing: 0) {
            VStack(spacing: 4) {
                Label("Height", systemImage: "ruler")
                Text(String(format: "%.1f m", Double(heightCm) / 10))
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity)
            Divider()
                .frame(height: 34)
            VStack(spacing: 4) {
                Label("Weight", systemImage: "scalemass")
                Text(String(format: "%.1f kg", Double(weightKg) / 10))
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity)
        }
        .font(.subheadline)
        .padding(12)
        .background(Color(.systemBackground), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}

#Preview {
    NavigationStack {
        DetailView(pokemon: Pokemon(id: 25, name: "pikachu"))
    }
}
