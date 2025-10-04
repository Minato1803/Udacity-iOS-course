//
//  OnTheMapClient.swift
//  OnTheMap
//
//  Created by kai on 23/6/24.
//

import Foundation

class OnTheMapClient {
    struct Auth {
        static var sessionId = ""
        static var userId = ""
        static var firstName = ""
        static var lastName = ""
    }
    
    enum Endpoints {
        static let base = "https://onthemap-api.udacity.com/v1"
        
        case getStudentLocation
        case getCurrentUserLocation
        case postStudentLocation
        case postSession
        case deleteSession
        case getUserData
        
        var stringValue: String {
            switch self {
                case .getStudentLocation:
                    return Endpoints.base + "/StudentLocation?limit=100&order=-updatedAt"
                case .getCurrentUserLocation:
                    return Endpoints.base + "/StudentLocation?uniqueKey=\(Auth.userId)"
                case .postStudentLocation:
                    return Endpoints.base + "/StudentLocation"
                case .postSession:
                    return Endpoints.base + "/session"
                case .deleteSession:
                    return Endpoints.base + "/session"
                case .getUserData:
                    return Endpoints.base + "/users/\(Auth.userId)"
            }
        }
        
        var url: URL {
            return URL(string: stringValue)!
        }
    }
    
    class func taskForGETRequest<ResponseType: Decodable>(url: URL, responseType: ResponseType.Type, isJsonFormat: Bool, completion: @escaping (ResponseType?, Error?) -> Void) -> URLSessionDataTask {
        let task = URLSession.shared.dataTask(with: url) { data, response, error in
            guard let data = data else {
                DispatchQueue.main.async {
                    completion(nil, error)
                }
                return
            }
            
            var newData = data
            
            if !isJsonFormat {
                let range: Range = 5..<data.count
                newData = data.subdata(in: range)
            }
            
            let decoder = JSONDecoder()
            do {
                let responseObject = try decoder.decode(ResponseType.self, from: newData)
                DispatchQueue.main.async {
                    completion(responseObject, nil)
                }
            } catch {
                DispatchQueue.main.async {
                    completion(nil, error)
                }
            }
        }
        task.resume()
        return task
    }
    
    class func taskForPOSTRequest<RequestType: Encodable, ResponseType: Decodable>(url: URL, responseType: ResponseType.Type, body: RequestType, isAuthen: Bool, completion: @escaping (ResponseType?, Error?) -> Void) {
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.addValue("application/json", forHTTPHeaderField: "Accept")
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try! JSONEncoder().encode(body)
        let task = URLSession.shared.dataTask(with: request) { data, response, error in
            guard let data = data else {
                DispatchQueue.main.async {
                    completion(nil, error)
                }
                return
            }
            var newData = data
            //Becuz response of session api is not a json format, it seems like:
            //    ")]}'{"account":{"registered":true,"key":"xxx"},"session":{"id":"xxx","expiration":"xxx"}}"
            //  So, we need to get it from index 5
             
            if isAuthen {
                let range: Range = 5..<data.count
                newData = data.subdata(in: range)
            }
            let decoder = JSONDecoder()
            do {
                let responseObject = try decoder.decode(ResponseType.self, from: newData)
                DispatchQueue.main.async {
                    completion(responseObject, nil)
                }
            } catch {
                DispatchQueue.main.async {
                    completion(nil, error)
                }
            }
        }
        task.resume()
    }
    
    class func getStudentInformation(completion: @escaping ([StudentInformation]?, Error?) -> Void) {
        taskForGETRequest(url: Endpoints.getStudentLocation.url, responseType: GetStudentInformation.self, isJsonFormat: true) { response, error in
            if let response = response {
                completion(response.results, nil)
            } else {
                completion([], error)
            }
        }
    }
    
    class func getCurrentUserInformation(completion: @escaping ([StudentInformation]?, Error?) -> Void) {
        taskForGETRequest(url: Endpoints.getCurrentUserLocation.url, responseType: GetStudentInformation.self, isJsonFormat: true) { response, error in
            if let response = response {
                completion(response.results, nil)
            } else {
                completion(nil, error)
            }
        }
    }
    
    class func getPublicUserData(completion: @escaping (Bool, Error?) -> Void) {
        taskForGETRequest(url: Endpoints.getUserData.url, responseType: PublicUserDataResponse.self, isJsonFormat: false) { response, error in
            if let response = response {
                Auth.firstName = response.firstName ?? ""
                Auth.lastName = response.lastName ?? ""
                completion(true, nil)
            } else {
                completion(false, error)
            }
        }
    }
    
    class func postStudentInformation(studentInformation: StudentInformationRequest, completion: @escaping (Bool, Error?) -> Void) {
        taskForPOSTRequest(url: Endpoints.postStudentLocation.url, responseType: PostStudentInformation.self, body: studentInformation, isAuthen: false) { response, error in
            if let response = response {
                completion(true, nil)
            } else {
                completion(false, error)
            }
        }
    }
    
    class func login(username: String, password: String, completion: @escaping (Bool, Error?) -> Void) {
        let body = SessionRequest(udacity: LoginRequest(username: username, password: password))
        taskForPOSTRequest(url: Endpoints.postSession.url, responseType: postSession.self, body: body, isAuthen: true) { response, error in
            if let response = response {
                Auth.sessionId = response.session.id
                Auth.userId = response.account.key
                completion(true, nil)
            } else {
                completion(false, error)
            }
        }
    }
    
    class func logout(completion: @escaping (Bool, Error?) -> Void) {
        var request  = URLRequest(url: Endpoints.deleteSession.url)
        request.httpMethod = "DELETE"
        var xsrfCookie: HTTPCookie? = nil
        let sharedCookieStorage = HTTPCookieStorage.shared
        for cookie in sharedCookieStorage.cookies! {
            if cookie.name == "XSRF-TOKEN" { xsrfCookie = cookie }
        }
        if let xsrfCookie = xsrfCookie {
            request.setValue(xsrfCookie.value, forHTTPHeaderField: "X-XSRF-TOKEN")
        }
        let session = URLSession.shared
        let task = session.dataTask(with: request) { data, response, error in
            if error != nil {
                completion(false, error)
            } else {
                clearAllData()
                completion(true, nil)
            }
        }
        task.resume()
    }
    
    class func clearAllData() {
        Auth.sessionId = ""
        Auth.userId = ""
        StudentsData.sharedInstance().clearCachedData()
    }
}
