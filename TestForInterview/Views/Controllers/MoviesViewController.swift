import UIKit
import SwiftUI

class MoviesViewController: UIViewController {

    @IBOutlet private weak var collectionView: UICollectionView!

    private let viewModel = TopRatedViewModel()
    private let refreshControl = UIRefreshControl()
    private let loadingIndicator = UIActivityIndicatorView(style: .large)
    private var shouldRefreshOnRelease = false
    private let favoritesTransitionDelegate = FavoritesTransitionDelegate()
    private let collectionManager = MovieCollectionManager()

    override func viewDidLoad() {
        super.viewDidLoad()

        setupUI()
        setupViewModel()
        setupNavigationBar()
        setupCollectionViewFooter()

        LoadingOverlay.shared.show()
        showLoadingIndicator()
        viewModel.loadInitialMovies()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)

        collectionView.reloadData()
    }

    private func setupUI() {
        view.backgroundColor = .appBackground

        collectionManager.setupCollectionView(
            collectionView,
            dataProvider: viewModel,
            navigationController: navigationController
        )
        collectionManager.supplementaryViewDataSource = self

        collectionView.contentInsetAdjustmentBehavior = .never
        collectionView.refreshControl = refreshControl

        collectionManager.setupLoadingIndicator(loadingIndicator, in: view)
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()

        let bottomInset = view.safeAreaInsets.bottom
        collectionView.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: bottomInset, right: 0)
        collectionView.scrollIndicatorInsets = UIEdgeInsets(top: 0, left: 0, bottom: bottomInset, right: 0)
    }

    private func setupCollectionViewFooter() {
        collectionView.register(
            PaginationFooterView.self,
            forSupplementaryViewOfKind: UICollectionView.elementKindSectionFooter,
            withReuseIdentifier: PaginationFooterView.reuseIdentifier
        )

        if let layout = collectionView.collectionViewLayout as? UICollectionViewFlowLayout {
            layout.footerReferenceSize = CGSize(width: collectionView.bounds.width, height: 68)
        }
    }

    private func setupNavigationBar() {
        let appearance = UINavigationBarAppearance()
        appearance.configureWithDefaultBackground()
        appearance.backgroundColor = .clear
        appearance.shadowColor = .clear

        navigationController?.navigationBar.standardAppearance = appearance
        navigationController?.navigationBar.scrollEdgeAppearance = appearance
        navigationController?.navigationBar.compactAppearance = appearance

        title = ""
        navigationItem.largeTitleDisplayMode = .never

        let titleLabel = UILabel()
        titleLabel.text = "Movie"
        titleLabel.font = .roboto(size: 34, weight: .bold)
        titleLabel.textColor = .appText
        titleLabel.sizeToFit()

        let titleBarButton = UIBarButtonItem(customView: titleLabel)
        navigationItem.leftBarButtonItem = titleBarButton

        let ratingLabel = UILabel()
        ratingLabel.text = "\(String(format: "%.1f", viewModel.averageRating))"
        ratingLabel.font = .roboto(size: 15, weight: .semibold)
        ratingLabel.textColor = .appText
        ratingLabel.sizeToFit()

        navigationItem.titleView = ratingLabel

        let favoritesButton = UIButton(type: .system)
        favoritesButton.setImage(UIImage(named: "Star.Full"), for: .normal)
        favoritesButton.tintColor = .appFavorite
        favoritesButton.addTarget(self, action: #selector(openFavorites), for: .touchUpInside)
        favoritesButton.translatesAutoresizingMaskIntoConstraints = false
        let favWidthConstraint = favoritesButton.widthAnchor.constraint(equalToConstant: 24)
        let favHeightConstraint = favoritesButton.heightAnchor.constraint(equalToConstant: 24)
        favWidthConstraint.priority = .defaultHigh
        favHeightConstraint.priority = .defaultHigh
        NSLayoutConstraint.activate([favWidthConstraint, favHeightConstraint])
        let favoritesBarButton = UIBarButtonItem(customView: favoritesButton)

        let searchImageView = UIImageView(image: UIImage(named: "search")?.withRenderingMode(.alwaysTemplate))
        searchImageView.contentMode = .scaleAspectFit
        searchImageView.tintColor = .appText
        searchImageView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            searchImageView.widthAnchor.constraint(equalToConstant: 24),
            searchImageView.heightAnchor.constraint(equalToConstant: 24)
        ])

        let searchButtonView = UIButton(type: .system)
        searchButtonView.addSubview(searchImageView)
        searchButtonView.addTarget(self, action: #selector(openSearch), for: .touchUpInside)
        searchButtonView.translatesAutoresizingMaskIntoConstraints = false
        let searchWidthConstraint = searchButtonView.widthAnchor.constraint(equalToConstant: 24)
        let searchHeightConstraint = searchButtonView.heightAnchor.constraint(equalToConstant: 24)
        searchWidthConstraint.priority = .defaultHigh
        searchHeightConstraint.priority = .defaultHigh
        NSLayoutConstraint.activate([
            searchImageView.centerXAnchor.constraint(equalTo: searchButtonView.centerXAnchor),
            searchImageView.centerYAnchor.constraint(equalTo: searchButtonView.centerYAnchor),
            searchWidthConstraint,
            searchHeightConstraint
        ])
        let searchButton = UIBarButtonItem(customView: searchButtonView)

        let themeImage = UIImage(named: "app.mode")
        let themeImageView = UIImageView(image: themeImage?.withRenderingMode(.alwaysTemplate))
        themeImageView.contentMode = .scaleAspectFit
        themeImageView.tintColor = .appText
        themeImageView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            themeImageView.widthAnchor.constraint(equalToConstant: 24),
            themeImageView.heightAnchor.constraint(equalToConstant: 24)
        ])

        let themeButtonView = UIButton(type: .system)
        themeButtonView.addSubview(themeImageView)
        themeButtonView.addTarget(self, action: #selector(toggleTheme), for: .touchUpInside)
        themeButtonView.translatesAutoresizingMaskIntoConstraints = false
        let themeWidthConstraint = themeButtonView.widthAnchor.constraint(equalToConstant: 24)
        let themeHeightConstraint = themeButtonView.heightAnchor.constraint(equalToConstant: 24)
        themeWidthConstraint.priority = .defaultHigh
        themeHeightConstraint.priority = .defaultHigh
        NSLayoutConstraint.activate([
            themeImageView.centerXAnchor.constraint(equalTo: themeButtonView.centerXAnchor),
            themeImageView.centerYAnchor.constraint(equalTo: themeButtonView.centerYAnchor),
            themeWidthConstraint,
            themeHeightConstraint
        ])
        let themeSwitcherButton = UIBarButtonItem(customView: themeButtonView)

        if #available(iOS 26.0, *) {
            themeSwitcherButton.hidesSharedBackground = true
            searchButton.hidesSharedBackground = true
            favoritesBarButton.hidesSharedBackground = true
            navigationItem.leftBarButtonItem?.hidesSharedBackground = true
            navigationItem.rightBarButtonItem?.hidesSharedBackground = true
        }

        navigationItem.rightBarButtonItems = [themeSwitcherButton, searchButton, favoritesBarButton]
    }

    private func setupViewModel() {
        viewModel.delegate = self
    }

    private func updateAverageRating() {
        guard let ratingLabel = navigationItem.titleView as? UILabel else {
            return
        }

        ratingLabel.text = "\(String(format: "%.1f", viewModel.averageRating))"
        ratingLabel.sizeToFit()
    }

    @objc private func refreshData() {
        viewModel.refresh()
    }

    @objc private func openSearch() {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        if let searchVC = storyboard.instantiateViewController(withIdentifier: "SearchViewController") as? SearchViewController {
            navigationController?.pushViewController(searchVC, animated: true)
        }
    }

    @objc private func openFavorites() {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        if let favoritesVC = storyboard.instantiateViewController(withIdentifier: "FavoritesViewController") as? FavoritesViewController {
            let navController = UINavigationController(rootViewController: favoritesVC)
            navController.modalPresentationStyle = .fullScreen
            navController.transitioningDelegate = favoritesTransitionDelegate

            present(navController, animated: true)
        }
    }

    @objc private func toggleTheme() {
        ThemeService.shared.toggleTheme()
    }

    private func showLoadingIndicator() {
        collectionManager.showLoading()
    }

    private func hideLoadingIndicator() {
        collectionManager.hideLoading()
        refreshControl.endRefreshing()
    }
}

