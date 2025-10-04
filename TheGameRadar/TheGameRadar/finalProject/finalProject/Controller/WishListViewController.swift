//
//  WishListViewController.swift
//  finalProject
//
//  Created by kai on 12/8/24.
//

import UIKit
import CoreData

class WishListViewController: UIViewController, NSFetchedResultsControllerDelegate {
    
    @IBOutlet weak var noPageView: UIView!
    @IBOutlet weak var searchbarView: UISearchBar!
    @IBOutlet weak var wishListNavigationItem: UINavigationItem!
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var backItem: UIBarButtonItem!
    
    var dataController: DataController!
    var fetchedResultsController: NSFetchedResultsController<WishlistCollections>!
    var fetchedWishlistResultsController: NSFetchedResultsController<WishlistCollections>!
    var fetchedF2RResultsController:NSFetchedResultsController<F2RGameInfo>!
    var fetchedF2PResultsController:NSFetchedResultsController<F2PGameInfo>!
    private let searchController = UISearchController(searchResultsController: nil)
    let cellSpacingHeight: CGFloat = CGFloat(5.0)
    var isLoading = false
    var searchActive : Bool = false
    var allGames: [AnyObject] = []
    var filteredGames: [AnyObject] = []
    lazy var displayData: [AnyObject]! = {
        if allGames.isEmpty {
            return []
        } else {
            return Array(allGames.prefix(10))
        }
    }()
    
    fileprivate func setUpFetchedResultsController() {
        let fetchRequest: NSFetchRequest<WishlistCollections> = WishlistCollections.fetchRequest()
        let sortDescriptor = NSSortDescriptor(key: "createdAt", ascending: false)
        fetchRequest.sortDescriptors = [sortDescriptor]
        
        fetchedResultsController = NSFetchedResultsController(fetchRequest: fetchRequest,
                                                              managedObjectContext: dataController.viewContext,
                                                              sectionNameKeyPath: nil,
                                                              cacheName: "wishlistCollectionsInfo")
        fetchedResultsController.delegate = self
        
        do {
            try fetchedResultsController.performFetch()
        } catch {
            fatalError("The fetch could not be performed: \(error.localizedDescription)")
        }
    }
    
    fileprivate func setUpFetchedF2RResultsController(uniqueID: String) {
        let fetchRequest:NSFetchRequest<F2RGameInfo> = F2RGameInfo.fetchRequest()
        fetchRequest.predicate = NSPredicate(format: "uniqueId = %@", "\(uniqueID)")
        let sortDescriptor = NSSortDescriptor(key: "publishedDate", ascending: false)
        fetchRequest.sortDescriptors = [sortDescriptor]
        
        fetchedF2RResultsController = NSFetchedResultsController(fetchRequest: fetchRequest, managedObjectContext: dataController.viewContext, sectionNameKeyPath: nil, cacheName: nil)
        fetchedF2RResultsController.delegate = self
        do {
            try fetchedF2RResultsController.performFetch()
        } catch {
            fatalError("The fetch could not be performed: \(error.localizedDescription)")
        }
    }
    
    fileprivate func setUpFetchedF2PResultsController(uniqueID: String) {
        let fetchRequest:NSFetchRequest<F2PGameInfo> = F2PGameInfo.fetchRequest()
        fetchRequest.predicate = NSPredicate(format: "uniqueId = %@", "\(uniqueID)")
        let sortDescriptor = NSSortDescriptor(key: "releaseDate", ascending: false)
        fetchRequest.sortDescriptors = [sortDescriptor]
        
        fetchedF2PResultsController = NSFetchedResultsController(fetchRequest: fetchRequest, managedObjectContext: dataController.viewContext, sectionNameKeyPath: nil, cacheName: nil)
        fetchedF2PResultsController.delegate = self
        do {
            try fetchedF2PResultsController.performFetch()
        } catch {
            fatalError("The fetch could not be performed: \(error.localizedDescription)")
        }
    }
    
