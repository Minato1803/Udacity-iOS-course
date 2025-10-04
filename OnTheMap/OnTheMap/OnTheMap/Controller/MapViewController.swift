//
//  MapViewController.swift
//  OnTheMap
//
//  Created by kai on 24/6/24.
//

import MapKit
import UIKit

class MapViewController: UIViewController, MKMapViewDelegate {

    
    @IBOutlet weak var addUserLocationButton: UIBarButtonItem!
    @IBOutlet weak var logoutButton: UIBarButtonItem!
    @IBOutlet weak var activityIndicator: UIActivityIndicatorView!
    @IBOutlet weak var mapView: MKMapView!
    var annotations = [MKPointAnnotation]()
    
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        execGetStudentInformation()
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        mapView.delegate = self
        execGetStudentInformation()
    }
    
    @IBAction func addUserLocation(_ sender: Any) {
        execGetCurrentUserInformation(sender)
    }
    
    @IBAction func logout(_ sender: Any) {
        self.showAlertMultiButton(title: "Logout", message: "Are you sure you want to logout?", leftBtn: "Yes", rightBtn: "Cancel") {
            self.execLogout()
        }
    }
    
    func execGetStudentInformation() {
        setProgressIndicator(true)
        OnTheMapClient.getStudentInformation { result, error in
            self.setProgressIndicator(false)
            if error != nil {
                self.showFetchFailure(title: "Get Information Failed", message: error?.localizedDescription ?? "")
            } else {
                if result != nil {
                    self.setupData(result!)
                } else {
                    self.showFetchFailure(title: "Get Information Failed", message: "Unable to get students Location")
                }
            }
        }
    }
    
    func execGetCurrentUserInformation(_ sender: Any) {
        setProgressIndicator(true)
        OnTheMapClient.getCurrentUserInformation { result, error in
            self.setProgressIndicator(false)
            if error != nil {
                self.showFetchFailure(title: "Get Information Failed", message: error?.localizedDescription ?? "")
            } else {
                if result != nil {
                    self.showAlertMultiButton(title: "", message: "You Have Already Posted a Student Location. Would You Like to Overwrite Your Current Location?", leftBtn: "Overwrite", rightBtn: "Cancel") {
                        self.performSegue(withIdentifier: "openAddLocation", sender: sender)
                    }
                } else {
                    self.performSegue(withIdentifier: "openAddLocation", sender: sender)
                }
            }
        }
    }
    
    func execLogout() {
        setProgressIndicator(true)
        OnTheMapClient.logout(completion: handleLogoutResponse(success:error:))
    }
    
    func handleLogoutResponse(success: Bool, error: Error?) {
        setProgressIndicator(false)
        if success {
            DispatchQueue.main.async {
                self.navigationController?.popViewController(animated: true)
                self.dismiss(animated: true, completion: nil)
            }
        } else {
            showFetchFailure(title: "Logout Failed", message: error?.localizedDescription ?? "")
        }
    }
 
    func setupData(_ studentsInfor: [StudentInformation] ) {
        // Clear cached annotations
        clearCachedData()
        // Add new from response
        for item in studentsInfor {
            let annotation = MKPointAnnotation()
            annotation.coordinate = item.getCoordinate()
            annotation.title = item.getFullName()
            annotation.subtitle = item.mediaURL
            annotations.append(annotation)
        }
        
        self.mapView.addAnnotations(annotations)
    }
    
    func clearCachedData() {
        self.mapView.removeAnnotations(mapView.annotations)
        annotations.removeAll()
    }
    
    func setProgressIndicator(_ isShowProgress: Bool) {
        if isShowProgress {
            activityIndicator.startAnimating()
        } else {
            activityIndicator.stopAnimating()
        }
        logoutButton.isEnabled = !isShowProgress
        addUserLocationButton.isEnabled = !isShowProgress
    }
    
    // MARK: - MKMapViewDelegate
    
    func mapView(_ mapView: MKMapView, viewFor annotation: MKAnnotation) -> MKAnnotationView? {
        let reuseId = "pin"
        var pinView = if #available(iOS 16, *) {
            mapView.dequeueReusableAnnotationView(withIdentifier: reuseId) as? MKMarkerAnnotationView
        } else {
            mapView.dequeueReusableAnnotationView(withIdentifier: reuseId) as? MKPinAnnotationView
        }
        
        if pinView == nil {
            pinView = if #available(iOS 16, *) {
                MKMarkerAnnotationView(annotation: annotation, reuseIdentifier: reuseId)
            } else {
                MKPinAnnotationView(annotation: annotation, reuseIdentifier: reuseId)
            }
            pinView!.canShowCallout = true
            pinView!.tintColor = .red
            pinView!.rightCalloutAccessoryView = UIButton(type: .detailDisclosure)
        }
        else {
            pinView!.annotation = annotation
        }
        
        return pinView
    }
    
    func mapView(_ mapView: MKMapView, annotationView view: MKAnnotationView, calloutAccessoryControlTapped control: UIControl) {
        if control == view.rightCalloutAccessoryView {
            let app = UIApplication.shared
            if let toOpen = view.annotation?.subtitle! {
                if verifyUrl(urlString: toOpen) {
                    app.open(URL(string: toOpen)!, options: [:], completionHandler: nil)
                } else {
                    showFetchFailure(title: "Open URL Failed", message: "Can't open this URL")
                }
            }
        }
    }
}
