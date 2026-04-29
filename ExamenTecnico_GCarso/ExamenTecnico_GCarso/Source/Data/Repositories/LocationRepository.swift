//
//  LocationRepository.swift
//  ExamenTecnico_GCarso
//
//  Created by Leydidiana Osorio Domínguez on 27/04/26.
//
import Foundation

protocol LocationRepositoryProtocol {
    func getLocations(page: Int) async throws -> [Location]
}

final class LocationRepository: LocationRepositoryProtocol {
    private let apiClient: APIClientProtocol
    
    init(apiClient: APIClientProtocol = APIClient()) {
        self.apiClient = apiClient
    }
    
    func getLocations(page: Int) async throws -> [Location] {
        let queryItems = [URLQueryItem(name: "page", value: "\(page)")]
        let response: LocationListResponseDTO = try await apiClient.request(endpoint: "/location", queryItems: queryItems)
        return response.results.map { $0.toDomain() }
    }
}
