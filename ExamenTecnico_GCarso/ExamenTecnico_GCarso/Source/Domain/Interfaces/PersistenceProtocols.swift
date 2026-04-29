//
//  PersistenceProtocols.swift
//  ExamenTecnico_GCarso
//
//  Created by Leydidiana Osorio Domínguez on 27/04/26.
//

import Foundation

protocol FavoritesRepositoryProtocol {
    func isFavorite(characterId: Int) -> Bool
    func toggleFavorite(character: Character)
    func getFavorites() -> [Character]
}

protocol WatchedEpisodesRepositoryProtocol {
    func isWatched(episodeUrl: String) -> Bool
    func toggleWatched(episodeUrl: String)
}
