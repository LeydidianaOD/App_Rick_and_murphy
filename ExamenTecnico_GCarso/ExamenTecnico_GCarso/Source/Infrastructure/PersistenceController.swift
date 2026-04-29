//
//  PersistenceController.swift
//  ExamenTecnico_GCarso
//
//  Created by Leydidiana Osorio Domínguez on 29/04/26.
//

import CoreData

final class PersistenceController {
    static let shared = PersistenceController()
    
    let container: NSPersistentContainer
    
    init() {
        let model = NSManagedObjectModel()
        
        // Character Entity
        let characterEntity = NSEntityDescription()
        characterEntity.name = "CharacterEntity"
        characterEntity.managedObjectClassName = "CharacterEntity"
        
        let idAttr = NSAttributeDescription()
        idAttr.name = "id"
        idAttr.attributeType = .integer64AttributeType
        
        let nameAttr = NSAttributeDescription()
        nameAttr.name = "name"
        nameAttr.attributeType = .stringAttributeType
        
        let dataAttr = NSAttributeDescription()
        dataAttr.name = "data"
        dataAttr.attributeType = .binaryDataAttributeType
        
        characterEntity.properties = [idAttr, nameAttr, dataAttr]
        

        let favoriteEntity = NSEntityDescription()
        favoriteEntity.name = "FavoriteEntity"
        favoriteEntity.managedObjectClassName = "FavoriteEntity"
        favoriteEntity.properties = [idAttr, dataAttr]
        

        let watchedEntity = NSEntityDescription()
        watchedEntity.name = "WatchedEpisodeEntity"
        watchedEntity.managedObjectClassName = "WatchedEpisodeEntity"
        
        let urlAttr = NSAttributeDescription()
        urlAttr.name = "url"
        urlAttr.attributeType = .stringAttributeType
        
        watchedEntity.properties = [urlAttr]
        
        model.entities = [characterEntity, favoriteEntity, watchedEntity]
        
        container = NSPersistentContainer(name: "ExamenTecnico", managedObjectModel: model)
        container.loadPersistentStores { _, error in
            if let error = error {
                print("Error loading CoreData: \(error)")
            }
        }
    }
    
    func save() {
        let context = container.viewContext
        if context.hasChanges {
            do {
                try context.save()
            } catch {
                print("Error saving CoreData: \(error)")
            }
        }
    }
}
