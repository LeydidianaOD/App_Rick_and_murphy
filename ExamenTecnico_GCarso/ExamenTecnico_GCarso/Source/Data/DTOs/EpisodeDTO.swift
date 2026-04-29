//
//  EpisodeDTO.swift
//  ExamenTecnico_GCarso
//
//  Created by Leydidiana Osorio Domínguez on 27/04/26.
//

import Foundation

struct EpisodeDTO: Decodable {
    let id: Int
    let name: String
    let air_date: String
    let episode: String
    let characters: [String]
    let url: String
    let created: String
    
    func toDomain() -> Episode {
        return Episode(
            id: id,
            name: name,
            airDate: air_date,
            episodeCode: episode,
            characters: characters,
            url: url,
            created: created
        )
    }
}
