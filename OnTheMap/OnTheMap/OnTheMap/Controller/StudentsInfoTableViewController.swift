//
//  StudentsInfoTableViewController.swift
//  OnTheMap
//
//  Created by kai on 24/6/24.
//

import UIKit

class StudentsInfoTableViewController: UIViewController, UITableViewDataSource, UITableViewDelegate {

    @IBOutlet weak var addUserLocationButton: UIBarButtonItem!
    @IBOutlet weak var logoutButton: UIBarButtonItem!
    @IBOutlet weak var activityIndicator: UIActivityIndicatorView!
    @IBOutlet var tableView: UITableView!
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        execGetStudentsInformation()
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        tableView.rowHeight = 52.0
        tableView.separatorStyle = .singleLine
        execGetStudentsInformation()
    }
    
    @IBAction func logout(_ sender: Any) {
        self.showAlertMultiButton(title: "Logout", message: "Are you sure you want to logout?", leftBtn: "Yes", rightBtn: "Cancel") {
            self.execLogout()
        }
    }
    
    @IBAction func addUserLocation(_ sender: Any) {
        execGetCurrentUserInformation(sender)
    }
    
    
    
    func execGetStudentsInformation() {
        setProgressIndicator(true)
        OnTheMapClient.getStudentInformation { result, error in
            self.setProgressIndicator(false)
            if(error != nil) {
                self.showFetchFailure(title: "Get Information Failed", message: error?.localizedDescription ?? "")
            } else {
                if result != nil {
                    StudentsData.sharedInstance().students = result! as [StudentInformation]
                    self.tableView.reloadData()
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
    
    func setProgressIndicator(_ isShowProgress: Bool) {
        if isShowProgress {
            activityIndicator.startAnimating()
        } else {
            activityIndicator.stopAnimating()
        }
        logoutButton.isEnabled = !isShowProgress
        addUserLocationButton.isEnabled = !isShowProgress
    }
    
    // MARK: - TableViewDelegate
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return StudentsData.sharedInstance().students.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        let cell = tableView.dequeueReusableCell(withIdentifier: "StudentInfoCell")!
        let studentInfo = StudentsData.sharedInstance().students[(indexPath as NSIndexPath).row]
        
        // Initialize textLabel
        cell.textLabel?.textColor = UIColor.black
        cell.textLabel?.font = UIFont(name: "HelveticaNeue-CondensedBlack", size: 20)!
        cell.textLabel?.numberOfLines = 1
        cell.textLabel?.textAlignment = .left
        cell.textLabel?.lineBreakMode = .byTruncatingMiddle
        cell.textLabel?.text = studentInfo.getFullName()
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let app = UIApplication.shared
        let currentItem = StudentsData.sharedInstance().students[(indexPath as NSIndexPath).row] as StudentInformation
        if !currentItem.mediaURL.isEmpty {
            if verifyUrl(urlString: currentItem.mediaURL) {
                app.open(URL(string: currentItem.mediaURL)!, options: [:], completionHandler: nil)
            } else {
                showFetchFailure(title: "Open URL Failed", message: "Can't not open this URL")
            }
        }
    }
}
