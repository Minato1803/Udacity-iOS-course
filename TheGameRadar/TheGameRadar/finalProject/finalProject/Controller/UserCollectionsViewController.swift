//
//  UserCollectionsViewController.swift
//  finalProject
//
//  Created by kai on 12/8/24.
//

import UIKit
import CoreData

class UserCollectionsViewController: UIViewController, NSFetchedResultsControllerDelegate {
    
    @IBOutlet weak var favoritedView: UIView!
    @IBOutlet weak var wishListView: UIView!
    @IBOutlet weak var favoritedItemCount: UILabel!
    @IBOutlet weak var wishlistItemCount: UILabel!
    
    var dataController: DataController!
    var fetchedWishlistResultsController: NSFetchedResultsController<WishlistCollections>!
    var fetchedFavoritedResultsController: NSFetchedResultsController<FavoritedCollections>!
    
    fileprivate func setUpFetchedWishlistResultsController() {
        let fetchRequest: NSFetchRequest<WishlistCollections> = WishlistCollections.fetchRequest()
        let sortDescriptor = NSSortDescriptor(key: "uniqueId", ascending: false)
        fetchRequest.sortDescriptors = [sortDescriptor]
        
        fetchedWishlistResultsController = NSFetchedResultsController(fetchRequest: fetchRequest,
                                                                      managedObjectContext: dataController.viewContext,
                                                                      sectionNameKeyPath: nil,
                                                                      cacheName: "wishlistInfo")
        fetchedWishlistResultsController.delegate = self
        
        do {
            try fetchedWishlistResultsController.performFetch()
        } catch {
            fatalError("The fetch could not be performed: \(error.localizedDescription)")
        }
    }
    
    fileprivate func setUpFetchedFavoritedResultsController() {
        let fetchRequest: NSFetchRequest<FavoritedCollections> = FavoritedCollections.fetchRequest()
        let sortDescriptor = NSSortDescriptor(key: "uniqueId", ascending: false)
        fetchRequest.sortDescriptors = [sortDescriptor]
        
        fetchedFavoritedResultsController = NSFetchedResultsController(fetchRequest: fetchRequest,
                                                                       managedObjectContext: dataController.viewContext,
                                                                       sectionNameKeyPath: nil,
                                                                       cacheName: "favoritedInfo")
        fetchedFavoritedResultsController.delegate = self
        
        do {
            try fetchedFavoritedResultsController.performFetch()
        } catch {
            fatalError("The fetch could not be performed: \(error.localizedDescription)")
        }
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        setUpFetchedWishlistResultsController()
        setUpFetchedFavoritedResultsController()
        setUpCollections()
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        let delegate = UIApplication.shared.delegate as! AppDelegate
        dataController = delegate.dataController
        
        setUpFetchedWishlistResultsController()
        setUpFetchedFavoritedResultsController()
        setUpCollections()
        setUpAction()
        
    }
    
    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        fetchedWishlistResultsController = nil
        fetchedFavoritedResultsController = nil
    }
    
    func setUpCollections() {
        if let wishlistInfo = fetchedWishlistResultsController.fetchedObjects {
            wishlistItemCount.attributedText =
            NSAttributedString(string: String(wishlistInfo.count),
                               attributes: [.foregroundColor: UIColor(red: 3.0/255.0, green: 127.0/255.0, blue: 81.0/255.0, alpha:1.0),])
        }
        
        if let favoritedInfo = fetchedFavoritedResultsController.fetchedObjects {
            favoritedItemCount.attributedText =
            NSAttributedString(string: String(favoritedInfo.count),
                               attributes: [.foregroundColor: UIColor(red: 3.0/255.0, green: 127.0/255.0, blue: 81.0/255.0, alpha:1.0),])
        }
    }
    
    func setUpAction() {
        self.favoritedView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(onClickedFavorited)))
        self.wishListView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(onClickedWishlist)))
    }
    
    @objc func onClickedFavorited() {
        performSegue(withIdentifier: "openFavoritedCollections", sender: nil)
    }
    
    @objc func onClickedWishlist() {
        performSegue(withIdentifier: "openWishlistCollections", sender: nil)
    }
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if(segue.identifier == "openFavoritedCollections") {
            let favoritesViewController = segue.destination as! FavoritesViewController
            //            favoritesViewController.dataController = self.dataController
        } else if segue.identifier == "openWishlistCollections" {
            let wishlistViewController = segue.destination as! WishListViewController
            wishlistViewController.dataController = self.dataController
        }
    }
}
