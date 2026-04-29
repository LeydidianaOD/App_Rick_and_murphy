//
//  CharacterListViewController.swift
//  ExamenTecnico_GCarso
//
//  Created by Leydidiana Osorio Domínguez on 27/04/26.
//

import UIKit
import Combine

@MainActor
final class CharacterListViewController: UIViewController {
    private let viewModel: CharacterListViewModel
    private var cancellables = Set<AnyCancellable>()
    
    var onCharacterSelected: ((Character) -> Void)?
    
    private var dataSource: UICollectionViewDiffableDataSource<Int, Int>!
    private let refreshControl = UIRefreshControl()
    
    private lazy var searchController: UISearchController = {
        let sc = UISearchController(searchResultsController: nil)
        sc.searchBar.placeholder = "Buscar personajes..."
        sc.obscuresBackgroundDuringPresentation = false
        sc.searchBar.delegate = self
        return sc
    }()
    
    private lazy var collectionView: UICollectionView = {
        let layout = UICollectionViewCompositionalLayout { (sectionIndex: Int, layoutEnvironment: NSCollectionLayoutEnvironment) in
            let itemSize = NSCollectionLayoutSize(widthDimension: .fractionalWidth(1.0), heightDimension: .absolute(136))
            let item = NSCollectionLayoutItem(layoutSize: itemSize)
            let groupSize = NSCollectionLayoutSize(widthDimension: .fractionalWidth(1.0), heightDimension: .absolute(136))
            let group = NSCollectionLayoutGroup.vertical(layoutSize: groupSize, subitems: [item])
            let section = NSCollectionLayoutSection(group: group)
            return section
        }
        let cv = UICollectionView(frame: .zero, collectionViewLayout: layout)
        cv.backgroundColor = .systemBackground
        cv.register(CharacterCell.self, forCellWithReuseIdentifier: CharacterCell.reuseIdentifier)
        cv.delegate = self
        return cv
    }()
    
    private let loadingIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .large)
        indicator.hidesWhenStopped = true
        return indicator
    }()
    
    private let emptyStateLabel: UILabel = {
        let label = UILabel()
        label.text = "No se encontraron personajes"
        label.textAlignment = .center
        label.textColor = .secondaryLabel
        label.isHidden = true
        return label
    }()
    
    init(viewModel: CharacterListViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupDataSource()
        setupBindings()
        
        viewModel.refreshCharacters()
    }
    
    private func setupUI() {
        title = "Personajes"
        navigationController?.navigationBar.prefersLargeTitles = true
        navigationItem.searchController = searchController
        
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            image: UIImage(systemName: "line.3.horizontal.decrease.circle"),
            style: .plain,
            target: self,
            action: #selector(showFilters)
        )
        
        view.addSubview(collectionView)
        view.addSubview(loadingIndicator)
        view.addSubview(emptyStateLabel)
        
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        loadingIndicator.translatesAutoresizingMaskIntoConstraints = false
        emptyStateLabel.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            collectionView.topAnchor.constraint(equalTo: view.topAnchor),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            collectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            loadingIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            loadingIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            
            emptyStateLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            emptyStateLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            emptyStateLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            emptyStateLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20)
        ])
        
        refreshControl.addTarget(self, action: #selector(handleRefresh), for: .valueChanged)
        collectionView.refreshControl = refreshControl
    }
    
    private func setupDataSource() {
        dataSource = UICollectionViewDiffableDataSource<Int, Int>(collectionView: collectionView) { [weak self] (collectionView: UICollectionView, indexPath: IndexPath, characterID: Int) in
            guard let cell = collectionView.dequeueReusableCell(withReuseIdentifier: CharacterCell.reuseIdentifier, for: indexPath) as? CharacterCell else {
                return UICollectionViewCell()
            }
            if let character = self?.viewModel.character(withId: characterID) {
                cell.configure(with: character)
            }
            return cell
        }
    }
    
    private func setupBindings() {
        viewModel.$state
            .receive(on: RunLoop.main)
            .sink { [weak self] state in
                self?.handleState(state)
            }
            .store(in: &cancellables)
    }
    
    private func handleState(_ state: CharacterListState) {
        refreshControl.endRefreshing()
        loadingIndicator.stopAnimating()
        emptyStateLabel.isHidden = true
        switch state {
        case .loading:
            if dataSource.snapshot().itemIdentifiers.isEmpty {
                loadingIndicator.startAnimating()
            }
        case .success(let characters):
            applySnapshot(characters)
        case .empty:
            applySnapshot([])
            emptyStateLabel.isHidden = false
        case .error(let message):
            showError(message)
        case .idle:
            break
        }
    }
    
    private func applySnapshot(_ characters: [Character]) {
        var snapshot = NSDiffableDataSourceSnapshot<Int, Int>()
        snapshot.appendSections([0])
        snapshot.appendItems(characters.map { $0.id })
        dataSource.apply(snapshot, animatingDifferences: true)
    }
    
    private func showError(_ message: String) {
        let alert = UIAlertController(title: "Error", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Aceptar", style: .default))
        present(alert, animated: true)
    }
    
    @objc private func handleRefresh() {
        viewModel.refreshCharacters()
    }
    
    @objc private func showFilters() {
        let alert = UIAlertController(title: "Filtrar", message: "Selecciona una opción", preferredStyle: .actionSheet)
        
        // Status filters
        alert.addAction(UIAlertAction(title: "Estado: Vivo", style: .default) { _ in
            self.viewModel.applyFilters(status: "alive", species: self.viewModel.selectedSpecies)
        })
        alert.addAction(UIAlertAction(title: "Estado: Muerto", style: .default) { _ in
            self.viewModel.applyFilters(status: "dead", species: self.viewModel.selectedSpecies)
        })
        alert.addAction(UIAlertAction(title: "Estado: Desconocido", style: .default) { _ in
            self.viewModel.applyFilters(status: "unknown", species: self.viewModel.selectedSpecies)
        })
        
        alert.addAction(UIAlertAction(title: "Especie: Humano", style: .default) { _ in
            self.viewModel.applyFilters(status: self.viewModel.selectedStatus, species: "human")
        })
        alert.addAction(UIAlertAction(title: "Especie: Alien", style: .default) { _ in
            self.viewModel.applyFilters(status: self.viewModel.selectedStatus, species: "alien")
        })
        
        alert.addAction(UIAlertAction(title: "Limpiar filtros", style: .destructive) { _ in
            self.viewModel.applyFilters(status: nil, species: nil)
        })
        
        alert.addAction(UIAlertAction(title: "Cancelar", style: .cancel))
        
        present(alert, animated: true)
    }
    

    private func character(at indexPath: IndexPath) -> Character? {
        guard let characterID = dataSource.itemIdentifier(for: indexPath) else { return nil }
        return viewModel.character(withId: characterID)
    }
}

extension CharacterListViewController: UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        guard let character = character(at: indexPath) else { return }
        onCharacterSelected?(character)
    }
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let offsetY = scrollView.contentOffset.y
        let contentHeight = scrollView.contentSize.height
        let height = scrollView.frame.size.height
        
        if offsetY > contentHeight - height * 2 {
            Task {
                await viewModel.fetchCharacters()
            }
        }
    }
}

extension CharacterListViewController: UISearchBarDelegate {
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        viewModel.searchText = searchText
    }
    
    func searchBarCancelButtonClicked(_ searchBar: UISearchBar) {
        viewModel.searchText = ""
    }
}
