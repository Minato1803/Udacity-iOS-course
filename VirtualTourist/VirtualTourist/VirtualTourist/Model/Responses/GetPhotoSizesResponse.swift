//
//  GetPhotoSizesResponse.swift
//  VirtualTourist
//
//  Created by kai on 18/7/24.
//

import Foundation

struct GetPhotoSizesResponse: Codable {
    let sizes: PhotoSizesInformation?
    let stat: String
}

struct PhotoSizesInformation: Codable {
    let canblog: Int
    let canprint: Int
    let candownload: Int
    let size: [PhotoSizeDetail]?
}

struct PhotoSizeDetail: Codable {
    let label: String
    let width: Int
    let height: Int
    let source: String
    let url: String
    let media: String
}
