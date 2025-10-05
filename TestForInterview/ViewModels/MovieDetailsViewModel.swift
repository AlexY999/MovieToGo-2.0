import Foundation
import Combine

class MovieDetailsViewModel: ObservableObject {

    @Published var movieDetails: MovieDetails?
    @Published var isLoading = false
    @Published var error: NetworkError?
    @Published var isFavorite = false

    private let movieId: Int
    private var cancellables = Set<AnyCancellable>()

    init(movieId: Int) {
        self.movieId = movieId
        self.isFavorite = LocalStorageService.shared.isFavorite(movieId: movieId)

        NotificationCenter.default.publisher(for: .favoritesDidChange)
            .sink { [weak self] _ in
                guard let self = self else { return }
                self.isFavorite = LocalStorageService.shared.isFavorite(movieId: self.movieId)
            }
            .store(in: &cancellables)
    }

    func loadMovieDetails() {
        guard !isLoading else { return }

        isLoading = true
        error = nil

        NetworkService.shared.fetchMovieDetails(id: movieId) { [weak self] result in
            guard let self = self else { return }

            DispatchQueue.main.async {
                self.isLoading = false
                
                switch result {
                case .success(let details):
                    self.movieDetails = details
                case .failure(let error):
                    self.error = error
                }
            }
        }
    }

    func toggleFavorite() {
        isFavorite = LocalStorageService.shared.toggleFavorite(movieId: movieId)
    }

    var formattedRuntime: String {
        return movieDetails?.formattedRuntime ?? "—"
    }

    var formattedRating: String {
        guard let details = movieDetails else { return "—" }
        return details.formattedRating
    }

    var formattedReleaseDate: String {
        return movieDetails?.formattedReleaseDate ?? "Невідомо"
    }

    var genresString: String {
        return movieDetails?.genresString ?? "—"
    }

    var posterURL: URL? {
        return movieDetails?.posterURL
    }

    var backdropURL: URL? {
        return movieDetails?.backdropURL
    }

    var hasError: Bool {
        return error != nil
    }

    var errorMessage: String {
        return error?.localizedDescription ?? "Невідома помилка"
    }
}
