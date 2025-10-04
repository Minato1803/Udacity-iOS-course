//
//  ShareLocationViewController.swift
//  OnTheMap
//
//  Created by kai on 26/6/24.
//

import UIKit
import MapKit

class ShareLocationViewController: UIViewController, MKMapViewDelegate, UITextFieldDelegate, UINavigationBarDelegate {
    
    @IBOutlet weak var cancelButton: UIBarButtonItem!
    @IBOutlet weak var activityIndicator: UIActivityIndicatorView!
    @IBOutlet weak var submitButton: UIButton!
    @IBOutlet weak var yourLocationMapView: MKMapView!
    @IBOutlet weak var yourMediaURLTextField: UITextField!
    
    
    var userInformation: StudentInformationRequest!

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        subscribeToKeyboardNotifications()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        unsubscribeFromKeyboardNotifications()
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        yourLocationMapView.delegate = self
        initializeTextField(yourMediaURLTextField, "Enter a Link to Share Here")
        setupAnnotationData()
    }
    
    func setupAnnotationData() {
        let annotation = MKPointAnnotation()
        annotation.coordinate = userInformation.getCoordinate()
        annotation.title = userInformation.getFullName()
        annotation.subtitle = yourMediaURLTextField.text
        
        self.yourLocationMapView.addAnnotation(annotation)
        focusLocation(gotoLocation: userInformation.getCoordinate())
    }
    
    func focusLocation(gotoLocation: CLLocationCoordinate2D) {
        let rangeInMeters: Double = 1.0
        let coordinateRegion = MKCoordinateRegion.init(center: gotoLocation,
                                                       latitudinalMeters: rangeInMeters,
                                                       longitudinalMeters: rangeInMeters)
        self.yourLocationMapView.setRegion(coordinateRegion, animated: true)
    }

    @IBAction func onSubmit(_ sender: Any) {
        userInformation.mediaURL = yourMediaURLTextField.text ?? ""
        setProgressIndicator(true)
        OnTheMapClient.postStudentInformation(studentInformation: userInformation, completion: handlePostStudentInfomationResponse(success:error:))
    }
    
    func handlePostStudentInfomationResponse(success: Bool, error: Error?) {
        setProgressIndicator(false)
        if success {
            self.navigationController?.popViewController(animated: true)
            self.presentingViewController?.presentingViewController?.dismiss(animated: true, completion: nil)
        } else {
            showFetchFailure(title: "Submit Failed", message: error?.localizedDescription ?? "Something when wrong!!!")
        }
    }
    
    func setProgressIndicator(_ isShowProgress: Bool) {
        if isShowProgress {
            activityIndicator.startAnimating()
        } else {
            activityIndicator.stopAnimating()
        }
    }
    
    @IBAction func onCancel(_ sender: Any) {
        dismissInformationPostingView()
    }
    
    func dismissInformationPostingView() {
        dismiss(animated: true, completion: nil)
    }
    
    // MARK: Setting default TextField Attributes
    func initializeTextField(_ uiTextField: UITextField, _ content: String) {
        let textAttributes: [NSAttributedString.Key: Any] = [
            NSAttributedString.Key.strokeColor: UIColor.black,
            NSAttributedString.Key.foregroundColor: UIColor.white,
            NSAttributedString.Key.font: UIFont(name: "HelveticaNeue-CondensedBlack", size: 20)!,
            NSAttributedString.Key.strokeWidth:  -1
        ]
        uiTextField.defaultTextAttributes = textAttributes
        uiTextField.autocorrectionType = .yes
        uiTextField.textAlignment = .center
        uiTextField.adjustsFontSizeToFitWidth = true
        uiTextField.minimumFontSize = 17.0
        uiTextField.text = content
        uiTextField.delegate = self
    }
    
    // MARK: textField Delegate
    
    func textFieldDidBeginEditing(_ textField: UITextField) {
        yourMediaURLTextField.text = ""
    }
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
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
                    showFetchFailure(title: "Open URL Failed", message: "Can't not open this URL")
                }
            }
        }
    }
}
