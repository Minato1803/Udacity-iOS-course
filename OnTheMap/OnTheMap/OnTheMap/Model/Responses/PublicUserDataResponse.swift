//
//  PublicUserDataResponse.swift
//  OnTheMap
//
//  Created by kai on 28/6/24.
//

import Foundation

struct PublicUserDataResponse: Codable {
    let lastName: String?
    let firstName: String?
    let userId: String
    let nickName: String?
    let registered: Bool
    
    enum CodingKeys: String, CodingKey {
        case lastName = "last_name"
        case firstName = "first_name"
        case userId = "key"
        case nickName = "nickname"
        case registered = "_registered"
    }
    
}
