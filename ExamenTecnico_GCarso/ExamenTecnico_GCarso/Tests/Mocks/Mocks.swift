//
//  Mocks.swift
//  ExamenTecnico_GCarso
//
//  Created by Leydidiana Osorio Domínguez on 29/04/26.
//

import Foundation
@testable import ExamenTecnico_GCarso

final class MockCharacterRepository: CharacterRepositoryProtocol {
    var charactersToReturn: (characters: [Character], totalPages: Int)?
    var errorToThrow: Error?
    
    func getCharacters(page: Int, name: String?, status: String?, species: String?) async throws -> (characters: [Character], totalPages: Int) {
        if let error = errorToThrow { throw error }
        return charactersToReturn ?? ([], 0)
    }
}

final class MockFavoritesRepository: FavoritesRepositoryProtocol {
    var favorites: [Character] = []
    
    func isFavorite(characterId: Int) -> Bool {
        favorites.contains { $0.id == characterId }
    }
    
    func toggleFavorite(character: Character) {
        if isFavorite(characterId: character.id) {
            favorites.removeAll { $0.id == character.id }
        } else {
            favorites.append(character)
        }
    }
    
    func getFavorites() -> [Character] {
        favorites
    }
}

final class MockBiometricAuthManager: BiometricAuthManagerProtocol {
    var shouldSucceed = true
    var canAuth = true
    
    func canAuthenticate() -> Bool { canAuth }
    func authenticate() async -> Bool { shouldSucceed }
}
