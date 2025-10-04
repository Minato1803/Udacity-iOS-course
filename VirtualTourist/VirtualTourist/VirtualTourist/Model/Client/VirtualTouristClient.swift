//
//  VirtualTouristClient.swift
//  VirtualTourist
//
//  Created by kai on 17/7/24.
//

import Foundation

class VirtualTouristClient {
    enum Endpoints {
        static let base = "https://www.flickr.com/services/rest/?api_key=\(key_api)&format=json&nojsoncallback=1"
        static let key_api = "96cab623fb9e2746e6e6bad66ea52cbc"
        
        case getPhotosBySearch
        case getPhotoSizesById
        
        var stringValue: String {
            switch self {
                case .getPhotosBySearch:
                    return Endpoints.base + "&method=flickr.photos.search"
                case .getPhotoSizesById:
                    return Endpoints.base + "&method=flickr.photos.getSizes"
            }
        }
        
        var url: URL {
            return URL(string: stringValue)!
        }
    }
    
    class func taskForGETRequest<ResponseType: Decodable>(url: URL, responseType: ResponseType.Type, completion: @escaping (ResponseType?, Error?) -> Void) -> URLSessionDataTask {
        let task = URLSession.shared.dataTask(with: url) { data, response, error in
            guard let data = data else {
                DispatchQueue.main.async {
                    completion(nil, error)
                }
                return
            }
            
            let decoder = JSONDecoder()
            do {
                let responseObject = try decoder.decode(ResponseType.self, from: data)
                DispatchQueue.main.async {
                    completion(responseObject, nil)
                }
            } catch let error {
                DispatchQueue.main.async {
                    completion(nil, error)
                }
            }
        }
        task.resume()
        return task
    }
    
    class func getPhotosSearch(requestParams: GetPhotosSearchRequest, completion: @escaping (PhotosListInfomation?, Error?) -> Void) {
        var modifyUrl = URL(string: "\(Endpoints.getPhotosBySearch.url)&lat=\(requestParams.lat)&lon=\(requestParams.lon)&per_page=\(requestParams.perPage)&page=\(requestParams.page)")!
        taskForGETRequest(url: modifyUrl, responseType: GetPhotosSearchResponse.self) { response, error in
            if let response = response {
                completion(response.photos, nil)
            } else {
                completion(nil, error)
            }
        }
    }
    
    class func getPhotoSizeDetail(requestParams: GetPhotoSizesRequest, sizeLabel: String, completion: @escaping (PhotoSizeDetail?, String?) -> Void) {
        var modifyUrl = URL(string: "\(Endpoints.getPhotoSizesById.url)&photo_id=\(requestParams.photoId)")!
        taskForGETRequest(url: modifyUrl, responseType: GetPhotoSizesResponse.self) { response, error in
            if let response = response {
                if let detail = response.sizes?.size?.first(where: {$0.label == sizeLabel}) {
                    completion(detail, nil)
                } else {
                    completion(nil, "Not found this size detail")
                }
                
            } else {
                completion(nil, error?.localizedDescription)
            }
        }
    }
    
    class func getImageData(url: URL, completion: @escaping (Data?, Error?) -> Void) -> URLSessionDataTask {
        let task = URLSession.shared.dataTask(with: url) { data, response, error in
            guard let data = data else {
                DispatchQueue.main.async {
                    completion(nil, error)
                }
                return
            }
            
            DispatchQueue.main.async {
                completion(data, nil)
            }
        }
        task.resume()
        return task
    }
}
