//
//  CharacterRepository.swift
//  ExamenTecnico_GCarso
//
//  Created by Leydidiana Osorio Domínguez on 27/04/26.
//

import Foundation

final class CharacterRepository: CharacterRepositoryProtocol {
    private let apiClient: APIClientProtocol
    
    init(apiClient: APIClientProtocol = APIClient()) {
        self.apiClient = apiClient
    }
    
    func getCharacters(page: Int, name: String?, status: String?, species: String?) async throws -> (characters: [Character], totalPages: Int) {
        var queryItems = [URLQueryItem(name: "page", value: "\(page)")]
        
        if let name = name, !name.isEmpty {
            queryItems.append(URLQueryItem(name: "name", value: name))
        }
        if let status = status, !status.isEmpty {
            queryItems.append(URLQueryItem(name: "status", value: status))
        }
        if let species = species, !species.isEmpty {
            queryItems.append(URLQueryItem(name: "species", value: species))
        }
        
        let response: CharacterListResponseDTO = try await apiClient.request(endpoint: "/character", queryItems: queryItems)
        
        let characters = response.results.map { $0.toDomain() }
        return (characters: characters, totalPages: response.info.pages)
    }
}
