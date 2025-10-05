import Foundation

protocol TopRatedViewModelDelegate: AnyObject {
    func didLoadMovies()
    func didFailWithError(_ error: Error)
}

class TopRatedViewModel: MovieDataProvider {

    weak var delegate: TopRatedViewModelDelegate?

    private(set) var movies: [Movie] = []
    private(set) var isLoading = false
    private var currentPage = 0
    private(set) var totalPages = 1

    var averageRating: Double {
        guard !movies.isEmpty else { return 0.0 }
        let sum = movies.reduce(0.0) { $0 + $1.voteAverage }
        return sum / Double(movies.count)
    }

    var moviesCount: Int {
        return movies.count
    }

    var displayedPage: Int {
        return (currentPage + 1) / 2
    }

    func loadInitialMovies() {
        guard !isLoading else { return }

        currentPage = 0
        movies = []
        loadMoreMovies()
    }

    func refresh() {
        loadInitialMovies()
    }

    func loadMoreMovies() {
        guard !isLoading else {
            return
        }

        isLoading = true

        let nextPage1 = currentPage + 1
        let nextPage2 = currentPage + 2

        let group = DispatchGroup()
        var page1Movies: [Movie] = []
        var page2Movies: [Movie] = []
        var errors: [NetworkError] = []
        let syncQueue = DispatchQueue(label: "com.testforinterview.movies.sync")
        var apiTotalPages = 500

        group.enter()
        NetworkService.shared.fetchTopRatedMovies(page: nextPage1) { result in
            syncQueue.async {
                switch result {
                case .success(let response):
                    page1Movies = response.results
                    apiTotalPages = response.totalPages
                case .failure(let error):
                    errors.append(error)
                }
                group.leave()
            }
        }

        group.enter()
        NetworkService.shared.fetchTopRatedMovies(page: nextPage2) { result in
            syncQueue.async {
                switch result {
                case .success(let response):
                    page2Movies = response.results
                    apiTotalPages = max(apiTotalPages, response.totalPages)
                case .failure(let error):
                    errors.append(error)
                }
                group.leave()
            }
        }

        group.notify(queue: .main) { [weak self] in
            guard let self = self else { return }

            self.isLoading = false

            if errors.isEmpty {
                var allMovies = page1Movies + page2Movies
                allMovies.sort { $0.id < $1.id }
                self.movies.append(contentsOf: allMovies)
                self.currentPage = nextPage2

                let calculatedPages = apiTotalPages / 2
                self.totalPages = min(calculatedPages, 250)
                self.delegate?.didLoadMovies()
            } else {
                self.delegate?.didFailWithError(errors.first!)
            }
        }
    }

    func isFavorite(movieId: Int) -> Bool {
        return LocalStorageService.shared.isFavorite(movieId: movieId)
    }

    func isFavorite(at index: Int) -> Bool {
        guard index >= 0 && index < movies.count else { return false }
        return isFavorite(movieId: movies[index].id)
    }

    @discardableResult
    func toggleFavorite(at index: Int) -> Bool {
        guard index >= 0 && index < movies.count else { return false }
        let movie = movies[index]
        return LocalStorageService.shared.toggleFavorite(movieId: movie.id)
    }

    @discardableResult
    func toggleFavorite(movieId: Int) -> Bool {
        return LocalStorageService.shared.toggleFavorite(movieId: movieId)
    }

    func movie(at index: Int) -> Movie? {
        guard index >= 0 && index < movies.count else { return nil }
        return movies[index]
    }

    func shouldLoadMore(at index: Int) -> Bool {
        return index >= movies.count - 4 && !isLoading
    }

    func loadPage(_ page: Int) {
        guard !isLoading else {
            return
        }

        guard page > 0 && page <= totalPages else {
            return
        }

        isLoading = true
        movies = []

        let apiPage1 = (page - 1) * 2 + 1
        let apiPage2 = (page - 1) * 2 + 2
        let group = DispatchGroup()
        var page1Movies: [Movie] = []
        var page2Movies: [Movie] = []
        var errors: [NetworkError] = []
        let syncQueue = DispatchQueue(label: "com.testforinterview.movies.sync")
        var apiTotalPages = 500

        group.enter()
        NetworkService.shared.fetchTopRatedMovies(page: apiPage1) { result in
            syncQueue.async {
                switch result {
                case .success(let response):
                    page1Movies = response.results
                    apiTotalPages = response.totalPages
                case .failure(let error):
                    errors.append(error)
                }
                group.leave()
            }
        }

        group.enter()
        NetworkService.shared.fetchTopRatedMovies(page: apiPage2) { result in
            syncQueue.async {
                switch result {
                case .success(let response):
                    page2Movies = response.results
                    apiTotalPages = max(apiTotalPages, response.totalPages)
                case .failure(let error):
                    errors.append(error)
                }
                group.leave()
            }
        }

        group.notify(queue: .main) { [weak self] in
            guard let self = self else { return }

            self.isLoading = false

            if errors.isEmpty {
                var allMovies = page1Movies + page2Movies
                allMovies.sort { $0.id < $1.id }
                self.movies = allMovies
                self.currentPage = apiPage2
                
                let calculatedPages = apiTotalPages / 2
                self.totalPages = min(calculatedPages, 250)
                self.delegate?.didLoadMovies()
            } else {
                self.delegate?.didFailWithError(errors.first!)
            }
        }
    }
}
