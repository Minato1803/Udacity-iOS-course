//
//  InformationPostingViewController.swift
//  OnTheMap
//
//  Created by kai on 26/6/24.
//

import UIKit
import MapKit

class InformationPostingViewController: UIViewController, UITextFieldDelegate, UINavigationControllerDelegate {

    @IBOutlet weak var yourLocationTextField: UITextField!
    @IBOutlet weak var activityIndicator: UIActivityIndicatorView!
    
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
        initializeTextField(yourLocationTextField, "Enter your Location Here")
    }
    
    @IBAction func onCancel(_ sender: Any) {
        initializeTextField(yourLocationTextField, "Enter your Location Here")
        dismissInformationPostingView()
    }
    
    @IBAction func onFindLocation(_ sender: Any) {
        let geocoder = CLGeocoder()
        
        setProgressIndicator(true)
        geocoder.geocodeAddressString(yourLocationTextField.text ?? "", completionHandler: handleGeocodeAddressString(withPlacemarks:error:))
    }
    
    func handleGeocodeAddressString(withPlacemarks placemarks: [CLPlacemark]?, error: Error?) {
        setProgressIndicator(false)
        if error != nil {
            showFetchFailure(title: "Search Failed", message: error?.localizedDescription ?? "Unable to Find this Location")
            return
        }
        var location: CLLocation?

        if let placemarks = placemarks, placemarks.count > 0 {
            location = placemarks.first?.location
        }

        if let location = location {
            let coordinate = location.coordinate

            let userInformation =
                    StudentInformationRequest.init(uniqueKey: OnTheMapClient.Auth.userId,
                                                   firstName: OnTheMapClient.Auth.firstName,
                                                   lastName: OnTheMapClient.Auth.lastName,
                                                   mapString: yourLocationTextField?.text ?? "",
                                                   mediaURL: "",
                                                   latitude: coordinate.latitude,
                                                   longitude: coordinate.longitude)
            performSegue(withIdentifier: "openShareLocation", sender: userInformation)
        } else {
            showFetchFailure(title: "Search Failed", message: error?.localizedDescription ?? "Unable to Find this Location")
            return
        }
        
    }
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if(segue.identifier == "openShareLocation") {
            let shareLocationController = segue.destination as! ShareLocationViewController
            let userInformation = sender as! StudentInformationRequest
            shareLocationController.userInformation = userInformation
        }
    }
    
    func setProgressIndicator(_ isShowProgress: Bool) {
        if isShowProgress {
            activityIndicator.startAnimating()
        } else {
            activityIndicator.stopAnimating()
        }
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
        yourLocationTextField.text = ""
    }
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }

}
