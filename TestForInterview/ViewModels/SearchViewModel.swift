import Foundation

protocol SearchViewModelDelegate: AnyObject {
    func didUpdateSearchResults()
    func didFailWithError(_ error: Error)
}

class SearchViewModel: MovieDataProvider {
    
    weak var delegate: SearchViewModelDelegate?

    private(set) var movies: [Movie] = []
    private(set) var isLoading = false
    private(set) var currentQuery = ""
    private var currentPage = 1
    private var canLoadMore = true
    private(set) var totalResults = 0

    private var searchWorkItem: DispatchWorkItem?
    private let debounceDelay: TimeInterval = 0.5

    var moviesCount: Int {
        return movies.count
    }

    var hasResults: Bool {
        return !movies.isEmpty
    }

    var canPaginate: Bool {
        return canLoadMore && !isLoading
    }

    func search(query: String) {
        searchWorkItem?.cancel()

        guard query.count >= 3 else {
            currentQuery = ""
            movies = []
            delegate?.didUpdateSearchResults()
            return
        }

        let workItem = DispatchWorkItem { [weak self] in
            self?.performSearch(query: query)
        }

        searchWorkItem = workItem
        DispatchQueue.main.asyncAfter(deadline: .now() + debounceDelay, execute: workItem)
    }

    private func performSearch(query: String) {
        guard !isLoading else { return }

        currentQuery = query
        currentPage = 1
        movies = []
        canLoadMore = true
        isLoading = true

        NetworkService.shared.searchMovies(query: query, page: currentPage) { [weak self] result in
            guard let self = self else { return }

            DispatchQueue.main.async {
                self.isLoading = false

                switch result {
                case .success(let response):
                    self.movies = response.results
                    self.totalResults = response.totalResults
                    self.canLoadMore = self.currentPage < response.totalPages
                    self.delegate?.didUpdateSearchResults()
                case .failure(let error):
                    self.delegate?.didFailWithError(error)
                }
            }
        }
    }

    func loadMoreResults() {
        guard canLoadMore && !isLoading && !currentQuery.isEmpty else {
            return
        }

        isLoading = true
        let nextPage = currentPage + 1

        NetworkService.shared.searchMovies(query: currentQuery, page: nextPage) { [weak self] result in
            guard let self = self else { return }

            DispatchQueue.main.async {
                self.isLoading = false

                switch result {
                case .success(let response):
                    self.movies.append(contentsOf: response.results)
                    self.currentPage = nextPage
                    self.canLoadMore = self.currentPage < response.totalPages
                    self.delegate?.didUpdateSearchResults()
                case .failure(let error):
                    self.delegate?.didFailWithError(error)
                }
            }
        }
    }

    func clearResults() {
        searchWorkItem?.cancel()
        currentQuery = ""
        movies = []
        currentPage = 1
        canLoadMore = true
        totalResults = 0
        delegate?.didUpdateSearchResults()
    }

    func isFavorite(at index: Int) -> Bool {
        guard index >= 0 && index < movies.count else { return false }
        return LocalStorageService.shared.isFavorite(movieId: movies[index].id)
    }

    func movie(at index: Int) -> Movie? {
        guard index >= 0 && index < movies.count else { return nil }
        return movies[index]
    }

    func shouldLoadMore(at index: Int) -> Bool {
        return index >= movies.count - 4 && canPaginate
    }
}
