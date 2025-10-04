//
//  F2PGamesViewController.swift
//  finalProject
//
//  Created by kai on 12/8/24.
//

import UIKit
import CoreData
import TagListView

class F2PGamesViewController: UIViewController, NSFetchedResultsControllerDelegate {
    
    @IBOutlet weak var noPageView: UIView!
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var activityIndicator: UIActivityIndicatorView!
    private let searchController = UISearchController(searchResultsController: nil)
    
    var dataController: DataController!
    var fetchedResultsController: NSFetchedResultsController<F2PGameInfo>!
    var allGames: [F2PGameInfo] = []
    var filteredGames: [F2PGameInfo] = []
    lazy var displayData: [F2PGameInfo]! = {
        return Array(allGames.prefix(10))
    }()
    
    let cellSpacingHeight: CGFloat = CGFloat(5.0)
    var isLoading = false
    
    fileprivate func setUpFetchedResultsController() {
        let fetchRequest: NSFetchRequest<F2PGameInfo> = F2PGameInfo.fetchRequest()
        let sortDescriptor = NSSortDescriptor(key: "releaseDate", ascending: false)
        fetchRequest.sortDescriptors = [sortDescriptor]
        
        fetchedResultsController = NSFetchedResultsController(fetchRequest: fetchRequest,
                                                              managedObjectContext: dataController.viewContext,
                                                              sectionNameKeyPath: nil,
                                                              cacheName: "gameInfos")
        fetchedResultsController.delegate = self
        
        do {
            try fetchedResultsController.performFetch()
        } catch {
            fatalError("The fetch could not be performed: \(error.localizedDescription)")
        }
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        self.tableView.register(UINib.init(nibName: "F2PTableViewCell", bundle: .main), forCellReuseIdentifier: "F2PTableViewCell")
        self.tableView.register(UINib.init(nibName: "LoadingViewCell", bundle: .main), forCellReuseIdentifier: "loadingCellId")
        
        setUpFetchedResultsController()
        if(allGames.count == 0) {
            initializeAllGames()
        }
        tableView.reloadData()
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        let delegate = UIApplication.shared.delegate as! AppDelegate
        dataController = delegate.dataController
        
        setupSearchController()
        setUpFetchedResultsController()
    }
    
    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        fetchedResultsController = nil
    }
    
    func initializeAllGames() {
        tableView.delegate = self
        tableView.dataSource = self
        tableView.sectionHeaderTopPadding = 0
        
        if let savedGames = fetchedResultsController.fetchedObjects {
            if(savedGames.isEmpty) {
                noPageView.isHidden = false
                execGetF2PGameInformation()
            } else {
                self.allGames+=savedGames
            }
            DispatchQueue.main.async {
                self.tableView.reloadData()
            }
        }
    }
    
    func execGetF2PGameInformation() {
        setProgressIndicator(activityIndicator: activityIndicator, true)
        GameTrackerClient.getF2PGames { result, error in
            self.setProgressIndicator(activityIndicator: self.activityIndicator, false)
            if error != nil {
                self.showFetchFailure(title: "Fetch Data failed", message: error?.localizedDescription ?? "")
            } else {
                if result != nil && result?.count ?? 0 > 0 {
                    self.noPageView.isHidden = true
                    for item in result! {
                        let f2PGameInfo = F2PGameInfo(context: self.dataController.viewContext)
                        f2PGameInfo.uniqueId = UUID().uuidString
                        f2PGameInfo.gameId = item.id
                        f2PGameInfo.genre = item.genre
                        f2PGameInfo.platform = item.platform
                        f2PGameInfo.releaseDate = item.releaseDate
                        f2PGameInfo.title = item.title
                        f2PGameInfo.thumbnail = URL(string: item.thumbnail)
                        if let imgURL = f2PGameInfo.thumbnail {
                            GameTrackerClient.getImageData(url: imgURL) { (data, error) in
                                if let data = data {
                                    f2PGameInfo.image = data
                                }
                            }
                        }
                        f2PGameInfo.fetchDetail = false
                        /// Fetch new value to screen
                        try? self.dataController.viewContext.save()
                        self.allGames.append(f2PGameInfo)
                        /// Append first 10 item to displayData array
                        if self.displayData.count < 10 {
                            self.displayData.append(f2PGameInfo)
                        }
                        DispatchQueue.main.async {
                            self.tableView.reloadData()
                        }
                    }
                } else {
                    self.noPageView.isHidden = false
                }
            }
        }
    }
    
    func setupSearchController() {
        searchController.searchResultsUpdater = self
        searchController.obscuresBackgroundDuringPresentation = false
        searchController.hidesNavigationBarDuringPresentation = false
        searchController.searchBar.placeholder = "Find Free Games"
        
        self.navigationItem.searchController = searchController
        self.definesPresentationContext = false
        self.navigationItem.hidesSearchBarWhenScrolling = false
    }
}

