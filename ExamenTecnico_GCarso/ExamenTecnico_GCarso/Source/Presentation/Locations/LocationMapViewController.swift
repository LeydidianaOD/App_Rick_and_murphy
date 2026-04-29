//
//  LocationMapViewController.swift
//  ExamenTecnico_GCarso
//
//  Created by Leydidiana Osorio Domínguez on 27/04/26.
//

import UIKit
import MapKit
import Combine

@MainActor
final class LocationMapViewController: UIViewController {
    private let viewModel: LocationMapViewModel
    private var cancellables = Set<AnyCancellable>()
    
    private let mapView: MKMapView = {
        let map = MKMapView()
        return map
    }()
    
    init(viewModel: LocationMapViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupBindings()
        
        Task {
            await viewModel.fetchCharacters()
        }
    }
    
    private func setupUI() {
        title = "Ubicaciones"
        view.addSubview(mapView)
        mapView.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            mapView.topAnchor.constraint(equalTo: view.topAnchor),
            mapView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            mapView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            mapView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
    
    private func setupBindings() {
        viewModel.$characters
            .receive(on: RunLoop.main)
            .sink { [weak self] characters in
                self?.updateMap(with: characters)
            }
            .store(in: &cancellables)
    }
    
    private func updateMap(with characters: [Character]) {
        mapView.removeAnnotations(mapView.annotations)
        
        for char in characters {
            let annotation = MKPointAnnotation()
            annotation.title = char.name
            annotation.subtitle = char.location.name
            
            let nameHash = abs(char.location.name.hashValue)
            let lat = Double(nameHash % 160) / 2.0 - 40.0
            let lon = Double(nameHash % 340) - 170.0
            
            annotation.coordinate = CLLocationCoordinate2D(latitude: lat, longitude: lon)
            mapView.addAnnotation(annotation)
        }
        
        if let first = mapView.annotations.first {
            let region = MKCoordinateRegion(
                center: first.coordinate,
                span: MKCoordinateSpan(latitudeDelta: 30, longitudeDelta: 30)
            )
            mapView.setRegion(region, animated: true)
        }
    }
}

@MainActor
final class LocationMapViewModel: ObservableObject {
    @Published var characters: [Character] = []
    private let repository: CharacterRepositoryProtocol
    
    init(repository: CharacterRepositoryProtocol = CharacterRepository()) {
        self.repository = repository
    }
    
    func fetchCharacters() async {
        do {
            let result = try await repository.getCharacters(page: 1, name: nil, status: nil, species: nil)
            self.characters = result.characters
        } catch {
            print("Error fetching characters for map: \(error)")
        }
    }
}
