import Foundation

protocol FavoritesViewModelDelegate: AnyObject {
    func didLoadMovies()
    func didFailWithError(_ error: Error)
}

class FavoritesViewModel: MovieDataProvider {

    weak var delegate: FavoritesViewModelDelegate?

    private(set) var movies: [Movie] = []
    private(set) var isLoading = false

    var moviesCount: Int {
        return movies.count
    }

    var hasMovies: Bool {
        return !movies.isEmpty
    }

    init() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(favoritesDidChange),
            name: .favoritesDidChange,
            object: nil
        )
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    func loadFavorites() {
        guard !isLoading else { return }

        isLoading = true

        let favoriteIds = LocalStorageService.shared.getFavoritesArray()

        guard !favoriteIds.isEmpty else {
            movies = []
            isLoading = false
            delegate?.didLoadMovies()
            return
        }

        let group = DispatchGroup()
        var loadedMovies: [Movie] = []
        var errors: [NetworkError] = []
        let syncQueue = DispatchQueue(label: "com.testforinterview.favorites.sync")

        for movieId in favoriteIds {
            group.enter()
            NetworkService.shared.fetchMovieDetails(id: movieId) { result in
                syncQueue.async {
                    switch result {
                    case .success(let movieDetails):
                        let movie = Movie(
                            id: movieDetails.id,
                            title: movieDetails.title,
                            posterPath: movieDetails.posterPath,
                            voteAverage: movieDetails.voteAverage,
                            overview: movieDetails.overview,
                            releaseDate: movieDetails.releaseDate
                        )
                        loadedMovies.append(movie)
                    case .failure(let error):
                        errors.append(error)
                    }
                    group.leave()
                }
            }
        }

        group.notify(queue: .main) { [weak self] in
            guard let self = self else { return }

            self.isLoading = false

            if !loadedMovies.isEmpty {
                self.movies = loadedMovies.sorted { $0.id < $1.id }
                self.delegate?.didLoadMovies()
            } else if let error = errors.first {
                self.delegate?.didFailWithError(error)
            } else {
                self.movies = []
                self.delegate?.didLoadMovies()
            }
        }
    }

    @objc private func favoritesDidChange() {
        loadFavorites()
    }

    func movie(at index: Int) -> Movie? {
        guard index >= 0 && index < movies.count else { return nil }
        return movies[index]
    }

    func isFavorite(at index: Int) -> Bool {
        guard index >= 0 && index < movies.count else { return false }
        return LocalStorageService.shared.isFavorite(movieId: movies[index].id)
    }

    func removeFromFavorites(at index: Int) {
        guard index >= 0 && index < movies.count else { return }
        LocalStorageService.shared.removeFromFavorites(movieId: movies[index].id)
    }
}
