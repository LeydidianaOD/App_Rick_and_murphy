//
//  LocationDTO.swift
//  ExamenTecnico_GCarso
//
//  Created by Leydidiana Osorio Domínguez on 27/04/26.
//

import Foundation

struct LocationListResponseDTO: Decodable {
    let info: InfoDTO
    let results: [LocationDTO]
}

struct LocationDTO: Decodable {
    let id: Int
    let name: String
    let type: String
    let dimension: String
    let residents: [String]
    let url: String
    let created: String
    
    func toDomain() -> Location {
        return Location(
            id: id,
            name: name,
            type: type,
            dimension: dimension,
            residents: residents,
            url: url,
            created: created
        )
    }
}
