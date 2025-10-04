//
//  GetPhotoSizesRequest.swift
//  VirtualTourist
//
//  Created by kai on 18/7/24.
//

import Foundation

struct GetPhotoSizesRequest: Codable {
    let photoId: String
    
    enum CodingKeys: String, CodingKey {
        case photoId = "photo_id"
    }
}
