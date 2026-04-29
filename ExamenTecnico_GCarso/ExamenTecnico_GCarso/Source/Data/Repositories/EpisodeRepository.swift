//
//  EpisodeRepository.swift
//  ExamenTecnico_GCarso
//
//  Created by Leydidiana Osorio Domínguez on 27/04/26.
//

import Foundation

protocol EpisodeRepositoryProtocol {
    func getEpisodes(urls: [String]) async throws -> [Episode]
}

final class EpisodeRepository: EpisodeRepositoryProtocol {
    private let apiClient: APIClientProtocol
    
    init(apiClient: APIClientProtocol = APIClient()) {
        self.apiClient = apiClient
    }
    
    func getEpisodes(urls: [String]) async throws -> [Episode] {
        // Extract IDs from URLs: https://rickandmortyapi.com/api/episode/1
        let ids = urls.compactMap { $0.components(separatedBy: "/").last }.joined(separator: ",")
        
        if ids.isEmpty { return [] }
        
        if !ids.contains(",") {
            let singleResponse: EpisodeDTO = try await apiClient.request(endpoint: "/episode/\(ids)", queryItems: nil)
            return [singleResponse.toDomain()]
        }
        
        let response: [EpisodeDTO] = try await apiClient.request(endpoint: "/episode/\(ids)", queryItems: nil)
        return response.map { $0.toDomain() }
    }
}
