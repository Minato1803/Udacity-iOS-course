//
//  UIViewController+Extension.swift
//  finalProject
//
//  Created by kai on 13/8/24.
//

import UIKit

extension UIViewController {
    func verifyUrl (url: URL?) -> Bool {
        if let url = url {
            return UIApplication.shared.canOpenURL(url as URL)
        }
        return false
    }
    
    func setProgressIndicator(activityIndicator: UIActivityIndicatorView, _ isShowProgress: Bool) {
        if isShowProgress {
            activityIndicator.startAnimating()
        } else {
            activityIndicator.stopAnimating()
        }
    }
    
    func showFetchFailure(title: String, message: String) {
        let alertVC = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alertVC.addAction(UIAlertAction(title: "OK", style: .default, handler: nil))
        present(alertVC, animated: true, completion: nil)
    }
    
    func showAlertMultiButton(title: String, message: String, leftBtn: String, rightBtn: String, completion: @escaping () -> Void) {
        let alertVC = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alertVC.addAction(UIAlertAction(title: leftBtn, style: .default, handler: { (action) -> Void in
            completion()
        }))
        alertVC.addAction(UIAlertAction(title: rightBtn, style: .default, handler: nil))
        self.present(alertVC, animated: true, completion: nil)
    }
    
    func subscribeToKeyboardNotifications() {
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillShow(_:)), name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillHide(_:)), name: UIResponder.keyboardWillHideNotification, object: nil)
    }
    
    func unsubscribeFromKeyboardNotifications() {
        NotificationCenter.default.removeObserver(self, name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.removeObserver(self, name: UIResponder.keyboardWillHideNotification, object: nil)
    }
    
    // MARK: modify showing keyboard frame
    @objc func keyboardWillShow(_ notification:Notification) {
        
        guard let userInfo = notification.userInfo,
              let keyboardSize = userInfo[UIResponder.keyboardFrameEndUserInfoKey] as? NSValue, // of CGRect
              let currentTextField = UIResponder.currentFirst() as? UITextField else {return}
        
        let keyboardTopY = keyboardSize.cgRectValue.origin.y
        let convertedTextFieldFrame = view.convert(currentTextField.frame, from: currentTextField.superview)
        let textFieldBottomY = convertedTextFieldFrame.origin.y + convertedTextFieldFrame.size.height
        
        // If textField bottom is below keyboard bottom - bump the frame up
        if textFieldBottomY > keyboardTopY {
            let textBoxY = convertedTextFieldFrame.origin.y
            let newFrameY = (textBoxY - keyboardTopY / 2) * -1
            view.frame.origin.y = newFrameY
        }
    }
    
    @objc func keyboardWillHide(_ notification:Notification) {
        view.frame.origin.y = 0
    }
    
    func formatDatetime(formatterGet: String, formatterSet: String, formatterString: String) -> String {
        let dateFormatterGet = DateFormatter()
        dateFormatterGet.dateFormat = formatterGet
        
        let dateFormatterPrint = DateFormatter()
        dateFormatterPrint.dateFormat = formatterSet
        
        let date: NSDate? = dateFormatterGet.date(from: formatterString) as NSDate?
        return dateFormatterPrint.string(from: date! as Date)
    }
    
    func convertDateStringToDate(dateString: String) -> Date? {
        let dateFormatterGet = DateFormatter()
        dateFormatterGet.dateFormat = "yyyy-MM-dd HH:mm:ss"
        
        return dateFormatterGet.date(from: dateString)
    }
    
    func checkTimeLeft(startDateString: String, endDateString: String?) -> String {
        if let releasedDate = endDateString {
            let stDate = convertDateStringToDate(dateString: startDateString)
            let edDate = convertDateStringToDate(dateString: releasedDate)
            return edDate?.offset(from: stDate!) ?? "Limited Time"
        }
        return "Unlimited Time"
    }
    
    func addBackButton() {
        let backButton = UIButton(type: .custom)
        if #available(iOS 13.0, *) {
            backButton.setImage(UIImage(systemName: "chevron.left"), for: .normal)
        }
        else {
            backButton.setImage(UIImage(named: "backChevon"), for: .normal)
        }
        backButton.imageView?.contentMode = .scaleAspectFit
        backButton.setTitle("Back", for: .normal)
        backButton.setTitleColor(backButton.tintColor, for: .normal)
        
        self.navigationItem.leftBarButtonItem = UIBarButtonItem(customView: backButton)
    }
}

extension Date {
    /// Returns the amount of years from another date
    func years(from date: Date) -> Int {
        return Calendar.current.dateComponents([.year], from: date, to: self).year ?? 0
    }
    /// Returns the amount of months from another date
    func months(from date: Date) -> Int {
        return Calendar.current.dateComponents([.month], from: date, to: self).month ?? 0
    }
    /// Returns the amount of weeks from another date
    func weeks(from date: Date) -> Int {
        return Calendar.current.dateComponents([.weekOfMonth], from: date, to: self).weekOfMonth ?? 0
    }
    /// Returns the amount of days from another date
    func days(from date: Date) -> Int {
        return Calendar.current.dateComponents([.day], from: date, to: self).day ?? 0
    }
    /// Returns the amount of hours from another date
    func hours(from date: Date) -> Int {
        return Calendar.current.dateComponents([.hour], from: date, to: self).hour ?? 0
    }
    /// Returns the amount of minutes from another date
    func minutes(from date: Date) -> Int {
        return Calendar.current.dateComponents([.minute], from: date, to: self).minute ?? 0
    }
    /// Returns the amount of seconds from another date
    func seconds(from date: Date) -> Int {
        return Calendar.current.dateComponents([.second], from: date, to: self).second ?? 0
    }
    /// Returns the a custom time interval description from another date
    func offset(from date: Date) -> String {
        if years(from: date)   > 0 { return "\(years(from: date)) Years left"}
        if months(from: date)  > 0 { return "\(months(from: date)) Months left"}
        if weeks(from: date)   > 0 { return "\(weeks(from: date)) Weeks left"}
        if days(from: date)    > 0 { return "\(days(from: date)) Days left"}
        if hours(from: date)   > 0 { return "\(hours(from: date)) Hours left"}
        if minutes(from: date) > 0 { return "\(minutes(from: date)) Minutes left"}
        if seconds(from: date) > 0 { return "\(seconds(from: date)) Seconds left"}
        return ""
    }
}
