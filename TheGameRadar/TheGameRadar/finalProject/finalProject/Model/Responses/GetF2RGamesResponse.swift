//
//  GetF2RGamesResponse.swift
//  finalProject
//
//  Created by kai on 12/8/24.
//

import Foundation

//MARK: List game response

struct GetF2RGamesResponse: Codable {
    let id: Int
    let title: String
    let worth: String
    let thumbnail: String
    let type: String
    let platforms: String
    let status: String
    let users: Int
    let publishedDate: String
    
    enum CodingKeys: String, CodingKey {
        case id = "id"
        case title = "title"
        case worth = "worth"
        case thumbnail = "thumbnail"
        case type = "type"
        case platforms = "platforms"
        case status = "status"
        case users = "users"
        case publishedDate = "published_date"
    }
}


//MARK: Detail response

struct F2RGameDetail: Codable {
    let id: Int
    let title: String
    let worth: String
    let thumbnail: String
    let status: String
    let description: String
    let instructions: String
    let type: String
    let platforms: String
    let users: Int
    let publishedDate: String
    let endDate: String
    let gamerpowerUrl: String
    let openGiveawayUrl: String
    
    enum CodingKeys: String, CodingKey {
        case id = "id"
        case title = "title"
        case worth = "worth"
        case thumbnail = "thumbnail"
        case status = "status"
        case description = "description"
        case instructions = "instructions"
        case type = "type"
        case platforms = "platforms"
        case users = "users"
        case publishedDate = "published_date"
        case endDate = "end_date"
        case gamerpowerUrl = "gamerpower_url"
        case openGiveawayUrl = "open_giveaway_url"
    }
}

