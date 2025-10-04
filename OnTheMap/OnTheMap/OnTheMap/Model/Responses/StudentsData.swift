//
//  StudentsData.swift
//  OnTheMap
//
//  Created by kai on 28/6/24.
//

import Foundation

class StudentsData: NSObject {
    var students = [StudentInformation]()
    
    class func sharedInstance() -> StudentsData {
        struct Singleton {
            static var sharedInstance = StudentsData()
        }
        return Singleton.sharedInstance
    }
    
    func clearCachedData() {
        students.removeAll()
    }
}
