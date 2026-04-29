//
//  CharacterListViewModelTests.swift
//  ExamenTecnico_GCarso
//
//  Created by Leydidiana Osorio Domínguez on 29/04/26.
//

import XCTest
import Combine
@testable import ExamenTecnico_GCarso

@MainActor
final class CharacterListViewModelTests: XCTestCase {
    private var viewModel: CharacterListViewModel!
    private var mockUseCase: GetCharactersUseCase!
    private var mockRepo: MockCharacterRepository!
    private var cancellables: Set<AnyCancellable>!
    
    override func setUp() {
        super.setUp()
        mockRepo = MockCharacterRepository()
        mockUseCase = GetCharactersUseCase(repository: mockRepo)
        viewModel = CharacterListViewModel(getCharactersUseCase: mockUseCase)
        cancellables = []
    }
    
    func testFetchCharactersSuccess() async {
        // Given
        let mockCharacters = [
            Character(id: 1, name: "Rick", status: "Alive", species: "Human", type: "", gender: "Male", origin: .init(name: "", url: ""), location: .init(name: "", url: ""), image: "", episode: [], url: "", created: "")
        ]
        mockRepo.charactersToReturn = (characters: mockCharacters, totalPages: 1)
        
        // When
        await viewModel.fetchCharacters()
        
        // Then
        if case .success(let characters) = viewModel.state {
            XCTAssertEqual(characters.count, 1)
            XCTAssertEqual(characters.first?.name, "Rick")
        } else {
            XCTFail("Expected success state")
        }
    }
    
    func testFetchCharactersEmpty() async {
        // Given
        mockRepo.charactersToReturn = (characters: [], totalPages: 0)
        
        // When
        await viewModel.fetchCharacters()
        
        // Then
        if case .empty = viewModel.state {
            XCTAssertTrue(true)
        } else {
            XCTFail("Expected empty state")
        }
    }
    
    func testFetchCharactersError() async {
        // Given
        mockRepo.errorToThrow = NSError(domain: "test", code: -1)
        
        // When
        await viewModel.fetchCharacters()
        
        // Then
        if case .error = viewModel.state {
            XCTAssertTrue(true)
        } else {
            XCTFail("Expected error state")
        }
    }
}
