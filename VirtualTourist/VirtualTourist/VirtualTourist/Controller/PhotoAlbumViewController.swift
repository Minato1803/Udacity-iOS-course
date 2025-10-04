//
//  PhotoAlbumViewController.swift
//  VirtualTourist
//
//  Created by kai on 17/7/24.
//

import MapKit
import CoreData
import UIKit

class PhotoAlbumViewController: UIViewController, MKMapViewDelegate, UICollectionViewDelegateFlowLayout, NSFetchedResultsControllerDelegate {
    
    @IBOutlet weak var flowLayout: UICollectionViewFlowLayout!
    @IBOutlet weak var collectionView: UICollectionView!
    @IBOutlet weak var backButton: UIBarButtonItem!
    @IBOutlet weak var mapView: MKMapView!
    @IBOutlet weak var newCollectionButton: UIBarButtonItem!
    @IBOutlet weak var activityIndicator: UIActivityIndicatorView!
    @IBOutlet weak var noImagesLabel: UILabel!
    
    var dataController: DataController!
    var fetchedPhotosController: NSFetchedResultsController<Photo>!
    var pin: Pin!
    var currPage: Int = 0
    lazy var allPhotos: [Photo]! = {
        return pin.photos!.allObjects as! [Photo]
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        
        initializeCollectionView()
        initializeMapView()
        if(pin.photos?.count == 0) {
            execGetPhotosCollection()
        }
    }
    
    func initializeCollectionView() {
        collectionView.delegate = self
        collectionView.dataSource = self
        
        // Initialize collection view attributes
        let space:CGFloat = 2.0
        let dimension = (view.frame.size.width - (2*space)) / 2.0
        flowLayout.minimumInteritemSpacing = space
        flowLayout.minimumLineSpacing = space
        flowLayout.itemSize = CGSize(width: dimension, height: dimension)
        
        fetchCollectionData()
    }
    
    func fetchCollectionData() {
        allPhotos = pin.photos!.allObjects as? [Photo]
        collectionView!.reloadData()
        noImagesLabel.isHidden = !allPhotos.isEmpty
    }

    func initializeMapView() {
        mapView.delegate = self
        
        let annotation = MKPointAnnotation()
        let cordinate = CLLocationCoordinate2D(latitude: pin.latitude, longitude: pin.longitude)
        annotation.coordinate = cordinate
        mapView.addAnnotation(annotation)
        
        let rectangleSide = 1000.0
        let coordinateRegion = MKCoordinateRegion.init( center: cordinate, latitudinalMeters: CLLocationDistance(exactly: rectangleSide)!, longitudinalMeters: CLLocationDistance(exactly: rectangleSide)!)
        mapView.setRegion(mapView.regionThatFits(coordinateRegion), animated: true)
    }
    
    @IBAction func getNewCollection(_ sender: Any) {
        // Remove the old photos before downloading the new photos
        for item in allPhotos {
            dataController.viewContext.delete(item)
        }
        try? dataController.viewContext.save()
        fetchCollectionData()
        
        execGetPhotosCollection()
    }
    
    @IBAction func onBackPress(_ sender: Any) {
        dismiss(animated: true, completion: nil)
    }
    
    
    func execGetPhotosCollection() {
        setProgressIndicator(true)
        self.noImagesLabel.isHidden = true
        self.currPage += 1
        
        VirtualTouristClient.getPhotosSearch(requestParams: GetPhotosSearchRequest(lat: pin.latitude, lon: pin.longitude, page: self.currPage), completion: handleGetPhotosCollectionResponse(response:error:))
    }
    
    func handleGetPhotosCollectionResponse(response: PhotosListInfomation?, error: Error?) {
        setProgressIndicator(false)
        if error != nil {
            self.showFetchFailure(title: "Fetch Photos Collection Failed", message: error?.localizedDescription ?? "")
        } else {
            
            if response != nil {
                pin.photos = []
                if response!.photo?.count ?? 0 > 0 {
                    self.setProgressIndicator(false)
                    
                    for item in response!.photo! {
                        // get image url
                        setProgressIndicator(true)
                        VirtualTouristClient.getPhotoSizeDetail(requestParams: GetPhotoSizesRequest(photoId: item.id), sizeLabel: "Large Square") { (response, error) in
                            self.setProgressIndicator(false)
                            if let response = response {
                                self.noImagesLabel.isHidden = true
                                let photoItem = Photo(context: self.dataController.viewContext)
                                photoItem.id = item.id
                                photoItem.url = URL(string: response.source)
                                if let imageUrl = photoItem.url {
                                    //get Image from iamge's url
                                    VirtualTouristClient.getImageData(url: imageUrl) { (data, error) in
                                        if let data = data {
                                            photoItem.image = data
                                        }
                                    }
                                }
                                self.pin.addToPhotos(photoItem)
                                
                                // fetch new value to screen
                                try? self.dataController.viewContext.save()
                                self.fetchCollectionData()
                            }
                        }
                    }
                } else {
                    self.noImagesLabel.isHidden = false
                }
            } else {
                self.showFetchFailure(title: "Fetch Photos Collection Failed", message: "Unable to get photos collection result")
            }
            
        }
    }
    
    func mapView(_ mapView: MKMapView, viewFor annotation: MKAnnotation) -> MKAnnotationView? {
        
        let reuseId = "pin"
        var pinView = if #available(iOS 16, *) {
            mapView.dequeueReusableAnnotationView(withIdentifier: reuseId) as? MKMarkerAnnotationView
        } else {
            mapView.dequeueReusableAnnotationView(withIdentifier: reuseId) as? MKPinAnnotationView
        }
        
        if pinView == nil {
            pinView = if #available(iOS 16, *) {
                MKMarkerAnnotationView(annotation: annotation, reuseIdentifier: reuseId)
            } else {
                MKPinAnnotationView(annotation: annotation, reuseIdentifier: reuseId)
            }
            pinView!.canShowCallout = true
            pinView!.tintColor = .red
            pinView!.rightCalloutAccessoryView = UIButton(type: .detailDisclosure)
        } else {
            pinView!.annotation = annotation
        }
        
        return pinView
    }
    
    func setProgressIndicator(_ isShowProgress: Bool) {
        if isShowProgress {
            activityIndicator.startAnimating()
        } else {
            activityIndicator.stopAnimating()
        }
        backButton.isEnabled = !isShowProgress
        newCollectionButton.isEnabled = !isShowProgress
    }
}

extension PhotoAlbumViewController: UICollectionViewDelegate, UICollectionViewDataSource {
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return allPhotos.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "PhotoCollectionViewCell", for: indexPath) as! PhotoAlbumViewCell
        let photo = allPhotos[(indexPath as NSIndexPath).row]
        
        if let imgData = photo.image  {
            let loadedImage = UIImage(data: imgData)
            if let loadedImage = loadedImage {
                cell.PhotoAlbumViewCell.image = loadedImage
            }
        }
        
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath:IndexPath) {
        let photo = allPhotos[(indexPath as NSIndexPath).row]
        dataController.viewContext.delete(photo)
        
        try? dataController.viewContext.save()
        fetchCollectionData()
    }
}
