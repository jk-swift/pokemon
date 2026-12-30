//
//  GraphQLClient.swift
//  pokemon
//
//  Created by Soar on 2026-12-30.
//

import Foundation

struct GraphQLClient {
    let endpoint: URL

    func send(query: String, variables: [String: Any]) async throws -> Data {
        var request = URLRequest(url: endpoint)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONSerialization.data(
            withJSONObject: ["query": query, "variables": variables]
        )

        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
            throw PokeAPIError.httpError((response as? HTTPURLResponse)?.statusCode ?? -1)
        }
        
        if let envelope = try? JSONDecoder().decode(GraphQLErrorEnvelope.self, from: data),
           let errors = envelope.errors, !errors.isEmpty {
            throw PokeAPIError.graphQLError(errors.map(\.message).joined(separator: "; "))
        }
        return data
    }

    func decode<T: Codable>(_ type: T.Type, from data: Data) throws -> T {
        do {
            let envelope = try JSONDecoder().decode(GraphQLResponse<T>.self, from: data)
            guard let payload = envelope.data else {
                throw PokeAPIError.noData
            }
            return payload
        } catch let error as PokeAPIError {
            throw error
        } catch {
            throw PokeAPIError.decoding(error)
        }
    }
}
