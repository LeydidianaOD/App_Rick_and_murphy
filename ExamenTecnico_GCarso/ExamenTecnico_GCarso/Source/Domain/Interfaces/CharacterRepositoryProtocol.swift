//
//  CharacterRepositoryProtocol.swift
//  ExamenTecnico_GCarso
//
//  Created by Leydidiana Osorio Domínguez on 27/04/26.
//

import Foundation

protocol CharacterRepositoryProtocol {
    func getCharacters(page: Int, name: String?, status: String?, species: String?) async throws -> (characters: [Character], totalPages: Int)
}
