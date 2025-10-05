import UIKit
import SwiftUI

protocol MovieDataProvider: AnyObject {
    var moviesCount: Int { get }
    func movie(at index: Int) -> Movie?
    func isFavorite(at index: Int) -> Bool
}

class MovieCollectionManager: NSObject {

    weak var dataProvider: MovieDataProvider?
    weak var navigationController: UINavigationController?
    weak var supplementaryViewDataSource: UICollectionViewDataSource?
    private weak var loadingIndicator: UIActivityIndicatorView?
    private weak var collectionView: UICollectionView?

    func setupCollectionView(
        _ collectionView: UICollectionView,
        dataProvider: MovieDataProvider,
        navigationController: UINavigationController?
    ) {
        self.collectionView = collectionView
        self.dataProvider = dataProvider
        self.navigationController = navigationController

        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.backgroundColor = .appBackground

        let nib = UINib(nibName: "MovieCollectionViewCell", bundle: nil)
        collectionView.register(
            nib,
            forCellWithReuseIdentifier: MovieCollectionViewCell.reuseIdentifier
        )

        let layout = createLayout(for: collectionView)
        collectionView.collectionViewLayout = layout
    }

    func createLayout(for collectionView: UICollectionView) -> UICollectionViewFlowLayout {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .vertical
        layout.minimumInteritemSpacing = 16
        layout.minimumLineSpacing = 16
        layout.sectionInset = UIEdgeInsets(top: 16, left: 16, bottom: 16, right: 16)

        let screenWidth = collectionView.bounds.width
        let totalSpacing = layout.sectionInset.left + layout.sectionInset.right + layout.minimumInteritemSpacing
        let itemWidth = (screenWidth - totalSpacing) / 2
        let itemHeight: CGFloat = 270

        layout.itemSize = CGSize(width: itemWidth, height: itemHeight)

        return layout
    }

    func setupLoadingIndicator(_ indicator: UIActivityIndicatorView, in view: UIView) {
        self.loadingIndicator = indicator
        indicator.translatesAutoresizingMaskIntoConstraints = false
        indicator.hidesWhenStopped = true
        indicator.color = .systemGray

        view.addSubview(indicator)

        NSLayoutConstraint.activate([
            indicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            indicator.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }

    func showLoading() {
        loadingIndicator?.startAnimating()
        collectionView?.alpha = 0.5
    }

    func hideLoading() {
        loadingIndicator?.stopAnimating()
        collectionView?.alpha = 1.0
    }
}

extension MovieCollectionManager: UICollectionViewDataSource {

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return dataProvider?.moviesCount ?? 0
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: MovieCollectionViewCell.reuseIdentifier,
            for: indexPath
        ) as? MovieCollectionViewCell else {
            return UICollectionViewCell()
        }

        guard let movie = dataProvider?.movie(at: indexPath.item) else {
            return cell
        }

        let isFavorite = dataProvider?.isFavorite(at: indexPath.item) ?? false
        cell.configure(with: movie, isFavorite: isFavorite)

        return cell
    }

    func collectionView(_ collectionView: UICollectionView, viewForSupplementaryElementOfKind kind: String, at indexPath: IndexPath) -> UICollectionReusableView {
        if let supplementaryDataSource = supplementaryViewDataSource {
            return supplementaryDataSource.collectionView?(collectionView, viewForSupplementaryElementOfKind: kind, at: indexPath) ?? UICollectionReusableView()
        }
        return UICollectionReusableView()
    }
}

extension MovieCollectionManager: UICollectionViewDelegate {

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        guard let movie = dataProvider?.movie(at: indexPath.item) else { return }

        let detailsView = MovieDetailsView(movieId: movie.id)
        let hostingController = UIHostingController(rootView: detailsView)
        hostingController.title = movie.title

        navigationController?.pushViewController(hostingController, animated: true)
    }
}
