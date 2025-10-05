import UIKit
import SwiftUI

class FavoritesViewController: UIViewController {

    @IBOutlet private weak var collectionView: UICollectionView!
    @IBOutlet private weak var emptyStateLabel: UILabel!
    @IBOutlet private weak var loadingIndicator: UIActivityIndicatorView!

    private let viewModel = FavoritesViewModel()
    private let collectionManager = MovieCollectionManager()

    override func viewDidLoad() {
        super.viewDidLoad()

        setupUI()
        setupCollectionView()
        setupViewModel()

        if navigationController != nil {
            setupStandardNavigationBar()
        } else {
            setupCustomNavigationBar()
        }

        showLoadingIndicator()
        viewModel.loadFavorites()
    }

    private func setupUI() {
        view.backgroundColor = .appBackground
        collectionView.backgroundColor = .appBackground
        emptyStateLabel.isHidden = true
        emptyStateLabel.textColor = .appText
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()

        let bottomInset = view.safeAreaInsets.bottom
        collectionView.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: bottomInset, right: 0)
        collectionView.scrollIndicatorInsets = UIEdgeInsets(top: 0, left: 0, bottom: bottomInset, right: 0)
    }

    private func setupCollectionView() {
        collectionManager.setupCollectionView(
            collectionView,
            dataProvider: viewModel,
            navigationController: navigationController
        )
    }

    private func setupViewModel() {
        viewModel.delegate = self
    }

    private func setupStandardNavigationBar() {
        title = "Favorites"
        navigationItem.largeTitleDisplayMode = .never

        let closeButton = UIBarButtonItem(title: "Close", style: .plain, target: self, action: #selector(closeButtonTapped))
        navigationItem.rightBarButtonItem = closeButton

        NSLayoutConstraint.activate([
            collectionView.topAnchor.constraint(equalTo: view.topAnchor),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            collectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    private func setupCustomNavigationBar() {
        let navBar = UIView()
        navBar.backgroundColor = .appBackground
        navBar.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(navBar)

        let titleLabel = UILabel()
        titleLabel.text = "Favorites"
        titleLabel.font = .roboto(size: 28, weight: .bold)
        titleLabel.textColor = .appText
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        navBar.addSubview(titleLabel)

        let closeButton = UIButton(type: .system)
        closeButton.setTitle("Close", for: .normal)
        closeButton.titleLabel?.font = .roboto(size: 17, weight: .semibold)
        closeButton.addTarget(self, action: #selector(closeButtonTapped), for: .touchUpInside)
        closeButton.translatesAutoresizingMaskIntoConstraints = false
        navBar.addSubview(closeButton)

        NSLayoutConstraint.activate([
            navBar.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            navBar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            navBar.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            navBar.heightAnchor.constraint(equalToConstant: 60),

            titleLabel.leadingAnchor.constraint(equalTo: navBar.leadingAnchor, constant: 16),
            titleLabel.centerYAnchor.constraint(equalTo: navBar.centerYAnchor),

            closeButton.trailingAnchor.constraint(equalTo: navBar.trailingAnchor, constant: -16),
            closeButton.centerYAnchor.constraint(equalTo: navBar.centerYAnchor),

            collectionView.topAnchor.constraint(equalTo: navBar.bottomAnchor),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            collectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    @objc private func closeButtonTapped() {
        dismiss(animated: true)
    }

    private func showLoadingIndicator() {
        loadingIndicator.startAnimating()
        collectionManager.showLoading()
        emptyStateLabel.isHidden = true
    }

    private func hideLoadingIndicator() {
        loadingIndicator.stopAnimating()
        collectionManager.hideLoading()
    }

    private func updateEmptyState() {
        emptyStateLabel.isHidden = viewModel.hasMovies
    }
}

extension FavoritesViewController: FavoritesViewModelDelegate {

    func didLoadMovies() {
        hideLoadingIndicator()
        collectionView.reloadData()
        updateEmptyState()
    }

    func didFailWithError(_ error: Error) {
        hideLoadingIndicator()

        let alert = UIAlertController(
            title: "Error",
            message: "Failed to load favorites. \(error.localizedDescription)",
            preferredStyle: .alert
        )

        alert.addAction(UIAlertAction(title: "Try Again", style: .default) { [weak self] _ in
            self?.showLoadingIndicator()
            self?.viewModel.loadFavorites()
        })

        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))

        present(alert, animated: true)
    }
}
