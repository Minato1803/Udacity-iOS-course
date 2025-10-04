//
//  MemeDetailViewController.swift
//  MemeMe
//
//  Created by kai on 30/5/24.
//

import Foundation
import UIKit

class MemeDetailViewController: UIViewController {
    var memeDetail: MemeModel!
    @IBOutlet weak var imageView: UIImageView!
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.tabBarController?.tabBar.isHidden = true
        self.imageView!.image = memeDetail.memedImg
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        self.tabBarController?.tabBar.isHidden = false
    }
}
