//
//  GetCharactersUseCase.swift
//  ExamenTecnico_GCarso
//
//  Created by Leydidiana Osorio Domínguez on 27/04/26.
//

import Foundation

protocol GetCharactersUseCaseProtocol {
    func execute(page: Int, name: String?, status: String?, species: String?) async throws -> (characters: [Character], totalPages: Int)
}

final class GetCharactersUseCase: GetCharactersUseCaseProtocol {
    private let repository: CharacterRepositoryProtocol
    
    init(repository: CharacterRepositoryProtocol) {
        self.repository = repository
    }
    
    func execute(page: Int, name: String?, status: String?, species: String?) async throws -> (characters: [Character], totalPages: Int) {
        return try await repository.getCharacters(page: page, name: name, status: status, species: species)
    }
}