extension MoviesViewController: UICollectionViewDataSource {

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return 0
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        return UICollectionViewCell()
    }

    func collectionView(_ collectionView: UICollectionView, viewForSupplementaryElementOfKind kind: String, at indexPath: IndexPath) -> UICollectionReusableView {
        guard kind == UICollectionView.elementKindSectionFooter else {
            return UICollectionReusableView()
        }

        guard let footerView = collectionView.dequeueReusableSupplementaryView(
            ofKind: kind,
            withReuseIdentifier: PaginationFooterView.reuseIdentifier,
            for: indexPath
        ) as? PaginationFooterView else {
            return UICollectionReusableView()
        }

        footerView.configure(currentPage: viewModel.displayedPage, totalPages: viewModel.totalPages)
        footerView.delegate = self

        return footerView
    }
}

extension MoviesViewController: UICollectionViewDelegate {

    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let threshold: CGFloat = -80
        if scrollView.contentOffset.y < threshold && !refreshControl.isRefreshing {
            shouldRefreshOnRelease = true
        } else if scrollView.contentOffset.y > threshold {
            shouldRefreshOnRelease = false
        }
    }

    func scrollViewDidEndDragging(_ scrollView: UIScrollView, willDecelerate decelerate: Bool) {
        let threshold: CGFloat = -80
        if shouldRefreshOnRelease && scrollView.contentOffset.y < threshold {
            shouldRefreshOnRelease = false

            UIView.animate(withDuration: 0.25) {
                self.refreshControl.beginRefreshing()
            }

            refreshData()
        }
    }
}

extension MoviesViewController: TopRatedViewModelDelegate {

    func didLoadMovies() {
        LoadingOverlay.shared.hide()
        hideLoadingIndicator()
        collectionView.reloadData()
        updatePaginationView()
        updateAverageRating()

        if viewModel.moviesCount > 0 {
            collectionView.scrollToItem(at: IndexPath(item: 0, section: 0), at: .top, animated: false)
        }
    }

    func didFailWithError(_ error: Error) {
        LoadingOverlay.shared.hide()
        hideLoadingIndicator()

        let alert = UIAlertController(
            title: "Помилка",
            message: "Не вдалося завантажити фільми. \(error.localizedDescription)",
            preferredStyle: .alert
        )

        alert.addAction(UIAlertAction(title: "Спробувати ще раз", style: .default) { [weak self] _ in
            LoadingOverlay.shared.show()
            self?.showLoadingIndicator()
            self?.viewModel.loadInitialMovies()
        })

        alert.addAction(UIAlertAction(title: "Скасувати", style: .cancel))

        present(alert, animated: true)
    }

    private func updatePaginationView() {
        collectionView.reloadData()
    }
}

extension MoviesViewController: PaginationViewDelegate {

    func paginationView(_ view: PaginationView, didSelectPage page: Int) {
        showLoadingIndicator()
        viewModel.loadPage(page)
    }
}
