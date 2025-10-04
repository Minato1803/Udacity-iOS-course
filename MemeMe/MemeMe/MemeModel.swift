//
//  MemeModel.swift
//  MemeMe
//
//  Created by kai on 26/5/24.
//

import Foundation
import UIKit

struct MemeModel {
    var topTextField: String
    var bottomTextField: String
    var originalImg: UIImage
    var memedImg: UIImage
    
    static let topTextField = "topTextField"
    static let bottomTextField = "bottomTextField"
    static let originalImg = UIImage(named: "meme_doge_dog")
    static let memedImg = UIImage(named: "meme_doge_dog")
}
// MARK: Create sample meme
extension MemeModel {

    static var allMemes: [MemeModel] {
        
        var memeArray = [MemeModel]()
        
        for d in MemeModel.localMemesData() {
            memeArray.append(d)
        }
        
        return memeArray
    }
    
    static func localMemesData() -> [MemeModel] {
        
        return [
            MemeModel.init(topTextField: "Mr. doge", bottomTextField: "Coin", originalImg: UIImage(named: "meme_doge_dog")!, memedImg: UIImage(named: "meme_doge_dog")!),
            MemeModel.init(topTextField: "Mr. doge", bottomTextField: "Coin", originalImg: UIImage(named: "meme_doge_dog")!, memedImg: UIImage(named: "meme_doge_dog")!),
            MemeModel.init(topTextField: "Mr. doge", bottomTextField: "Coin", originalImg: UIImage(named: "meme_doge_dog")!, memedImg: UIImage(named: "meme_doge_dog")!),
            MemeModel.init(topTextField: "Mr. doge", bottomTextField: "Coin", originalImg: UIImage(named: "meme_doge_dog")!, memedImg: UIImage(named: "meme_doge_dog")!),
            MemeModel.init(topTextField: "Mr. doge", bottomTextField: "Coin", originalImg: UIImage(named: "meme_doge_dog")!, memedImg: UIImage(named: "meme_doge_dog")!),
            MemeModel.init(topTextField: "Mr. doge", bottomTextField: "Coin", originalImg: UIImage(named: "meme_doge_dog")!, memedImg: UIImage(named: "meme_doge_dog")!),
            MemeModel.init(topTextField: "Mr. doge", bottomTextField: "Coin", originalImg: UIImage(named: "meme_doge_dog")!, memedImg: UIImage(named: "meme_doge_dog")!)
        ]
    }
}
