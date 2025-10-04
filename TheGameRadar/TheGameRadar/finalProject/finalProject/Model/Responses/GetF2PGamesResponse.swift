//
//  GetF2PGamesResponse.swift
//  finalProject
//
//  Created by kai on 12/8/24.
//

import Foundation

//MARK: List game response

struct GetF2PGamesResponse: Codable {
    let id: Int64
    let title: String
    let thumbnail: String
    let genre: String
    let platform: String
    let releaseDate: String
    
    init(id: Int64, title: String, thumbnail: String, genre: String, platform: String, releaseDate: String) {
        self.id = id
        self.title = title
        self.thumbnail = thumbnail
        self.genre = genre
        self.platform = platform
        self.releaseDate = releaseDate
    }
    
    enum CodingKeys: String, CodingKey {
        case id = "id"
        case title = "title"
        case thumbnail = "thumbnail"
        case genre = "genre"
        case platform = "platform"
        case releaseDate = "release_date"
    }
}

//MARK: Detail response

struct F2PGameDetail: Codable {
    let id: Int64
    let title: String
    let thumbnail: String
    let status: String
    let description: String
    let gameUrl: String
    let genre: String
    let platform: String
    let publisher: String
    let developer: String
    let releaseDate: String
    let profileURL: String
    let minimumSystemRequirements: SystemRequirements
    let screenshots: [GameScreenShot]
    
    enum CodingKeys: String, CodingKey {
        case id = "id"
        case title = "title"
        case thumbnail = "thumbnail"
        case status = "status"
        case description = "description"
        case gameUrl = "game_url"
        case genre = "genre"
        case platform = "platform"
        case publisher = "publisher"
        case developer = "developer"
        case releaseDate = "release_date"
        case profileURL = "freetogame_profile_url"
        case minimumSystemRequirements = "minimum_system_requirements"
        case screenshots = "screenshots"
    }
}

struct SystemRequirements: Codable {
    let os: String
    let processor: String
    let memory: String
    let graphics: String
    let storage: String
}

struct GameScreenShot: Codable {
    let id: Int
    let image: String
}
