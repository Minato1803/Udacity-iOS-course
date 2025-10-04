//
//  GetPhotosSearchResponse.swift
//  VirtualTourist
//
//  Created by kai on 18/7/24.
//

import Foundation

struct GetPhotosSearchResponse: Codable {
    let photos : PhotosListInfomation
    let stat: String
}

struct PhotosListInfomation: Codable {
    let page: Int
    let pages: Int
    let perpage: Int
    let total: Int
    let photo: [PhotoItemInfomation]?
}

struct PhotoItemInfomation: Codable {
    let id: String
    let owner: String
    let secret: String
    let server: String
    let title: String
}
