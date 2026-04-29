//
//  APIClient.swift
//  ExamenTecnico_GCarso
//
//  Created by Leydidiana Osorio Domínguez on 27/04/26.
//

import Foundation

enum APIError: Error {
    case invalidURL
    case noData
    case decodingError
    case serverError(String)
    
    var localizedDescription: String {
        switch self {
        case .invalidURL: return "URL inválida"
        case .noData: return "No se recibieron datos"
        case .decodingError: return "Error al procesar los datos"
        case .serverError(let message): return "Error del servidor: \(message)"
        }
    }
}

protocol APIClientProtocol {
    func request<T: Decodable>(endpoint: String, queryItems: [URLQueryItem]?) async throws -> T
}

final class APIClient: APIClientProtocol {
    private let baseURL = "https://rickandmortyapi.com/api"
    private let session: URLSession
    
    init(session: URLSession = .shared) {
        self.session = session
    }
    
    func request<T: Decodable>(endpoint: String, queryItems: [URLQueryItem]?) async throws -> T {
        var components = URLComponents(string: baseURL + endpoint)
        components?.queryItems = queryItems
        
        guard let url = components?.url else {
            throw APIError.invalidURL
        }
        
        let (data, response) = try await session.data(from: url)
        
        guard let httpResponse = response as? HTTPURLResponse, (200...299).contains(httpResponse.statusCode) else {
            throw APIError.serverError("Invalid response")
        }
        
        do {
            let decodedData = try JSONDecoder().decode(T.self, from: data)
            return decodedData
        } catch {
            throw APIError.decodingError
        }
    }
}
