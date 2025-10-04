//
//  F2PGameDetailsViewController.swift
//  finalProject
//
//  Created by kai on 12/8/24.
//

import UIKit
import TagListView
import ImageSlideshow
import CoreData

class F2PGameDetailsViewController: UIViewController, UIScrollViewDelegate, NSFetchedResultsControllerDelegate {
    
    var dataController: DataController!
    var thumbnailImageData: Data!
    var uniqueID: String!
    var gameId: Int!
    var headerViewTopConstraint: NSLayoutConstraint?
    var gameDetail: F2PGameInfo?
    var genres:[String] = []
    var platforms:[String] = []
    lazy var allImages: [ScreenShots] = {
        return gameDetail?.screenshots!.allObjects as! [ScreenShots]
    }()
    
    @IBOutlet weak var noPageView: UIView!
    @IBOutlet weak var rootStackView: UIStackView!
    @IBOutlet weak var storageLabel: UILabel!
    @IBOutlet weak var graphicsLabel: UILabel!
    @IBOutlet weak var memoryLabel: UILabel!
    @IBOutlet weak var processorLabel: UILabel!
    @IBOutlet weak var OSLabel: UILabel!
    @IBOutlet weak var imagesSlideshow: ImageSlideshow!
    @IBOutlet weak var genresTagListView: TagListView!
    @IBOutlet weak var platformsTagListView: TagListView!
    @IBOutlet weak var gameDescriptionLabel: UILabel!
    @IBOutlet weak var dateLabel: UILabel!
    @IBOutlet weak var publisherLabel: UILabel!
    @IBOutlet weak var developerLabel: UILabel!
    @IBOutlet weak var gameTitleLabel: UILabel!
    @IBOutlet weak var activityIndicator: UIActivityIndicatorView!
    @IBOutlet weak var headerView: GameDetailHeaderView!
    @IBOutlet weak var scrollView: UIScrollView!
    
    var actionButton: ActionButton!
    var fetchedResultsController:NSFetchedResultsController<F2PGameInfo>!
    var fetchedWishlistResultsController:NSFetchedResultsController<WishlistCollections>!
    var fetchedFavoritedResultsController:NSFetchedResultsController<FavoritedCollections>!
    
