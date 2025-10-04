//
//  F2RGameDetailsViewController.swift
//  finalProject
//
//  Created by kai on 13/8/24.
//

import UIKit
import TagListView
import CoreData

class F2RGameDetailsViewController: UIViewController, UIScrollViewDelegate, NSFetchedResultsControllerDelegate {
    
    
    @IBOutlet weak var noPageView: UIView!
    @IBOutlet weak var headerView: GameDetailHeaderView!
    @IBOutlet weak var scrollView: UIScrollView!
    @IBOutlet weak var activityIndicator: UIActivityIndicatorView!
    @IBOutlet weak var instructionsLabel: UILabel!
    @IBOutlet weak var platformTagListView: TagListView!
    @IBOutlet weak var gameDescriptionLabel: UILabel!
    @IBOutlet weak var gameTitleLabel: UILabel!
    @IBOutlet weak var gameTypeLabel: UILabel!
    @IBOutlet weak var estTimeLabel: UILabel!
    @IBOutlet weak var usersOwned: UILabel!
    
    var actionButton: ActionButton!
    var dataController: DataController!
    var thumbnailImageData: Data!
    var uniqueID: String!
    var gameId: Int!
    var headerViewTopConstraint: NSLayoutConstraint?
    var gameDetail: F2RGameInfo?
    var platforms:[String] = []
    var fetchedResultsController:NSFetchedResultsController<F2RGameInfo>!
    var fetchedWishlistResultsController:NSFetchedResultsController<WishlistCollections>!
    var fetchedFavoritedResultsController:NSFetchedResultsController<FavoritedCollections>!
    
    fileprivate func setUpFetchedResultsController() {
        let fetchRequest:NSFetchRequest<F2RGameInfo> = F2RGameInfo.fetchRequest()
        fetchRequest.predicate = NSPredicate(format: "uniqueId = %@", "\(self.uniqueID ?? "nil")")
        let sortDescriptor = NSSortDescriptor(key: "publishedDate", ascending: false)
        fetchRequest.sortDescriptors = [sortDescriptor]
        
        fetchedResultsController = NSFetchedResultsController(fetchRequest: fetchRequest, managedObjectContext: dataController.viewContext, sectionNameKeyPath: nil, cacheName: "F2RGameDetail")
        fetchedResultsController.delegate = self
        do {
            try fetchedResultsController.performFetch()
        } catch {
            fatalError("The fetch could not be performed: \(error.localizedDescription)")
        }
    }
    
    fileprivate func setUpFetchedWishlistResultsController() {
        let fetchRequest:NSFetchRequest<WishlistCollections> = WishlistCollections.fetchRequest()
        fetchRequest.predicate = NSPredicate(format: "uniqueId = %@", "\(self.uniqueID ?? "nil")")
        let sortDescriptor = NSSortDescriptor(key: "createdAt", ascending: false)
        fetchRequest.sortDescriptors = [sortDescriptor]
        
        fetchedWishlistResultsController = NSFetchedResultsController(fetchRequest: fetchRequest, managedObjectContext: dataController.viewContext, sectionNameKeyPath: nil, cacheName: "wishlistInfo")
        fetchedWishlistResultsController.delegate = self
        do {
            try fetchedWishlistResultsController.performFetch()
        } catch {
            fatalError("The fetch could not be performed: \(error.localizedDescription)")
        }
    }
    
