//
//  CharacterDetailViewModel.swift
//  ExamenTecnico_GCarso
//
//  Created by Leydidiana Osorio Domínguez on 27/04/26.
//

import Foundation
import Combine

@MainActor
final class CharacterDetailViewModel: ObservableObject {
    @Published var character: Character
    @Published var isFavorite: Bool = false
    @Published var watchedEpisodes: Set<String> = []
    @Published var episodes: [Episode] = []
    @Published var isLoadingEpisodes: Bool = false
    
    var onViewMap: ((LocationShort) -> Void)?
    
    private let favoritesRepository: FavoritesRepositoryProtocol
    private let watchedRepository: WatchedEpisodesRepositoryProtocol
    private let episodeRepository: EpisodeRepositoryProtocol
    
    init(character: Character, 
         favoritesRepository: FavoritesRepositoryProtocol = FavoritesRepository(),
         watchedRepository: WatchedEpisodesRepositoryProtocol = WatchedEpisodesRepository(),
         episodeRepository: EpisodeRepositoryProtocol = EpisodeRepository()) {
        self.character = character
        self.favoritesRepository = favoritesRepository
        self.watchedRepository = watchedRepository
        self.episodeRepository = episodeRepository
        
        checkStatus()
        fetchEpisodes()
    }
    
    func checkStatus() {
        self.isFavorite = favoritesRepository.isFavorite(characterId: character.id)
        var watched = Set<String>()
        for ep in character.episode {
            if watchedRepository.isWatched(episodeUrl: ep) {
                watched.insert(ep)
            }
        }
        self.watchedEpisodes = watched
    }
    
    func toggleFavorite() {
        favoritesRepository.toggleFavorite(character: character)
        isFavorite.toggle()
    }
    
    func toggleWatched(episodeUrl: String) {
        watchedRepository.toggleWatched(episodeUrl: episodeUrl)
        if watchedEpisodes.contains(episodeUrl) {
            watchedEpisodes.remove(episodeUrl)
        } else {
            watchedEpisodes.insert(episodeUrl)
        }
    }
    
    func fetchEpisodes() {
        guard !character.episode.isEmpty else { return }
        isLoadingEpisodes = true
        
        Task {
            do {
                let fetchedEpisodes = try await episodeRepository.getEpisodes(urls: character.episode)
                self.episodes = fetchedEpisodes
                self.isLoadingEpisodes = false
            } catch {
                print("Error fetching episodes: \(error)")
                self.isLoadingEpisodes = false
            }
        }
    }
    
    func viewMap() {
        onViewMap?(character.location)
    }
}
