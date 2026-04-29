//
//  Character.swift
//  ExamenTecnico_GCarso
//
//  Created by Leydidiana Osorio Domínguez on 27/04/26.
//

import Foundation

struct Character: Identifiable, Hashable, Sendable, Codable {
    let id: Int
    let name: String
    let status: String
    let species: String
    let type: String
    let gender: String
    let origin: LocationShort
    let location: LocationShort
    let image: String
    let episode: [String]
    let url: String
    let created: String
}

struct LocationShort: Hashable, Sendable, Codable {
    let name: String
    let url: String
}

enum CharacterStatus: String, CaseIterable {
    case alive = "Alive"
    case dead = "Dead"
    case unknown = "unknown"
}

enum CharacterSpecies: String, CaseIterable {
    case human = "Human"
    case alien = "Alien"
}
