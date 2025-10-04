//
//  SentMemeTableViewController.swift
//  MemeMe
//
//  Created by kai on 30/5/24.
//

import Foundation
import UIKit


class SentMemeTableViewController: UIViewController, UITableViewDataSource, UITableViewDelegate {
    
    @IBOutlet weak var tableView: UITableView!
    
    var allMemes : [MemeModel]! {
        let object = UIApplication.shared.delegate
        let appDelegate = object as! AppDelegate
        return appDelegate.memes
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        tableView.reloadData()
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // Initialize table attributes
        tableView.rowHeight = 128.0
        tableView.separatorStyle = .none
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return self.allMemes.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        let cell = tableView.dequeueReusableCell(withIdentifier: "MemeCell")!
        let meme = self.allMemes[(indexPath as NSIndexPath).row]
        
        // Initialize textLabel
        cell.textLabel?.textColor = UIColor.black
        cell.textLabel?.font = UIFont(name: "HelveticaNeue-CondensedBlack", size: 40)!
        cell.textLabel?.numberOfLines = 1
        cell.textLabel?.textAlignment = .center
        cell.textLabel?.lineBreakMode = .byTruncatingMiddle
        cell.textLabel?.text = "\(meme.topTextField) \(meme.bottomTextField)"
        // Initialize Image
        cell.imageView?.image = meme.memedImg
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        
        let detailController = self.storyboard!.instantiateViewController(withIdentifier: "MemeDetailViewController") as! MemeDetailViewController
        detailController.memeDetail = self.allMemes[(indexPath as NSIndexPath).row]
        self.navigationController!.pushViewController(detailController, animated: true)
    }
    
    @IBAction func openMemeEditor(_ sender: Any) {
        performSegue(withIdentifier: "openMemeEditor", sender: sender)
    }
}
