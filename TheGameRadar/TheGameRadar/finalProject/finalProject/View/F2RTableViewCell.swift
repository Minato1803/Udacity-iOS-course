//
//  F2RTableViewCell.swift
//  finalProject
//
//  Created by kai on 19/8/24.
//

import UIKit

class F2RTableViewCell: UITableViewCell {

    @IBOutlet weak var usersOwned: UILabel!
    @IBOutlet weak var usersBg: UIView!
    @IBOutlet weak var regularPrice: UILabel!
    @IBOutlet weak var priceBg: UIView!
    @IBOutlet weak var gameTitle: UILabel!
    @IBOutlet weak var gameTitleBg: UIView!
    @IBOutlet weak var publishedDateBg: UIView!
    @IBOutlet weak var publishedDate: UILabel!
    @IBOutlet weak var imageThumbnail: UIImageView!
    
    
    override func awakeFromNib() {
        publishedDateBg.layer.cornerRadius = 10
        publishedDateBg.layer.maskedCorners = [.layerMinXMinYCorner, .layerMinXMaxYCorner]
        publishedDateBg.clipsToBounds = true
        
        priceBg.layer.cornerRadius = 10
        priceBg.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
        priceBg.clipsToBounds = true
        
        usersBg.layer.cornerRadius = 10
        usersBg.layer.maskedCorners = [.layerMaxXMinYCorner, .layerMaxXMaxYCorner]
        usersBg.clipsToBounds = true
    }
}
