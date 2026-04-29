//
//  CharacterDTO.swift
//  ExamenTecnico_GCarso
//
//  Created by Leydidiana Osorio Domínguez on 27/04/26.
//


import Foundation

struct CharacterListResponseDTO: Decodable {
    let info: InfoDTO
    let results: [CharacterDTO]
}

struct InfoDTO: Decodable {
    let count: Int
    let pages: Int
    let next: String?
    let prev: String?
}

struct CharacterDTO: Decodable {
    let id: Int
    let name: String
    let status: String
    let species: String
    let type: String
    let gender: String
    let origin: LocationShortDTO
    let location: LocationShortDTO
    let image: String
    let episode: [String]
    let url: String
    let created: String
    
    func toDomain() -> Character {
        return Character(
            id: id,
            name: name,
            status: status,
            species: species,
            type: type,
            gender: gender,
            origin: origin.toDomain(),
            location: location.toDomain(),
            image: image,
            episode: episode,
            url: url,
            created: created
        )
    }
}

struct LocationShortDTO: Decodable {
    let name: String
    let url: String
    
    func toDomain() -> LocationShort {
        return LocationShort(name: name, url: url)
    }
}