    fileprivate func setUpFetchedWishlistResultsController(uniqueID: String) {
        let fetchRequest:NSFetchRequest<WishlistCollections> = WishlistCollections.fetchRequest()
        fetchRequest.predicate = NSPredicate(format: "uniqueId = %@", "\(uniqueID)")
        let sortDescriptor = NSSortDescriptor(key: "createdAt", ascending: false)
        fetchRequest.sortDescriptors = [sortDescriptor]
        
        fetchedWishlistResultsController = NSFetchedResultsController(fetchRequest: fetchRequest, managedObjectContext: dataController.viewContext, sectionNameKeyPath: nil, cacheName: nil)
        fetchedWishlistResultsController.delegate = self
        do {
            try fetchedWishlistResultsController.performFetch()
        } catch {
            fatalError("The fetch could not be performed: \(error.localizedDescription)")
        }
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        self.tableView.register(UINib.init(nibName: "F2PTableViewCell", bundle: .main), forCellReuseIdentifier: "F2PTableViewCell")
        self.tableView.register(UINib.init(nibName: "F2RTableViewCell", bundle: .main), forCellReuseIdentifier: "F2RTableViewCell")
        self.tableView.register(UINib.init(nibName: "LoadingViewCell", bundle: .main), forCellReuseIdentifier: "loadingCellId")
        setUpFetchedResultsController()
        tableView.reloadData()
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        let delegate = UIApplication.shared.delegate as! AppDelegate
        dataController = delegate.dataController
        searchbarView.delegate = self
        
        setUpFetchedResultsController()
        initializeAllItems()
    }
    
    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        fetchedResultsController = nil
    }
    
    func initializeAllItems() {
        tableView.delegate = self
        tableView.dataSource = self
        tableView.sectionHeaderTopPadding = 0
        
        if let wishlistItems = fetchedResultsController.fetchedObjects {
            if !wishlistItems.isEmpty {
                for wishlistItem in wishlistItems {
                    /// If gameCategory true, the item is F2P
                    /// Otherwise, if gameCategory false, the item is F2R
                    if wishlistItem.gameCategory {
                        setUpFetchedF2PResultsController(uniqueID: wishlistItem.uniqueId!)
                        if let f2PItem = fetchedF2PResultsController.fetchedObjects?.first {
                            allGames.append(f2PItem)
                        }
                        self.fetchedF2PResultsController = nil
                    } else {
                        setUpFetchedF2RResultsController(uniqueID: wishlistItem.uniqueId!)
                        if let f2RItem = fetchedF2RResultsController.fetchedObjects?.first {
                            allGames.append(f2RItem)
                        }
                        self.fetchedF2RResultsController = nil
                    }
                }
                displayData = Array(allGames.prefix(10))
                DispatchQueue.main.async {
                    self.noPageView.isHidden = true
                    self.tableView.reloadData()
                }
            } else {
                noPageView.isHidden = false
            }
            
        } else {
            noPageView.isHidden = false
        }
    }
    
    @resultBuilder
    public class NSAttributedStringBuilder {
        public static func buildBlock(_ components: NSAttributedString...) -> NSAttributedString {
            let result = NSMutableAttributedString(string: "")
            
            return components.reduce(into: result) { (result, current) in result.append(current) }
        }
    }
    
    @IBAction func onBackPress(_ sender: Any) {
        self.dismiss(animated: true, completion: nil)
    }
}

extension WishListViewController: UISearchBarDelegate {
    func inSearchMode(_ searchBar: UISearchBar) -> Bool {
        let searchText = searchBar.text ?? ""
        
        return searchActive && !searchText.isEmpty
    }
    
    func searchBarTextDidBeginEditing(_ searchBar: UISearchBar) {
        searchActive = true
    }
    
    func searchBarTextDidEndEditing(_ searchBar: UISearchBar) {
        searchActive = false
    }
    
    func searchBarCancelButtonClicked(_ searchBar: UISearchBar) {
        searchActive = false
    }
    
    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        searchActive = false
    }
    
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        self.filteredGames = []
        
        guard !searchText.isEmpty else {
            DispatchQueue.main.async {
                self.tableView.reloadData()
            }
            return
        }
        
        for item in self.allGames {
            if let f2PItem = item as? F2PGameInfo {
                if f2PItem.title!.lowercased().contains(searchText.lowercased()) {
                    self.filteredGames.append(f2PItem)
                }
            } else if let f2RItem = item as? F2RGameInfo {
                if f2RItem.title!.lowercased().contains(searchText.lowercased()) {
                    self.filteredGames.append(f2RItem)
                }
            }
        }
        
        DispatchQueue.main.async {
            if(self.filteredGames.count == 0){
                self.noPageView.isHidden = false
                self.searchActive = false;
            } else {
                self.noPageView.isHidden = true
                self.searchActive = true;
            }
            self.tableView.reloadData()
        }
        
    }
}

