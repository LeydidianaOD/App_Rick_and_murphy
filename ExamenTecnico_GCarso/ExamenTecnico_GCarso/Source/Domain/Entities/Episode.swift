//
//  Episode.swift
//  ExamenTecnico_GCarso
//
//  Created by Leydidiana Osorio Domínguez on 27/04/26.
//

import Foundation

struct Episode: Identifiable, Hashable, Sendable {
    let id: Int
    let name: String
    let airDate: String
    let episodeCode: String 
    let characters: [String]
    let url: String
    let created: String
}
