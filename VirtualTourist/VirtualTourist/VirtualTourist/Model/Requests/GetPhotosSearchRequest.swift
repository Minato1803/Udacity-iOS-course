//
//  GetPhotosSearchRequest.swift
//  VirtualTourist
//
//  Created by kai on 18/7/24.
//

import Foundation

struct GetPhotosSearchRequest: Codable {
    let lat: Double
    let lon: Double
    //Number of photos to return per page.
    let perPage: Int = 25
    let page: Int
    
    
    enum CodingKeys: String, CodingKey {
        case lat
        case lon
        case perPage = "per_page"
        case page
    }
}
