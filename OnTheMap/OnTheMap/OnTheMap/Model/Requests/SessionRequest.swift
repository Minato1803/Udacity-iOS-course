//
//  SessionRequest.swift
//  OnTheMap
//
//  Created by kai on 24/6/24.
//

import Foundation

struct LoginRequest: Codable {
    let username: String
    let password: String
    
    enum CodingKeys: String, CodingKey {
        case username
        case password
    }
}

struct SessionRequest: Codable {
    let udacity: LoginRequest
    
    enum CodingKeys: String, CodingKey {
        case udacity
    }
}