    fileprivate func setUpFetchedFavoritedResultsController() {
        let fetchRequest:NSFetchRequest<FavoritedCollections> = FavoritedCollections.fetchRequest()
        fetchRequest.predicate = NSPredicate(format: "uniqueId = %@", "\(self.uniqueID ?? "nil")")
        let sortDescriptor = NSSortDescriptor(key: "createdAt", ascending: false)
        fetchRequest.sortDescriptors = [sortDescriptor]
        
        fetchedFavoritedResultsController = NSFetchedResultsController(fetchRequest: fetchRequest, managedObjectContext: dataController.viewContext, sectionNameKeyPath: nil, cacheName: "favoritedInfo")
        fetchedFavoritedResultsController.delegate = self
        do {
            try fetchedFavoritedResultsController.performFetch()
        } catch {
            fatalError("The fetch could not be performed: \(error.localizedDescription)")
        }
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        setUpFetchedResultsController()
        setUpFetchedWishlistResultsController()
        setUpFetchedFavoritedResultsController()
        if(gameDetail == nil) {
            setupGameDetailData()
            handleFloatingButton()
        }
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setUpFetchedResultsController()
        setUpFetchedWishlistResultsController()
        setUpFetchedFavoritedResultsController()
        
        initialScrollView()
        initialHeader()


    }
    
    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        fetchedResultsController = nil
        fetchedWishlistResultsController = nil
        fetchedFavoritedResultsController = nil
    }
    
    // MARK: setting ScrollView
    func initialScrollView() {
        scrollView.delegate = self
        scrollView.isDirectionalLockEnabled = true
        scrollView.backgroundColor = .white
        scrollView.layer.cornerRadius = 20
        scrollView.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
        scrollView.clipsToBounds = true
        
    }
    
    func initialHeader() {
        headerView.setThumbnailImage(thumbnailImageData)
        style()
        layout()
        
        // MARK: HeaderView action
        headerView.onGetGameClicked = {
            if self.verifyUrl(url: self.gameDetail?.giveawayUrl) {
                UIApplication.shared.open((self.gameDetail?.giveawayUrl)!, options: [:], completionHandler: nil)
            } else {
                self.showFetchFailure(title: "Open URL Failed", message: "Can't open this URL")
            }
        }
        
        headerView.onBackClicked = {
            self.dismiss(animated: true, completion: nil)
        }
    }
    
    // MARK: init floating button
    func handleFloatingButton() {

        var wishlistImage = UIImage(named: "bookmark_inactive.png")!
        var wishlistButton = ActionButtonItem(title: "Add to wishlist", image: wishlistImage)
        var favoritedImage = UIImage(named: "heart_inactive.png")!
        var favoritedButton = ActionButtonItem(title: "Add to favorites", image: wishlistImage)
        
        if let fetchedWishlistItem = fetchedWishlistResultsController.fetchedObjects?.first {
            wishlistImage = UIImage(named: "bookmark_active.png")!
            wishlistButton = ActionButtonItem(title: "Already on wishlist", image: wishlistImage)
            wishlistButton.action = { item in
                item.changeState(changedText: "Add to wishlist", changedImage: UIImage(named: "bookmark_inactive.png")!)
                /// Remove item from wishlist collections coredata
                DispatchQueue.main.async {
                    self.dataController.viewContext.delete(fetchedWishlistItem)
                    try? self.dataController.viewContext.save()
                }
            }
        } else {
            wishlistImage = UIImage(named: "bookmark_inactive.png")!
            wishlistButton = ActionButtonItem(title: "Add to wishlist", image: wishlistImage)
            wishlistButton.action = { item in
                item.changeState(changedText: "Already on wishlist", changedImage: UIImage(named: "bookmark_active.png")!)
                /// Add item to wishlist collections coredata
                let wishListItem = WishlistCollections(context: self.dataController.viewContext)
                wishListItem.uniqueId = self.uniqueID
                wishListItem.createdAt = Date.now
                wishListItem.gameCategory = false
                DispatchQueue.main.async {
                    try? self.dataController.viewContext.save()
                }
                
            }
        }
        
        if let fetchedFavoritedItem = fetchedFavoritedResultsController.fetchedObjects?.first {
            favoritedImage = UIImage(named: "heart_active.png")!
            favoritedButton = ActionButtonItem(title: "Already on favorites", image: favoritedImage)
            favoritedButton.action = { item in
                item.changeState(changedText: "Add to wishlist", changedImage: UIImage(named: "heart_inactive.png")!)
                /// Remove item from favorited collections coredata
                DispatchQueue.main.async {
                    self.dataController.viewContext.delete(fetchedFavoritedItem)
                    try? self.dataController.viewContext.save()
                }
            }
        } else {
            favoritedImage = UIImage(named: "heart_inactive.png")!
            favoritedButton = ActionButtonItem(title: "Add to favorites", image: favoritedImage)
            favoritedButton.action = { item in
                item.changeState(changedText: "Already on favorites", changedImage: UIImage(named: "heart_active.png")!)
                /// Add item to favorited collections coredata
                let favoriteItem = FavoritedCollections(context: self.dataController.viewContext)
                favoriteItem.uniqueId = self.uniqueID
                favoriteItem.createdAt = Date.now
                favoriteItem.gameCategory = false
                DispatchQueue.main.async {
                    try? self.dataController.viewContext.save()
                }
            }
        }
        actionButton = ActionButton(attachedToView: self.view, items: [favoritedButton, wishlistButton])
        actionButton.action = { button in button.toggleMenu() }
        actionButton.setTitle("+", forState: UIControl.State())
        actionButton.backgroundColor = UIColor.orange
    }
    
    func setupGameDetailData() {
        if let fetchedGameDetail = fetchedResultsController.fetchedObjects?.first {
            gameDetail = fetchedGameDetail
            if fetchedGameDetail.fetchDetail {
                DispatchQueue.main.async {
                    self.noPageView.isHidden = true
                    self.displayTextInfo()
                    self.displayAllTag()
                }
            } else {
                execGetF2RGameDetailInformation()
            }
        } else {
            noPageView.isHidden = false
        }
    }
    
    func execGetF2RGameDetailInformation() {
        noPageView.isHidden = false
        setProgressIndicator(activityIndicator: activityIndicator, true)
        GameTrackerClient.getF2RGamesDetail(gameId: gameId) { (result, error) in
            self.setProgressIndicator(activityIndicator: self.activityIndicator, false)
            if error != nil {
                self.showFetchFailure(title: "Fetch Data failed", message: error?.localizedDescription ?? "")
            } else {
                if result != nil {
                    self.noPageView.isHidden = true
                    // Save gameDetail Info
                    self.gameDetail?.gameDescription = result?.description
                    self.gameDetail?.giveawayUrl = URL(string: result?.openGiveawayUrl ?? "")
                    self.gameDetail?.gameInstructions = result?.instructions
                    self.gameDetail?.endDate = result?.endDate
                    self.gameDetail?.fetchDetail = true
                    
                    DispatchQueue.main.async {
                        try? self.dataController.viewContext.save()
                        self.displayTextInfo()
                        self.displayAllTag()
                    }
                    
                }
            }
        }
    }
    
    func displayTextInfo() {
        gameTitleLabel.text = gameDetail?.title
        gameDescriptionLabel.text = gameDetail?.gameDescription
        instructionsLabel.text = gameDetail?.gameInstructions
        usersOwned.text = "\(gameDetail?.usersOwned ?? 0)"
        gameTypeLabel.text = gameDetail?.gameType
        if let releaseDate = gameDetail?.endDate {
            if !releaseDate.isEmpty && releaseDate != "N/A" {
                estTimeLabel.text = checkTimeLeft(startDateString: (gameDetail?.publishedDate)!, endDateString: releaseDate)
            } else {
                estTimeLabel.text = checkTimeLeft(startDateString: (gameDetail?.publishedDate)!, endDateString: nil)
            }
        }
        
        
    }
    
    func displayAllTag() {
        // platforms tag
        platforms = gameDetail?.platforms?.components(separatedBy: ", ") ?? []
        for item in platforms {
            platformTagListView.addTag(item)
        }
    }
    
    // MARK: ScrollView Delegate
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        // Lock horizontal scrolling
        if scrollView.contentOffset.x > 0 || scrollView.contentOffset.x < 0  {
            scrollView.contentOffset.x = 0
        }
        
        let y = scrollView.contentOffset.y
        let shouldSnap = y > 30
        let thumbnailHeight = headerView.thumbnail.frame.height
        let getGameButtonHeight =  headerView.getGameButton.frame.height + 16
        
        UIViewPropertyAnimator.runningPropertyAnimator(withDuration: 0.3, delay: 0, animations: {
            self.headerViewTopConstraint?.constant = shouldSnap ? -thumbnailHeight + getGameButtonHeight : 0
            self.view.layoutIfNeeded()
        })
    }
    
    func style() {
        headerView.translatesAutoresizingMaskIntoConstraints = false
    }
    
    func layout() {
        headerViewTopConstraint = headerView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor)
        
        NSLayoutConstraint.activate([
            headerViewTopConstraint!,
            headerView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            headerView.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])
    }
}
