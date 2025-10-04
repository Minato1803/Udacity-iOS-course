//
//  UIViewController+Extension.swift
//  VirtualTourist
//
//  Created by kai on 2/8/24.
//

import UIKit

extension UIViewController {
    func showFetchFailure(title: String, message: String) {
        let alertVC = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alertVC.addAction(UIAlertAction(title: "OK", style: .default, handler: nil))
        present(alertVC, animated: true, completion: nil)
    }
}
