//
//  PokeAPIService.swift
//  pokemon
//
//  Created by Soar on 2026-12-30.
//

import Foundation

/// Repository for the Pokémon GraphQL API
///
/// The references `https://beta.pokeapi.co/graphql/v1beta` has been retired.
/// use `https://graphql.pokeapi.co/v1beta2` replaced
/// renames the tables:
///   pokemon_v2_pokemonspecies -> pokemonspecies
///   pokemon_v2_pokemon -> pokemon
///   pokemon_v2_pokemoncolor -> pokemoncolor
///   nested pokemons -> pokemons
///   pokemon_v2_pokemonabilities -> pokemonabilities
struct PokeAPIService {
    static let shared = PokeAPIService()

    private let client = GraphQLClient(
        endpoint: URL(string: "https://graphql.pokeapi.co/v1beta2")!
    )

    /// Fuzzy search: case-insensitive substring match via Hasura's `_ilike`
    /// operator, paginated with limit/offset, ordered by id for stable pages.
    /// The aggregate block gives the total count for "Page x / y".
    private let searchQuery = """
    query SearchSpecies($name: String!, $limit: Int!, $offset: Int!) {
      pokemonspecies(
        where: { name: { _ilike: $name } }
        limit: $limit
        offset: $offset
        order_by: { id: asc }
      ) {
        id
        name
        capture_rate
        pokemoncolor { name }
        pokemons { id name }
      }
      pokemonspecies_aggregate(where: { name: { _ilike: $name } }) {
        aggregate { count }
      }
    }
    """

    /// Detail page: name + abilities (the quiz requirement). Height/weight are a
    /// small bonus that comes free in the same query.
    private let detailQuery = """
    query PokemonDetail($id: Int!) {
      pokemon(where: { id: { _eq: $id } }) {
        id
        name
        height
        weight
        pokemonabilities {
          is_hidden
          slot
          ability { name }
        }
      }
    }
    """

    func searchSpecies(keyword: String, limit: Int, offset: Int) async throws -> SpeciesSearchResponse {
        let variables: [String: Any] = [
            "name": "%\(keyword)%",
            "limit": limit,
            "offset": offset,
        ]
        let data = try await client.send(query: searchQuery, variables: variables)
        return try client.decode(SpeciesSearchResponse.self, from: data)
    }

    func pokemonDetail(id: Int) async throws -> PokemonDetail {
        let variables: [String: Any] = ["id": id]
        let data = try await client.send(query: detailQuery, variables: variables)
        let response: PokemonDetailResponse = try client.decode(PokemonDetailResponse.self, from: data)
        guard let first = response.pokemon.first else {
            throw PokeAPIError.notFound
        }
        return first
    }
}