    fileprivate func setUpFetchedResultsController() {
        let fetchRequest:NSFetchRequest<F2PGameInfo> = F2PGameInfo.fetchRequest()
        fetchRequest.predicate = NSPredicate(format: "uniqueId = %@", "\(self.uniqueID ?? "nil")")
        let sortDescriptor = NSSortDescriptor(key: "releaseDate", ascending: false)
        fetchRequest.sortDescriptors = [sortDescriptor]
        
        fetchedResultsController = NSFetchedResultsController(fetchRequest: fetchRequest, managedObjectContext: dataController.viewContext, sectionNameKeyPath: nil, cacheName: "gameDetail")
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
    
    // MARK: init headerbanner
    func initialHeader() {
        headerView.setThumbnailImage(thumbnailImageData)
        style()
        layout()
        
        headerView.onGetGameClicked = {
            if self.verifyUrl(url: self.gameDetail?.gameUrl) {
                UIApplication.shared.open((self.gameDetail?.gameUrl)!, options: [:], completionHandler: nil)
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
                wishListItem.gameCategory = true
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
                favoriteItem.gameCategory = true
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
                noPageView.isHidden = true
                self.displayTextInfo()
                self.displayAllTag()
                self.displayImageSlides()
            } else {
                execGetF2PGameDetailInformation()
            }
        } else {
            noPageView.isHidden = false
        }
    }
    
    func execGetF2PGameDetailInformation() {
        noPageView.isHidden = false
        setProgressIndicator(activityIndicator: activityIndicator, true)
        GameTrackerClient.getF2PGamesDetail(gameId: gameId) { (result, error) in
            self.setProgressIndicator(activityIndicator: self.activityIndicator, false)
            if error != nil {
                self.showFetchFailure(title: "Fetch Data failed", message: error?.localizedDescription ?? "")
            } else {
                if result != nil {
                    self.noPageView.isHidden = true
                    // Save gameDetail Info
                    self.gameDetail?.gameDescription = result?.description
                    self.gameDetail?.gameUrl = URL(string: result?.gameUrl ?? "")
                    self.gameDetail?.publisher = result?.publisher
                    self.gameDetail?.developer = result?.developer
                    self.gameDetail?.requireOs = result?.minimumSystemRequirements.os
                    self.gameDetail?.requireProvessor = result?.minimumSystemRequirements.processor
                    self.gameDetail?.requireMemory = result?.minimumSystemRequirements.memory
                    self.gameDetail?.requireGraphics = result?.minimumSystemRequirements.graphics
                    self.gameDetail?.requireStorage = result?.minimumSystemRequirements.storage
                    self.gameDetail?.fetchDetail = true
                    
                    DispatchQueue.main.async {
                        try? self.dataController.viewContext.save()
                        self.displayTextInfo()
                        self.displayAllTag()
                    }
                    
                    // Save Screen shots
                    self.gameDetail?.screenshots = []
                    if(result?.screenshots.count ?? 0 > 0) {
                        self.setProgressIndicator(activityIndicator: self.activityIndicator, false)
                        for item in  result!.screenshots {
                            let screenShotItem = ScreenShots(context: self.dataController.viewContext)
                            screenShotItem.id = Int64(item.id)
                            screenShotItem.imageUrl = URL(string: item.image)
                            if let imageUrl = screenShotItem.imageUrl {
                                GameTrackerClient.getImageData(url: imageUrl) { (data, error) in
                                    if let data = data {
                                        screenShotItem.image = data
                                        DispatchQueue.main.async {
                                            self.gameDetail?.addToScreenshots(screenShotItem)
                                            try? self.dataController.viewContext.save()
                                            self.displayImageSlides()
                                        }
                                    }
                                }
                            }
                            
                            
                        }
                        
                    }
                }
            }
        }
    }
    
    func displayTextInfo() {
        gameTitleLabel.text = gameDetail?.title
        developerLabel.text = gameDetail?.developer
        publisherLabel.text = gameDetail?.publisher
        dateLabel.text = gameDetail?.releaseDate
        gameDescriptionLabel.text = gameDetail?.gameDescription
        
        OSLabel.text = gameDetail?.requireOs
        processorLabel.text = gameDetail?.requireProvessor
        memoryLabel.text = gameDetail?.requireMemory
        graphicsLabel.text = gameDetail?.requireGraphics
        storageLabel.text = gameDetail?.requireStorage
    }
    
    func displayAllTag() {
        // platforms tag
        platforms = gameDetail?.platform?.components(separatedBy: ", ") ?? []
        for item in platforms {
            platformsTagListView.addTag(item)
        }
        
        genres = gameDetail?.genre?.components(separatedBy: ", ") ?? []
        for item in genres {
            genresTagListView.addTag(item)
        }
    }
    
    func displayImageSlides() {
        allImages = gameDetail?.screenshots?.allObjects as! [ScreenShots]
        var localSource: [ImageSource] = []
        for item in allImages {
            if let imgData = item.image {
                let loadedImage = ImageSource(image: UIImage(data: imgData)!)
                localSource.append(loadedImage)
            }
            
        }
        imagesSlideshow.slideshowInterval = 5.0
        imagesSlideshow.pageIndicatorPosition = .init(horizontal: .center, vertical: .under)
        imagesSlideshow.contentScaleMode = UIViewContentMode.scaleAspectFit
        let pageIndicator = UIPageControl()
        pageIndicator.currentPageIndicatorTintColor = .black
        pageIndicator.pageIndicatorTintColor = .lightGray
        imagesSlideshow.pageIndicator = pageIndicator
        imagesSlideshow.activityIndicator = DefaultActivityIndicator()
        
        imagesSlideshow.setImageInputs(localSource)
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