// MARK: - Setup UISearchController

extension F2PGamesViewController: UISearchResultsUpdating {
    
    func updateSearchResults(for searchController: UISearchController) {
        updateSearchController(searchController.searchBar.text)
    }
    
    func inSearchMode(_ searchController: UISearchController) -> Bool {
        let isActive = searchController.isActive
        let searchText = searchController.searchBar.text ?? ""
        
        return isActive && !searchText.isEmpty
    }
    
    func updateSearchController(_ searchBarText: String?) {
        self.filteredGames = self.allGames
        
        if let searchText = searchBarText?.lowercased() {
            guard !searchText.isEmpty else {
                DispatchQueue.main.async {
                    self.tableView.reloadData()
                }
                return
            }
            
            self.filteredGames = self.filteredGames.filter({
                $0.title!.lowercased().contains(searchText)
            })
        }
        
        DispatchQueue.main.async {
            if self.filteredGames.isEmpty {
                self.noPageView.isHidden = false
            } else {
                self.noPageView.isHidden = true
            }
            self.tableView.reloadData()
        }
    }
}

// MARK: - TableViewDelegate

extension F2PGamesViewController: UITableViewDataSource, UITableViewDelegate {
    
    func numberOfSections(in tableView: UITableView) -> Int {
        let inSearchMode = inSearchMode(searchController)
        if inSearchMode  {
            return self.filteredGames.count
        } else {
            return self.displayData.isEmpty ? 0 : self.displayData.count + 1
        }
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        let inSearchMode = inSearchMode(searchController)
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
        let inSearchMode = inSearchMode(searchController)
        let sectionCount = inSearchMode ? self.filteredGames.count : self.displayData.count
        
        if indexPath.section != sectionCount {
            let cell : F2PTableViewCell = tableView.dequeueReusableCell(withIdentifier: "F2PTableViewCell", for: indexPath) as! F2PTableViewCell
            let F2PGame = inSearchMode ? self.filteredGames[indexPath.section] : self.displayData[indexPath.section]
            
            if let imgData = F2PGame.image {
                let loadedImage = UIImage(data: imgData)
                if let loadedImage = loadedImage {
                    cell.gameThumbnail.image = loadedImage
                }
            }
            cell.gameTitle.text = F2PGame.title
            cell.releaseDate.text = F2PGame.releaseDate
            
            cell.layer.borderColor = UIColor.black.cgColor
            cell.layer.borderWidth = 1
            cell.layer.cornerRadius = 5
            cell.clipsToBounds = true
            
            return cell
        } else {
            let cell : LoadingViewCell = tableView.dequeueReusableCell(withIdentifier: "loadingCellId", for: indexPath) as! LoadingViewCell
            cell.loadingActivityIndicator.startAnimating()
            return cell
        }
        
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let inSearchMode = inSearchMode(searchController)
        let F2PGame = inSearchMode ? self.filteredGames[indexPath.section] : self.displayData[indexPath.section]
        performSegue(withIdentifier: "OpenF2PDetail", sender: F2PGame)
    }
    
    func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath) {
        let inSearchMode = inSearchMode(searchController)
        
        let lastItem = (inSearchMode ? self.filteredGames.count : self.displayData.count) - 1
        if indexPath.section == lastItem, !isLoading, !inSearchMode {
            /// Request more information
            loadMoreData()
        }
    }
    
    func loadMoreData() {
        if !self.isLoading {
            self.isLoading = true
            DispatchQueue.global().asyncAfter(deadline: .now() + .seconds(1)) {
                DispatchQueue.main.async {
                    let lastIndex = self.displayData.count - 1
                    var tempData: [F2PGameInfo] = []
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
        if(segue.identifier == "OpenF2PDetail") {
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
