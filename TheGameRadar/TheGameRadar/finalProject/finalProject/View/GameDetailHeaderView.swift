//
//  GameDetailHeaderView.swift
//  finalProject
//
//  Created by kai on 21/8/24.
//

import Foundation
import UIKit

class GameDetailHeaderView: UIView {
    let thumbnail = UIImageView()
    let getGameButton = UIButton(configuration: UIButton.Configuration.filled())
    let backButton = UIButton(type: .custom)
    
    var onGetGameClicked: (() -> Void)?
    var onBackClicked: (() -> Void)?
    
    override func awakeFromNib() {
        super.awakeFromNib()
        style()
        layout()
    }
    
}

extension GameDetailHeaderView {
    func style() {
        initThumbnail()
        initBackButton()
        initButton("Get Game")
    }
    
    func layout() {
        addSubview(thumbnail)
        addSubview(backButton)
        addSubview(getGameButton)
        
        NSLayoutConstraint.activate([
            
            thumbnail.topAnchor.constraint(equalToSystemSpacingBelow: backButton.bottomAnchor, multiplier: 1),
            thumbnail.leadingAnchor.constraint(equalToSystemSpacingAfter: leadingAnchor, multiplier: 0),
            trailingAnchor.constraint(equalToSystemSpacingAfter: thumbnail.trailingAnchor, multiplier: 0),
            bottomAnchor.constraint(equalToSystemSpacingBelow: thumbnail.bottomAnchor, multiplier: 0),
            
            backButton.topAnchor.constraint(equalToSystemSpacingBelow: topAnchor, multiplier: 0),
            backButton.leadingAnchor.constraint(equalToSystemSpacingAfter: leadingAnchor, multiplier: 1),
            
            getGameButton.leadingAnchor.constraint(equalToSystemSpacingAfter: leadingAnchor, multiplier: 0),
            thumbnail.bottomAnchor.constraint(equalToSystemSpacingBelow: getGameButton.bottomAnchor, multiplier: 3),
        ])
    }
    
    func initBackButton() {
        backButton.translatesAutoresizingMaskIntoConstraints = false
        backButton.setTitleColor(.label, for: .normal)
        backButton.setTitle("Back", for: .normal)
        backButton .setTitleColor(UIColor.blue, for: .normal)
        backButton.setImage(UIImage(systemName: "chevron.left"), for: .normal)
        backButton.tintColor = .blue
        backButton.frame = CGRect(x: 0, y: 0, width: 100.0, height: 33.0)
        backButton.contentMode = .scaleToFill

        backButton.addTarget(self, action: #selector(onClickBack), for: UIControl.Event.touchUpInside)
    }
    
    func initButton(_ label: String) {
        getGameButton.translatesAutoresizingMaskIntoConstraints = false
        getGameButton.setTitleColor(.label, for: .normal)
        getGameButton.setTitle(label, for: .normal)
        getGameButton.tintColor = UIColor.orange
        getGameButton.setTitleColor(UIColor.white, for: .normal)
        getGameButton.layer.shadowOpacity = 1
        getGameButton.layer.shadowRadius = 2
        getGameButton.layer.shadowOffset = CGSize(width: 1, height: 1)
        getGameButton.layer.shadowColor = UIColor.gray.cgColor
        getGameButton.setImage(UIImage(systemName: "link"), for: .normal)
        getGameButton.addTarget(self, action: #selector(onClickGetGame), for: UIControl.Event.touchUpInside)
    }
    
    func initThumbnail() {
        thumbnail.translatesAutoresizingMaskIntoConstraints = false
        let screenSize: CGRect = UIScreen.main.bounds
        thumbnail.frame = CGRect(x: 0, y: 0, width: screenSize.width, height: 230.0)
        thumbnail.contentMode = .scaleToFill
    }
    
    func setThumbnailImage(_ uiImageData: Data) {
        thumbnail.image = UIImage(data: uiImageData)
    }
    
    @objc func onClickGetGame() {
        if let action = self.onGetGameClicked {
            action()
        }
    }
    
    @objc func onClickBack() {
        if let action = self.onBackClicked {
            action()
        }
    }

}
