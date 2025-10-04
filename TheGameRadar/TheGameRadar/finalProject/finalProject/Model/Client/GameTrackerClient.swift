//
//  GameTracker.swift
//  finalProject
//
//  Created by kai on 12/8/24.
//

import Foundation

class GameTrackerClient {
    enum Endpoints {
        static let f2pBase = "https://www.freetogame.com/api"
        static let f2rBase = "https://www.gamerpower.com/api"
        
        case getFreeGames
        case getGiveawayGames
        case getFreeGameDetail
        case getGiveawayGameDetail
        
        var stringValue: String {
            switch self {
            case .getFreeGames:
                return Endpoints.f2pBase + "/games?sort-by=release-date"
            case .getGiveawayGames:
                return Endpoints.f2rBase + "/giveaways?sort-by=date"
            case .getFreeGameDetail:
                return Endpoints.f2pBase + "/game?id="
            case .getGiveawayGameDetail:
                return Endpoints.f2rBase + "/giveaway?id="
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
    
    class func getF2PGames(completion: @escaping ([GetF2PGamesResponse]?, Error?) -> Void) {
        taskForGETRequest(url: Endpoints.getFreeGames.url, responseType: [GetF2PGamesResponse].self) { response, error in
            if let response = response {
                completion(response, nil)
            } else {
                completion(nil, error)
            }
        }
    }
    
    class func getF2PGamesDetail(gameId: Int, completion: @escaping (F2PGameDetail?, Error?) -> Void) {
        var modifyUrl = URL(string: "\(Endpoints.getFreeGameDetail.url)\(gameId)")!
        taskForGETRequest(url: modifyUrl, responseType: F2PGameDetail.self) { response, error in
            if let response = response {
                completion(response, nil)
            } else {
                completion(nil, error)
            }
        }
    }
    
    class func getF2RGamesDetail(gameId: Int, completion: @escaping (F2RGameDetail?, Error?) -> Void) {
        var modifyUrl = URL(string: "\(Endpoints.getGiveawayGameDetail.url)\(gameId)")!
        taskForGETRequest(url: modifyUrl, responseType: F2RGameDetail.self) { response, error in
            if let response = response {
                completion(response, nil)
            } else {
                completion(nil, error)
            }
        }
    }
    
    class func getF2RGames(completion: @escaping ([GetF2RGamesResponse]?, Error?) -> Void) {
        taskForGETRequest(url: Endpoints.getGiveawayGames.url, responseType: [GetF2RGamesResponse].self) { response, error in
            if let response = response {
                completion(response, nil)
            } else {
                completion(nil, error)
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
