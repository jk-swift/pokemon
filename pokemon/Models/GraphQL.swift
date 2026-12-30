//
//  GraphQL.swift
//  pokemon
//
//  Created by Soar on 2026-12-30.
//

import Foundation

// MARK: - GraphQL envelope

struct GraphQLResponse<T: Codable>: Codable {
    let data: T?
    let errors: [GraphQLErrorItem]?
}

struct GraphQLErrorItem: Codable {
    let message: String
}

struct GraphQLErrorEnvelope: Codable {
    let errors: [GraphQLErrorItem]?
}

// MARK: - API errors

enum PokeAPIError: LocalizedError {
    case httpError(Int)
    case graphQLError(String)
    case noData
    case notFound
    case decoding(Error)

    var errorDescription: String? {
        switch self {
        case .httpError(let code):
            return "Network error (HTTP \(code))."
        case .graphQLError(let message):
            return message
        case .noData:
            return "The service returned no data."
        case .notFound:
            return "Pokémon not found."
        case .decoding:
            return "Failed to decode the response."
        }
    }
}
