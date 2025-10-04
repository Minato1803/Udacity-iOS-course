//
//  F2PTableViewCell.swift
//  finalProject
//
//  Created by kai on 18/8/24.
//

import UIKit

class F2PTableViewCell: UITableViewCell {
    
    @IBOutlet weak var releaseDateBgView: UIView!
    @IBOutlet weak var gameTitleBgView: UIView!
    @IBOutlet weak var gameThumbnail: UIImageView!
    @IBOutlet weak var gameTitle: UILabel!
    @IBOutlet weak var releaseDate: UILabel!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        
        releaseDateBgView.layer.cornerRadius = 10
        releaseDateBgView.layer.maskedCorners = [.layerMinXMinYCorner, .layerMinXMaxYCorner]
        releaseDateBgView.clipsToBounds = true
        
        gameTitleBgView.layer.cornerRadius = 10
        gameTitleBgView.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
        gameTitleBgView.clipsToBounds = true
        
    }
    
}
