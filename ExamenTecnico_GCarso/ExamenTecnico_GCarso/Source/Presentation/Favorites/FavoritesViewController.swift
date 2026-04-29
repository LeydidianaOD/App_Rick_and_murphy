//
//  FavoritesViewController.swift
//  ExamenTecnico_GCarso
//
//  Created by Leydidiana Osorio Domínguez on 27/04/26.
//

import UIKit
import Combine

@MainActor
final class FavoritesViewController: UIViewController {
    private let viewModel: FavoritesViewModel
    private var cancellables = Set<AnyCancellable>()
    
    var onCharacterSelected: ((Character) -> Void)?
    
    private var dataSource: UICollectionViewDiffableDataSource<Int, Int>!
    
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
    
    private let emptyStateLabel: UILabel = {
        let label = UILabel()
        label.text = "No tienes personajes favoritos todavía"
        label.textAlignment = .center
        label.textColor = .secondaryLabel
        label.numberOfLines = 0
        label.isHidden = true
        return label
    }()
    
    private let lockOverlay: UIView = {
        let view = UIView()
        view.backgroundColor = .systemBackground
        
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 20
        stack.alignment = .center
        
        let icon = UIImageView(image: UIImage(systemName: "lock.shield.fill"))
        icon.tintColor = .systemBlue
        icon.contentMode = .scaleAspectFit
        icon.preferredSymbolConfiguration = .init(pointSize: 60)
        
        let label = UILabel()
        label.text = "Sección Protegida"
        label.font = .systemFont(ofSize: 20, weight: .bold)
        
        let button = UIButton(type: .system)
        button.setTitle("Desbloquear con FaceID / TouchID", for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 16, weight: .medium)
        
        stack.addArrangedSubview(icon)
        stack.addArrangedSubview(label)
        stack.addArrangedSubview(button)
        
        view.addSubview(stack)
        stack.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            stack.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            stack.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
        
        return view
    }()
    
    init(viewModel: FavoritesViewModel) {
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
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        if !viewModel.isAuthenticated {
            viewModel.authenticate()
        } else {
            viewModel.fetchFavorites()
        }
    }
    
    private func setupUI() {
        title = "Favoritos"
        navigationController?.navigationBar.prefersLargeTitles = true
        
        view.addSubview(collectionView)
        view.addSubview(emptyStateLabel)
        view.addSubview(lockOverlay)
        
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        emptyStateLabel.translatesAutoresizingMaskIntoConstraints = false
        lockOverlay.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            collectionView.topAnchor.constraint(equalTo: view.topAnchor),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            collectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            emptyStateLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            emptyStateLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            emptyStateLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 40),
            emptyStateLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -40),
            
            lockOverlay.topAnchor.constraint(equalTo: view.topAnchor),
            lockOverlay.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            lockOverlay.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            lockOverlay.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
        
        if let stack = lockOverlay.subviews.first as? UIStackView,
           let button = stack.arrangedSubviews.last as? UIButton {
            button.addTarget(self, action: #selector(handleUnlock), for: .touchUpInside)
        }
    }
    
    private func setupDataSource() {
        dataSource = UICollectionViewDiffableDataSource<Int, Int>(collectionView: collectionView) { [weak self] (collectionView: UICollectionView, indexPath: IndexPath, characterID: Int) in
            guard let cell = collectionView.dequeueReusableCell(withReuseIdentifier: CharacterCell.reuseIdentifier, for: indexPath) as? CharacterCell else {
                return UICollectionViewCell()
            }
            if let character = self?.viewModel.favorites.first(where: { $0.id == characterID }) {
                cell.configure(with: character)
            }
            return cell
        }
    }
    
    private func setupBindings() {
        viewModel.$favorites
            .receive(on: RunLoop.main)
            .sink { [weak self] favorites in
                self?.applySnapshot(favorites)
                self?.emptyStateLabel.isHidden = !favorites.isEmpty || !self!.viewModel.isAuthenticated
            }
            .store(in: &cancellables)
            
        viewModel.$isAuthenticated
            .receive(on: RunLoop.main)
            .sink { [weak self] isAuth in
                UIView.animate(withDuration: 0.3) {
                    self?.lockOverlay.alpha = isAuth ? 0 : 1
                    self?.lockOverlay.isHidden = isAuth
                }
            }
            .store(in: &cancellables)
    }
    
    @objc private func handleUnlock() {
        viewModel.authenticate()
    }
    
    private func applySnapshot(_ characters: [Character]) {
        var snapshot = NSDiffableDataSourceSnapshot<Int, Int>()
        snapshot.appendSections([0])
        snapshot.appendItems(characters.map { $0.id })
        dataSource.apply(snapshot, animatingDifferences: true)
    }
}

extension FavoritesViewController: UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        guard let characterID = dataSource.itemIdentifier(for: indexPath),
              let character = viewModel.favorites.first(where: { $0.id == characterID }) else { return }
        onCharacterSelected?(character)
    }
}
