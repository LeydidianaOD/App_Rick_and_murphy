//
//  CharacterListViewModel.swift
//  ExamenTecnico_GCarso
//
//  Created by Leydidiana Osorio Domínguez on 27/04/26.
//

import Foundation
import Combine

enum CharacterListState: Sendable {
    case idle
    case loading
    case success([Character])
    case empty
    case error(String)
}

@MainActor
final class CharacterListViewModel: ObservableObject {
    @Published private(set) var state: CharacterListState = .idle
    @Published var searchText: String = ""
    @Published var selectedStatus: String?
    @Published var selectedSpecies: String?
    
    private var characters: [Character] = []
    private var characterMap: [Int: Character] = [:]
    private var currentPage = 1
    private var totalPages = 1
    private var isFetching = false
    
    private let getCharactersUseCase: GetCharactersUseCaseProtocol
    private let cacheRepository: CharacterCacheRepository
    private var isLastPage = false
    private var cancellables = Set<AnyCancellable>()
    
    init(getCharactersUseCase: GetCharactersUseCaseProtocol,
         cacheRepository: CharacterCacheRepository = CharacterCacheRepository()) {
        self.getCharactersUseCase = getCharactersUseCase
        self.cacheRepository = cacheRepository
        setupSearchDebounce()
    }
    
    private func setupSearchDebounce() {
        $searchText
            .debounce(for: .milliseconds(500), scheduler: RunLoop.main)
            .removeDuplicates()
            .sink { [weak self] _ in
                self?.refreshCharacters()
            }
            .store(in: &cancellables)
    }
    
    func fetchCharacters() async {
        guard !isFetching, !isLastPage else { return }
        
        isFetching = true
        if characters.isEmpty {
            state = .loading
        }
        
        do {
            let result = try await getCharactersUseCase.execute(
                page: currentPage,
                name: searchText,
                status: selectedStatus,
                species: selectedSpecies
            )
            
            if currentPage == 1 {
                characters = result.characters
                characterMap = [:]
                if searchText.isEmpty && selectedStatus == nil && selectedSpecies == nil {
                    cacheRepository.saveCharacters(result.characters)
                }
            } else {
                characters.append(contentsOf: result.characters)
            }
            
            result.characters.forEach { characterMap[$0.id] = $0 }
            
            totalPages = result.totalPages
            isLastPage = currentPage >= result.totalPages
            currentPage += 1
            
            if characters.isEmpty {
                state = .empty
            } else {
                state = .success(characters)
            }
        } catch {
            // Offline Fallback
            if currentPage == 1 && characters.isEmpty {
                let cached = cacheRepository.getCachedCharacters()
                if !cached.isEmpty {
                    self.characters = cached
                    self.state = .success(cached)
                    isFetching = false
                    return
                }
            }
            state = .error("Error al cargar personajes. Por favor revisa tu conexión.")
        }
        
        isFetching = false
    }
    
    func refreshCharacters() {
        currentPage = 1
        characters = []
        isLastPage = false
        Task {
            await fetchCharacters()
        }
    }
    
    func applyFilters(status: String?, species: String?) {
        self.selectedStatus = status
        self.selectedSpecies = species
        refreshCharacters()
    }
    
    func character(at index: Int) -> Character? {
        guard index >= 0 && index < characters.count else { return nil }
        return characters[index]
    }
    
    func character(withId id: Int) -> Character? {
        return characterMap[id]
    }
}
