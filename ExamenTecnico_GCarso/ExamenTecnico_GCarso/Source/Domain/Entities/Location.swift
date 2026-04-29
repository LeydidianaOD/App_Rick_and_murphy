//
//  Location.swift
//  ExamenTecnico_GCarso
//
//  Created by Leydidiana Osorio Domínguez on 27/04/26.
//

import Foundation

struct Location: Identifiable, Hashable, Sendable {
    let id: Int
    let name: String
    let type: String
    let dimension: String
    let residents: [String]
    let url: String
    let created: String
    
    var latitude: Double {
        let seed = Double(name.hashValue % 180)
        return (seed / 2.0) - 45.0
    }
    var longitude: Double {
        let seed = Double(name.hashValue % 360)
        return seed - 180.0 
    }
}
