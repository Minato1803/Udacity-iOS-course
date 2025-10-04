//
//  StudentLocation.swift
//  OnTheMap
//
//  Created by kai on 24/6/24.
//

import Foundation
import MapKit

struct StudentInformation: Codable {
    let createdAt: String
    let firstName: String
    let lastName: String
    let latitude: Double
    let longitude: Double
    let mapString: String
    let mediaURL: String
    let objectId: String
    let uniqueKey: String
    let updatedAt: String
    
    init(createdAt: String, firstName: String, lastName: String, latitude: Double, longitude: Double, mapString: String, mediaURL: String, objectId: String, uniqueKey: String, updatedAt: String) {
        self.createdAt = createdAt
        self.firstName = firstName
        self.lastName = lastName
        self.latitude = latitude
        self.longitude = longitude
        self.mapString = mapString
        self.mediaURL = mediaURL
        self.objectId = objectId
        self.uniqueKey = uniqueKey
        self.updatedAt = updatedAt
    }
    
    func getCoordinate() -> CLLocationCoordinate2D {
        let lat = CLLocationDegrees(self.latitude)
        let long = CLLocationDegrees(self.longitude)
        
        return CLLocationCoordinate2D(latitude: lat, longitude: long)
    }
    
    func getFullName() -> String {
        return "\(self.firstName) \(self.lastName)"
    }
}

struct StudentInformationRequest: Codable {
    var uniqueKey: String
    var firstName: String
    var lastName: String
    var mapString: String
    var mediaURL: String
    var latitude: Double
    var longitude: Double
    
    init(uniqueKey: String, firstName: String, lastName: String, mapString: String, mediaURL: String, latitude: Double, longitude: Double) {
        self.uniqueKey = uniqueKey
        self.firstName = firstName
        self.lastName = lastName
        self.mapString = mapString
        self.mediaURL = mediaURL
        self.latitude = latitude
        self.longitude = longitude
    }
    
    func getCoordinate() -> CLLocationCoordinate2D {
        let lat = CLLocationDegrees(self.latitude)
        let long = CLLocationDegrees(self.longitude)
        
        return CLLocationCoordinate2D(latitude: lat, longitude: long)
    }
    
    func getFullName() -> String {
        return "\(self.firstName) \(self.lastName)"
    }
}

struct GetStudentInformation: Codable {
    let results : [StudentInformation]?
}

struct PostStudentInformation: Codable {
    let createdAt: String
    let objectId: String
}

