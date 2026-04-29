//
//  CharacterDetailViewController.swift
//  ExamenTecnico_GCarso
//
//  Created by Leydidiana Osorio Domínguez on 27/04/26.
//

import UIKit
import Combine

@MainActor
final class CharacterDetailViewController: UIViewController {
    private let viewModel: CharacterDetailViewModel
    private var cancellables = Set<AnyCancellable>()
    
    private let scrollView = UIScrollView()
    private let contentView = UIView()
    
    private let imageView: UIImageView = {
        let iv = UIImageView()
        iv.contentMode = .scaleAspectFill
        iv.clipsToBounds = true
        iv.backgroundColor = .systemGray5
        return iv
    }()
    
    private let nameLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 28, weight: .bold)
        label.textColor = .label
        label.numberOfLines = 0
        return label
    }()
    
    private let infoStack: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 16
        return stack
    }()
    
    private let episodesStack: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 10
        return stack
    }()
    
    private lazy var viewMapButton: UIButton = {
        let btn = UIButton(type: .system)
        var config = UIButton.Configuration.filled()
        config.title = "Ver en mapa"
        config.image = UIImage(systemName: "map.fill")
        config.imagePadding = 8
        config.baseBackgroundColor = .systemBlue
        btn.configuration = config
        btn.addTarget(self, action: #selector(handleViewMap), for: .touchUpInside)
        return btn
    }()
    
    private lazy var favoriteButton: UIBarButtonItem = {
        let btn = UIBarButtonItem(image: UIImage(systemName: "heart"), style: .plain, target: self, action: #selector(toggleFavorite))
        return btn
    }()
    
    init(viewModel: CharacterDetailViewModel) {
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
        configureData()
    }
    
    private func setupUI() {
        view.backgroundColor = .systemBackground
        navigationItem.rightBarButtonItem = favoriteButton
        navigationItem.largeTitleDisplayMode = .never
        
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        
        contentView.addSubview(imageView)
        contentView.addSubview(nameLabel)
        contentView.addSubview(infoStack)
        contentView.addSubview(episodesStack)
        
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        contentView.translatesAutoresizingMaskIntoConstraints = false
        imageView.translatesAutoresizingMaskIntoConstraints = false
        nameLabel.translatesAutoresizingMaskIntoConstraints = false
        infoStack.translatesAutoresizingMaskIntoConstraints = false
        episodesStack.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
            
            imageView.topAnchor.constraint(equalTo: contentView.topAnchor),
            imageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            imageView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            imageView.heightAnchor.constraint(lessThanOrEqualToConstant: 450)
        ])
        
        let heightConstraint = imageView.heightAnchor.constraint(equalTo: imageView.widthAnchor)
        heightConstraint.priority = .defaultHigh
        heightConstraint.isActive = true
        
        NSLayoutConstraint.activate([
            nameLabel.topAnchor.constraint(equalTo: imageView.bottomAnchor, constant: 20),
            nameLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            nameLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            
            infoStack.topAnchor.constraint(equalTo: nameLabel.bottomAnchor, constant: 20),
            infoStack.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            infoStack.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            
            episodesStack.topAnchor.constraint(equalTo: infoStack.bottomAnchor, constant: 32),
            episodesStack.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            episodesStack.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            episodesStack.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -40)
        ])
    }
    
    private func setupBindings() {
        viewModel.$isFavorite
            .receive(on: RunLoop.main)
            .sink { [weak self] isFav in
                self?.favoriteButton.image = UIImage(systemName: isFav ? "heart.fill" : "heart")
                self?.favoriteButton.tintColor = isFav ? .systemRed : .systemBlue
            }
            .store(in: &cancellables)
            
        viewModel.$episodes
            .receive(on: RunLoop.main)
            .sink { [weak self] episodes in
                self?.updateEpisodesList(episodes)
            }
            .store(in: &cancellables)
    }
    
    private func configureData() {
        let char = viewModel.character
        nameLabel.text = char.name
        loadImage(from: char.image)
        
        addInfoRow(label: "Estado", value: translateStatus(char.status))
        addInfoRow(label: "Especie", value: translateSpecies(char.species))
        addInfoRow(label: "Género", value: translateGender(char.gender))
        addInfoRow(label: "Origen", value: char.origin.name)
        addInfoRow(label: "Última ubicación", value: char.location.name)
        
        infoStack.addArrangedSubview(viewMapButton)
    }
    
    private func updateEpisodesList(_ episodes: [Episode]) {
        episodesStack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        
        let epHeader = UILabel()
        epHeader.text = "Episodios (\(episodes.isEmpty ? viewModel.character.episode.count : episodes.count))"
        epHeader.font = .systemFont(ofSize: 20, weight: .bold)
        episodesStack.addArrangedSubview(epHeader)
        
        if episodes.isEmpty && viewModel.isLoadingEpisodes {
            let indicator = UIActivityIndicatorView(style: .medium)
            indicator.startAnimating()
            episodesStack.addArrangedSubview(indicator)
        } else {
            for episode in episodes {
                let epView = createEpisodeView(episode: episode)
                episodesStack.addArrangedSubview(epView)
            }
        }
    }
    
    private func addInfoRow(label: String, value: String) {
        let view = UIView()
        let labelLbl = UILabel()
        labelLbl.text = label
        labelLbl.font = .systemFont(ofSize: 14, weight: .medium)
        labelLbl.textColor = .secondaryLabel
        
        let valueLbl = UILabel()
        valueLbl.text = value
        valueLbl.font = .systemFont(ofSize: 16, weight: .semibold)
        valueLbl.textColor = .label
        
        view.addSubview(labelLbl)
        view.addSubview(valueLbl)
        
        labelLbl.translatesAutoresizingMaskIntoConstraints = false
        valueLbl.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            labelLbl.topAnchor.constraint(equalTo: view.topAnchor),
            labelLbl.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            
            valueLbl.topAnchor.constraint(equalTo: labelLbl.bottomAnchor, constant: 4),
            valueLbl.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            valueLbl.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            valueLbl.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
        
        infoStack.addArrangedSubview(view)
    }
    
    private func createEpisodeView(episode: Episode) -> UIView {
        let container = UIView()
        container.backgroundColor = .secondarySystemBackground
        container.layer.cornerRadius = 12
        
        let nameLabel = UILabel()
        nameLabel.text = episode.name
        nameLabel.font = .systemFont(ofSize: 16, weight: .semibold)
        nameLabel.numberOfLines = 0 // Allow multiple lines
        
        let codeLabel = UILabel()
        codeLabel.text = episode.episodeCode
        codeLabel.font = .systemFont(ofSize: 13, weight: .medium)
        codeLabel.textColor = .secondaryLabel
        
        let switchControl = UISwitch()
        switchControl.isOn = viewModel.watchedEpisodes.contains(episode.url)
        switchControl.addAction(UIAction { [weak self] _ in
            self?.viewModel.toggleWatched(episodeUrl: episode.url)
        }, for: .valueChanged)
        
        let watchedLabel = UILabel()
        watchedLabel.text = "Visto"
        watchedLabel.font = .systemFont(ofSize: 12)
        watchedLabel.textColor = .secondaryLabel
        
        container.addSubview(nameLabel)
        container.addSubview(codeLabel)
        container.addSubview(switchControl)
        container.addSubview(watchedLabel)
        
        nameLabel.translatesAutoresizingMaskIntoConstraints = false
        codeLabel.translatesAutoresizingMaskIntoConstraints = false
        switchControl.translatesAutoresizingMaskIntoConstraints = false
        watchedLabel.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            nameLabel.topAnchor.constraint(equalTo: container.topAnchor, constant: 12),
            nameLabel.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 16),
            
            codeLabel.topAnchor.constraint(equalTo: nameLabel.bottomAnchor, constant: 2),
            codeLabel.leadingAnchor.constraint(equalTo: nameLabel.leadingAnchor),
            codeLabel.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -12),
            
            switchControl.centerYAnchor.constraint(equalTo: container.centerYAnchor),
            switchControl.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -16),
            switchControl.leadingAnchor.constraint(equalTo: watchedLabel.trailingAnchor, constant: 8),
            
            watchedLabel.centerYAnchor.constraint(equalTo: container.centerYAnchor),
            watchedLabel.leadingAnchor.constraint(greaterThanOrEqualTo: nameLabel.trailingAnchor, constant: 12),
            watchedLabel.leadingAnchor.constraint(greaterThanOrEqualTo: codeLabel.trailingAnchor, constant: 12)
        ])
        
        // Prevent labels from pushing the switch
        nameLabel.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        codeLabel.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        switchControl.setContentCompressionResistancePriority(.required, for: .horizontal)
        watchedLabel.setContentCompressionResistancePriority(.required, for: .horizontal)
        
        return container
    }
    
    @objc private func handleViewMap() {
        viewModel.viewMap()
    }
    
    @objc private func toggleFavorite() {
        viewModel.toggleFavorite()
    }
    
    private func loadImage(from urlString: String) {
        guard let url = URL(string: urlString) else { return }
        URLSession.shared.dataTask(with: url) { [weak self] data, _, _ in
            if let data = data, let image = UIImage(data: data) {
                DispatchQueue.main.async {
                    self?.imageView.image = image
                }
            }
        }.resume()
    }
    

    private func translateStatus(_ status: String) -> String {
        switch status.lowercased() {
        case "alive": return "Vivo"
        case "dead": return "Muerto"
        default: return "Desconocido"
        }
    }
    
    private func translateSpecies(_ species: String) -> String {
        switch species.lowercased() {
        case "human": return "Humano"
        case "alien": return "Alienígena"
        default: return species
        }
    }
    
    private func translateGender(_ gender: String) -> String {
        switch gender.lowercased() {
        case "male": return "Masculino"
        case "female": return "Femenino"
        case "genderless": return "Sin género"
        default: return "Desconocido"
        }
    }
}
