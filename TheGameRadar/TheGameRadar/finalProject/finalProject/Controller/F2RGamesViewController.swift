//
//  F2RGamesViewController.swift
//  finalProject
//
//  Created by kai on 12/8/24.
//

import UIKit
import CoreData

class F2RGamesViewController: UIViewController, NSFetchedResultsControllerDelegate {
    
    @IBOutlet weak var noPageView: UIView!
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var activityIndicator: UIActivityIndicatorView!
    private let searchController = UISearchController(searchResultsController: nil)
    
    var dataController: DataController!
    var fetchedResultsController: NSFetchedResultsController<F2RGameInfo>!
    let cellSpacingHeight: CGFloat = CGFloat(5.0)
    var isLoading = false
    var allGames: [F2RGameInfo] = []
    var filteredGames: [F2RGameInfo] = []
    lazy var displayData: [F2RGameInfo]! = {
        return Array(allGames.prefix(10))
    }()
    
    fileprivate func setUpFetchedResultsController() {
        let fetchRequest: NSFetchRequest<F2RGameInfo> = F2RGameInfo.fetchRequest()
        let sortDescriptor = NSSortDescriptor(key: "publishedDate", ascending: false)
        fetchRequest.sortDescriptors = [sortDescriptor]
        
        fetchedResultsController = NSFetchedResultsController(fetchRequest: fetchRequest,
                                                              managedObjectContext: dataController.viewContext,
                                                              sectionNameKeyPath: nil,
                                                              cacheName: "F2RgameInfos")
        fetchedResultsController.delegate = self
        
        do {
            try fetchedResultsController.performFetch()
        } catch {
            fatalError("The fetch could not be performed: \(error.localizedDescription)")
        }
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        self.tableView.register(UINib.init(nibName: "F2RTableViewCell", bundle: .main), forCellReuseIdentifier: "F2RTableViewCell")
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
                execGetF2RGameInformation()
            } else {
                self.allGames+=savedGames
            }
            DispatchQueue.main.async {
                self.tableView.reloadData()
            }
        }
    }
    
    func execGetF2RGameInformation() {
        setProgressIndicator(activityIndicator: activityIndicator, true)
        GameTrackerClient.getF2RGames { result, error in
            self.setProgressIndicator(activityIndicator: self.activityIndicator, false)
            if error != nil {
                self.showFetchFailure(title: "Fetch Data failed", message: error?.localizedDescription ?? "")
            } else {
                if result != nil && result?.count ?? 0 > 0 {
                    self.noPageView.isHidden = true
                    for item in result! {
                        let f2RGameInfo = F2RGameInfo(context: self.dataController.viewContext)
                        f2RGameInfo.uniqueId = UUID().uuidString
                        f2RGameInfo.gameId = Int64(item.id)
                        f2RGameInfo.gameType = item.type
                        f2RGameInfo.platforms = item.platforms
                        f2RGameInfo.publishedDate = item.publishedDate
                        f2RGameInfo.title = item.title
                        f2RGameInfo.worth = item.worth
                        f2RGameInfo.usersOwned = Int64(item.users)
                        f2RGameInfo.thumbnail = URL(string: item.thumbnail)
                        if let imgURL = f2RGameInfo.thumbnail {
                            GameTrackerClient.getImageData(url: imgURL) { (data, error) in
                                if let data = data {
                                    f2RGameInfo.image = data
                                }
                            }
                        }
                        f2RGameInfo.fetchDetail = false
                        // fetch new value to screen
                        try? self.dataController.viewContext.save()
                        self.allGames.append(f2RGameInfo)
                        // append first 10 item to displayData array
                        if self.displayData.count < 10 {
                            self.displayData.append(f2RGameInfo)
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
        searchController.searchBar.placeholder = "Find Redeem Games"
        
        self.navigationItem.searchController = searchController
        self.definesPresentationContext = false
        self.navigationItem.hidesSearchBarWhenScrolling = false
        
    }
    
    @resultBuilder
    public class NSAttributedStringBuilder {
        public static func buildBlock(_ components: NSAttributedString...) -> NSAttributedString {
            let result = NSMutableAttributedString(string: "")
            
            return components.reduce(into: result) { (result, current) in result.append(current) }
        }
    }
    
}

extension F2RGamesViewController: UISearchResultsUpdating {
    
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

extension F2RGamesViewController: UITableViewDataSource, UITableViewDelegate {
    
    // MARK: - TableViewDelegate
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
            let cell : F2RTableViewCell = tableView.dequeueReusableCell(withIdentifier: "F2RTableViewCell", for: indexPath) as! F2RTableViewCell
            let F2RGame = inSearchMode ? self.filteredGames[indexPath.section] : self.displayData[indexPath.section]
            
            if let imgData = F2RGame.image {
                let loadedImage = UIImage(data: imgData)
                if let loadedImage = loadedImage {
                    cell.imageThumbnail.image = loadedImage
                }
            }
            cell.gameTitle.text = F2RGame.title
            cell.publishedDate.text = formatDatetime(formatterGet: "yyyy-MM-dd HH:mm:ss", formatterSet: "yyyy-MM-dd", formatterString: F2RGame.publishedDate!)
            
            if let regularPrice = F2RGame.worth {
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
            
            cell.usersOwned.attributedText = NSAttributedString(string: String(F2RGame.usersOwned),
                                                                attributes: [.foregroundColor: UIColor.green,])
            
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
        let F2RGame = inSearchMode ? self.filteredGames[indexPath.section] : self.displayData[indexPath.section]
        performSegue(withIdentifier: "OpenF2RDetail", sender: F2RGame)
    }
    
    func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath) {
        let inSearchMode = inSearchMode(searchController)
        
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
                    var tempData: [F2RGameInfo] = []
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
        if(segue.identifier == "OpenF2RDetail") {
            let f2RGameDetailController = segue.destination as! F2RGameDetailsViewController
            let F2RGameInfo = sender as! F2RGameInfo
            if let imgData = F2RGameInfo.image {
                f2RGameDetailController.thumbnailImageData = imgData
            }
            f2RGameDetailController.uniqueID = F2RGameInfo.uniqueId
            f2RGameDetailController.gameId = Int(F2RGameInfo.gameId)
            f2RGameDetailController.dataController = self.dataController
        }
    }
}

extension F2RGamesViewController {
    public class func composing(@NSAttributedStringBuilder _ parts: () -> NSAttributedString) -> NSAttributedString {
        return parts()
    }
}