extension WishListViewController: UITableViewDataSource, UITableViewDelegate {
    
    // MARK: - TableViewDelegate
    func numberOfSections(in tableView: UITableView) -> Int {
        let inSearchMode = inSearchMode(searchbarView)
        if inSearchMode  {
            return self.filteredGames.count
        } else {
            if self.displayData.isEmpty {
                return 0
            } else if self.displayData.count <= 10 {
                return self.displayData.count
            } else {
                return self.displayData.count + 1
            }
        }
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        let inSearchMode = inSearchMode(searchbarView)
        let sectionCount = inSearchMode ? self.filteredGames.count : self.displayData.count
        
        if indexPath.section != sectionCount {
            return 280.0
        } else {
            return 50.0
        }
    }
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        return cellSpacingHeight
    }
    
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let headerView = UIView()
        headerView.backgroundColor = UIColor.clear
        return headerView
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let inSearchMode = inSearchMode(searchbarView)
        let sectionCount = inSearchMode ? self.filteredGames.count : self.displayData.count
        
        if indexPath.section != sectionCount {
            let itemView = inSearchMode ? self.filteredGames[indexPath.section] : self.displayData[indexPath.section]
            if let f2PItem = itemView as? F2PGameInfo {
                let cell : F2PTableViewCell = tableView.dequeueReusableCell(withIdentifier: "F2PTableViewCell", for: indexPath) as! F2PTableViewCell
                
                if let imgData = f2PItem.image {
                    let loadedImage = UIImage(data: imgData)
                    if let loadedImage = loadedImage {
                        cell.gameThumbnail.image = loadedImage
                    }
                }
                cell.gameTitle.text = f2PItem.title
                cell.releaseDate.text = f2PItem.releaseDate
                
                cell.layer.borderColor = UIColor.black.cgColor
                cell.layer.borderWidth = 1
                cell.layer.cornerRadius = 5
                cell.clipsToBounds = true
                
                return cell
            } else if let f2RItem = itemView as? F2RGameInfo {
                let cell : F2RTableViewCell = tableView.dequeueReusableCell(withIdentifier: "F2RTableViewCell", for: indexPath) as! F2RTableViewCell
                
                if let imgData = f2RItem.image {
                    let loadedImage = UIImage(data: imgData)
                    if let loadedImage = loadedImage {
                        cell.imageThumbnail.image = loadedImage
                    }
                }
                cell.gameTitle.text = f2RItem.title
                cell.publishedDate.text = formatDatetime(formatterGet: "yyyy-MM-dd HH:mm:ss", formatterSet: "yyyy-MM-dd", formatterString: f2RItem.publishedDate!)
                
                if let regularPrice = f2RItem.worth {
                    if !regularPrice.isEmpty && regularPrice != "N/A" {
                        let attributeString = F2RGamesViewController.composing {
                            NSAttributedString(string: regularPrice,
                                               attributes: [
                                                .strikethroughStyle : NSUnderlineStyle.single.rawValue,
                                                .strikethroughColor: UIColor.red,
                                                .foregroundColor: UIColor.red,
                                               ])
                            NSAttributedString(string: " $0.00",
                                               attributes: [
                                                .foregroundColor: UIColor.green,
                                               ])
                        }
                        cell.regularPrice.attributedText = attributeString
                    } else {
                        cell.regularPrice.attributedText =
                        NSAttributedString(string: "$0.00",
                                           attributes: [.foregroundColor: UIColor.green,])
                    }
                }
                
                cell.usersOwned.attributedText = NSAttributedString(string: String(f2RItem.usersOwned),
                                                                    attributes: [.foregroundColor: UIColor.green,])
                
                cell.layer.borderColor = UIColor.black.cgColor
                cell.layer.borderWidth = 1
                cell.layer.cornerRadius = 5
                cell.clipsToBounds = true
                
                return cell
            } else {
                /// empty cell
                let cell : LoadingViewCell = tableView.dequeueReusableCell(withIdentifier: "loadingCellId", for: indexPath) as! LoadingViewCell
                cell.loadingActivityIndicator.startAnimating()
                return cell
            }
            
        } else {
            let cell : LoadingViewCell = tableView.dequeueReusableCell(withIdentifier: "loadingCellId", for: indexPath) as! LoadingViewCell
            cell.loadingActivityIndicator.startAnimating()
            return cell
        }
        
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let inSearchMode = inSearchMode(searchbarView)
        let itemView = inSearchMode ? self.filteredGames[indexPath.section] : self.displayData[indexPath.section]
        if let f2PItem = itemView as? F2PGameInfo {
            performSegue(withIdentifier: "OpenF2PDetail", sender: f2PItem)
        } else if let f2RItem = itemView as? F2RGameInfo {
            performSegue(withIdentifier: "OpenF2RDetail", sender: f2RItem )
        }
    }
    
    func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath) {
        if editingStyle == .delete {
            self.tableView.beginUpdates()
            
            let inSearchMode = inSearchMode(searchbarView)
            let itemView = inSearchMode ? self.filteredGames[indexPath.section] : self.displayData[indexPath.section]
            DispatchQueue.main.async {
                if let f2PItem = itemView as? F2PGameInfo {
                    self.setUpFetchedWishlistResultsController(uniqueID: f2PItem.uniqueId!)
                    if let wishlistItem = self.fetchedWishlistResultsController.fetchedObjects?.first {
                        self.dataController.viewContext.delete(wishlistItem)
                        try? self.dataController.viewContext.save()
                    }
                } else if let f2RItem = itemView as? F2RGameInfo {
                    self.setUpFetchedWishlistResultsController(uniqueID: f2RItem.uniqueId!)
                    if let wishlistItem = self.fetchedWishlistResultsController.fetchedObjects?.first {
                        self.dataController.viewContext.delete(wishlistItem)
                        try? self.dataController.viewContext.save()
                    }
                }
            }
            self.allGames.remove(at: indexPath.section)
            inSearchMode ? self.filteredGames.remove(at: indexPath.section) : self.displayData.remove(at: indexPath.section)
            self.tableView.deleteSections(NSIndexSet(index: indexPath.section) as IndexSet, with: .fade)
            
            self.tableView.endUpdates()
            
            if allGames.isEmpty {
                noPageView.isHidden = false
            } else {
                noPageView.isHidden = true
            }
        }
    }
    
    func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath) {
        let inSearchMode = inSearchMode(searchbarView)
        
        let lastItem = (inSearchMode ? self.filteredGames.count : self.displayData.count) - 1
        if indexPath.section == lastItem, !isLoading, !inSearchMode {
            //request more information
            loadMoreData()
        }
    }
    
    func loadMoreData() {
        if !self.isLoading {
            self.isLoading = true
            DispatchQueue.global().asyncAfter(deadline: .now() + .seconds(1)) {
                DispatchQueue.main.async {
                    let lastIndex = self.displayData.count - 1
                    var tempData: [AnyObject] = []
                    for i in 1 ..< 10 {
                        if lastIndex + i <= self.allGames.count - 1 {
                            let nextItem = self.allGames[lastIndex + i]
                            tempData.append(nextItem)
                        }
                    }
                    self.displayData.append(contentsOf: tempData)
                    self.tableView.reloadData()
                    self.isLoading = false
                }
                
            }
        }
    }
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "OpenF2RDetail" {
            let f2RGameDetailController = segue.destination as! F2RGameDetailsViewController
            let F2RGameInfo = sender as! F2RGameInfo
            if let imgData = F2RGameInfo.image {
                f2RGameDetailController.thumbnailImageData = imgData
            }
            f2RGameDetailController.uniqueID = F2RGameInfo.uniqueId
            f2RGameDetailController.gameId = Int(F2RGameInfo.gameId)
            f2RGameDetailController.dataController = self.dataController
        } else if segue.identifier == "OpenF2PDetail" {
            let f2PGameDetailController = segue.destination as! F2PGameDetailsViewController
            let F2PGameInfo = sender as! F2PGameInfo
            if let imgData = F2PGameInfo.image {
                f2PGameDetailController.thumbnailImageData = imgData
            }
            f2PGameDetailController.uniqueID = F2PGameInfo.uniqueId
            f2PGameDetailController.gameId = Int(F2PGameInfo.gameId)
            f2PGameDetailController.dataController = self.dataController
        }
    }
}

extension WishListViewController {
    public class func composing(@NSAttributedStringBuilder _ parts: () -> NSAttributedString) -> NSAttributedString {
        return parts()
    }
}

