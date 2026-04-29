//
//  LocalRepositories.swift
//  ExamenTecnico_GCarso
//
//  Created by Leydidiana Osorio Domínguez on 27/04/26.
//

import Foundation

import CoreData

final class FavoritesRepository: FavoritesRepositoryProtocol {
    private let context = PersistenceController.shared.container.viewContext
    
    func isFavorite(characterId: Int) -> Bool {
        let request = NSFetchRequest<NSManagedObject>(entityName: "FavoriteEntity")
        request.predicate = NSPredicate(format: "id == %d", characterId)
        do {
            let result = try context.fetch(request)
            return !result.isEmpty
        } catch {
            return false
        }
    }
    
    func toggleFavorite(character: Character) {
        if isFavorite(characterId: character.id) {
            let request = NSFetchRequest<NSManagedObject>(entityName: "FavoriteEntity")
            request.predicate = NSPredicate(format: "id == %d", character.id)
            if let result = try? context.fetch(request), let object = result.first {
                context.delete(object)
            }
        } else {
            let entity = NSEntityDescription.insertNewObject(forEntityName: "FavoriteEntity", into: context)
            entity.setValue(character.id, forKey: "id")
            if let data = try? JSONEncoder().encode(character) {
                entity.setValue(data, forKey: "data")
            }
        }
        PersistenceController.shared.save()
    }
    
    func getFavorites() -> [Character] {
        let request = NSFetchRequest<NSManagedObject>(entityName: "FavoriteEntity")
        do {
            let results = try context.fetch(request)
            return results.compactMap { obj in
                if let data = obj.value(forKey: "data") as? Data {
                    return try? JSONDecoder().decode(Character.self, from: data)
                }
                return nil
            }
        } catch {
            return []
        }
    }
}

final class WatchedEpisodesRepository: WatchedEpisodesRepositoryProtocol {
    private let context = PersistenceController.shared.container.viewContext
    
    func isWatched(episodeUrl: String) -> Bool {
        let request = NSFetchRequest<NSManagedObject>(entityName: "WatchedEpisodeEntity")
        request.predicate = NSPredicate(format: "url == %@", episodeUrl)
        let count = (try? context.count(for: request)) ?? 0
        return count > 0
    }
    
    func toggleWatched(episodeUrl: String) {
        if isWatched(episodeUrl: episodeUrl) {
            let request = NSFetchRequest<NSManagedObject>(entityName: "WatchedEpisodeEntity")
            request.predicate = NSPredicate(format: "url == %@", episodeUrl)
            if let result = try? context.fetch(request), let object = result.first {
                context.delete(object)
            }
        } else {
            let entity = NSEntityDescription.insertNewObject(forEntityName: "WatchedEpisodeEntity", into: context)
            entity.setValue(episodeUrl, forKey: "url")
        }
        PersistenceController.shared.save()
    }
}

final class CharacterCacheRepository {
    private let context = PersistenceController.shared.container.viewContext
    
    func saveCharacters(_ characters: [Character]) {
        for char in characters {
            let request = NSFetchRequest<NSManagedObject>(entityName: "CharacterEntity")
            request.predicate = NSPredicate(format: "id == %d", char.id)
            
            let entity: NSManagedObject
            if let existing = try? context.fetch(request).first {
                entity = existing
            } else {
                entity = NSEntityDescription.insertNewObject(forEntityName: "CharacterEntity", into: context)
            }
            
            entity.setValue(char.id, forKey: "id")
            entity.setValue(char.name, forKey: "name")
            if let data = try? JSONEncoder().encode(char) {
                entity.setValue(data, forKey: "data")
            }
        }
        PersistenceController.shared.save()
    }
    
    func getCachedCharacters() -> [Character] {
        let request = NSFetchRequest<NSManagedObject>(entityName: "CharacterEntity")
        request.fetchLimit = 20 
        do {
            let results = try context.fetch(request)
            return results.compactMap { obj in
                if let data = obj.value(forKey: "data") as? Data {
                    return try? JSONDecoder().decode(Character.self, from: data)
                }
                return nil
            }
        } catch {
            return []
        }
    }
}
