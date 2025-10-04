//
//  Session.swift
//  OnTheMap
//
//  Created by kai on 24/6/24.
//

import Foundation

struct Session: Codable {
    let id: String
    let expiration: String
}

struct Account: Codable {
    let registered: Bool
    let key: String
}

struct postSession: Codable {
    let account: Account
    let session: Session
}

struct deleteSession: Codable {
    let session: Session
}
