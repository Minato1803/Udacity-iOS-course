//
//  TravelLocationsMapViewController.swift
//  VirtualTourist
//
//  Created by kai on 9/7/24.
//

import UIKit
import MapKit
import CoreData

class TravelLocationsMapViewController: UIViewController, MKMapViewDelegate, NSFetchedResultsControllerDelegate, UIGestureRecognizerDelegate {

    @IBOutlet weak var mapView: MKMapView!
    
    var dataController:DataController!
    var fetchedResultsController:NSFetchedResultsController<Pin>!
    var annotations: [Int:Pin] = [:]
    
    fileprivate func setUpFetchedResultsController() {
        let fetchRequest:NSFetchRequest<Pin> = Pin.fetchRequest()
        let sortDescriptor = NSSortDescriptor(key: "latitude", ascending: false)
        fetchRequest.sortDescriptors = [sortDescriptor]
        
        fetchedResultsController = NSFetchedResultsController(fetchRequest: fetchRequest, managedObjectContext: dataController.viewContext, sectionNameKeyPath: nil, cacheName: "pins")
        fetchedResultsController.delegate = self
        
        do {
            try fetchedResultsController.performFetch()
        } catch {
            fatalError("The fetch could not be performed: \(error.localizedDescription)")
        }
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        setUpFetchedResultsController()
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        mapView.delegate = self
        self.navigationController?.setNavigationBarHidden(true, animated: true)

        setUpFetchedResultsController()
        initializeGestureRecognizer()
        initializeAllPins()
    }
    
    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        self.navigationController?.setNavigationBarHidden(false, animated: true)
        fetchedResultsController = nil
    }
    
    func initializeGestureRecognizer(){
        let tapGesture = UILongPressGestureRecognizer(target: self, action: #selector(onTapGesture))
        tapGesture.delegate = self
        
        mapView.addGestureRecognizer(tapGesture)
    }
    
    @objc func onTapGesture(gestureRecognizer: UILongPressGestureRecognizer) {
        if gestureRecognizer.state == .began {
            let location = gestureRecognizer.location(in: mapView)
            let coordinate = mapView.convert(location, toCoordinateFrom: mapView)
            let pin = savePin(coordinate: coordinate)
            
            let annotation = MKPointAnnotation()
            annotation.coordinate = coordinate
            annotations[annotation.hash] = pin
            
            mapView.addAnnotation(annotation)
            mapView.selectAnnotation(annotation, animated: true)
            gestureRecognizer.state = .ended
        }
    }
    
    func savePin(coordinate: CLLocationCoordinate2D) -> Pin {
        let pin = Pin(context: dataController.viewContext)
        pin.latitude = coordinate.latitude
        pin.longitude = coordinate.longitude
        
        do {
          try dataController.viewContext.save()
        } catch {
            print(error.localizedDescription)
        }
        
        return pin
    }

    func initializeAllPins() {
        if let locations = fetchedResultsController.fetchedObjects {
            var pointAnnotations = [MKPointAnnotation]()
                    
            for item in locations {
                let lat = CLLocationDegrees(item.latitude)
                let long = CLLocationDegrees(item.longitude)
                let coordinate = CLLocationCoordinate2D(latitude: lat, longitude: long)
                
                let annotation = MKPointAnnotation()
                annotation.coordinate = coordinate
                pointAnnotations.append(annotation)
                annotations[annotation.hash] = item
            }

            mapView.addAnnotations(pointAnnotations)
        }
    }
    
    // MARK: - MKMapViewDelegate
    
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
        }
        else {
            pinView!.annotation = annotation
        }
        
        return pinView
    }
    
    func mapView(_ mapView: MKMapView, didSelect view: MKAnnotationView) {
        mapView.deselectAnnotation(view.annotation, animated: true)
        
        let pin = annotations[view.annotation!.hash]!
        let rangeInMeters: Double = 1000.0
        var coordinate = view.annotation!.coordinate
        let coordinateRegion = MKCoordinateRegion.init(center: coordinate,
                                                       latitudinalMeters: rangeInMeters,
                                                       longitudinalMeters: rangeInMeters)

        self.mapView.setRegion(coordinateRegion, animated: true)
        performSegue(withIdentifier: "openPhotosAlbum", sender: pin)
    }
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if(segue.identifier == "openPhotosAlbum") {
            let photoAlbumViewController = segue.destination as! PhotoAlbumViewController
            let pin = sender as! Pin
            photoAlbumViewController.pin = pin
            photoAlbumViewController.dataController = self.dataController
        }
    }
}

