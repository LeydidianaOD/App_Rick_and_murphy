//
//  FavoritesViewModel.swift
//  ExamenTecnico_GCarso
//
//  Created by Leydidiana Osorio Domínguez on 27/04/26.
//

import Foundation
import Combine

@MainActor
final class FavoritesViewModel: ObservableObject {
    @Published var favorites: [Character] = []
    @Published var isAuthenticated: Bool = false
    
    private let repository: FavoritesRepositoryProtocol
    private let authManager: BiometricAuthManagerProtocol
    
    init(repository: FavoritesRepositoryProtocol = FavoritesRepository(),
         authManager: BiometricAuthManagerProtocol = BiometricAuthManager()) {
        self.repository = repository
        self.authManager = authManager
    }
    
    func authenticate() {
        guard authManager.canAuthenticate() else {
            self.isAuthenticated = true 
            return
        }
        
        Task {
            let success = await authManager.authenticate()
            self.isAuthenticated = success
            if success {
                fetchFavorites()
            }
        }
    }
    
    func fetchFavorites() {
        guard isAuthenticated else { return }
        self.favorites = repository.getFavorites()
    }
}
