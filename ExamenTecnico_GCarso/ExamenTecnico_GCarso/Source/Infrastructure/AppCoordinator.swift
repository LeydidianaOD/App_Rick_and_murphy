//
//  AppCoordinator.swift
//  ExamenTecnico_GCarso
//
//  Created by Leydidiana Osorio Domínguez on 27/04/26.
//

import UIKit

protocol Coordinator {
    var navigationController: UINavigationController { get set }
    func start()
}

final class AppCoordinator: Coordinator {
    var navigationController: UINavigationController
    
    init(navigationController: UINavigationController) {
        self.navigationController = navigationController
    }
    
    func start() {
        let tabBarController = UITabBarController()
        

        let charNav = UINavigationController()
        charNav.tabBarItem = UITabBarItem(title: "Personajes", image: UIImage(systemName: "person.3"), tag: 0)
        let charRepo = CharacterRepository()
        let charUseCase = GetCharactersUseCase(repository: charRepo)
        let charVM = CharacterListViewModel(getCharactersUseCase: charUseCase)
        let charVC = CharacterListViewController(viewModel: charVM)
        charVC.onCharacterSelected = { [weak self] char in
            self?.showCharacterDetail(from: charNav, character: char)
        }
        charNav.viewControllers = [charVC]
        
        // Favorites Tab
        let favNav = UINavigationController()
        favNav.tabBarItem = UITabBarItem(title: "Favoritos", image: UIImage(systemName: "heart"), tag: 1)
        let favVM = FavoritesViewModel()
        let favVC = FavoritesViewController(viewModel: favVM)
        favVC.onCharacterSelected = { [weak self] char in
            self?.showCharacterDetail(from: favNav, character: char)
        }
        favNav.viewControllers = [favVC]
        
        // Locations Tab
        let locNav = UINavigationController()
        locNav.tabBarItem = UITabBarItem(title: "Ubicaciones", image: UIImage(systemName: "map"), tag: 2)
        let mapVM = LocationMapViewModel()
        let locVC = LocationMapViewController(viewModel: mapVM)
        locNav.viewControllers = [locVC]
        
        tabBarController.viewControllers = [charNav, favNav, locNav]
        navigationController.viewControllers = [tabBarController]
        navigationController.setNavigationBarHidden(true, animated: false)
    }
    
    func showCharacterDetail(from nav: UINavigationController, character: Character) {
        let viewModel = CharacterDetailViewModel(character: character)
        viewModel.onViewMap = { [weak self] locationShort in
            self?.showLocationOnMap(locationShort)
        }
        let viewController = CharacterDetailViewController(viewModel: viewModel)
        nav.pushViewController(viewController, animated: true)
    }
    
    private func showLocationOnMap(_ locationShort: LocationShort) {
        guard let tabBar = navigationController.viewControllers.first as? UITabBarController else { return }
        
        tabBar.selectedIndex = 2
        
        if let nav = tabBar.viewControllers?[2] as? UINavigationController,
           let mapVC = nav.viewControllers.first as? LocationMapViewController {
            let alert = UIAlertController(title: "Ubicación", message: "Mostrando la ubicación de: \(locationShort.name)", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            mapVC.present(alert, animated: true)
        }
    }
}
