import Foundation

struct MovieDetails: Codable, Identifiable {
    let id: Int
    let title: String
    let posterPath: String?
    let backdropPath: String?
    let voteAverage: Double
    let overview: String
    let releaseDate: String?
    let runtime: Int?
    let genres: [Genre]

    enum CodingKeys: String, CodingKey {
        case id
        case title
        case posterPath = "poster_path"
        case backdropPath = "backdrop_path"
        case voteAverage = "vote_average"
        case overview
        case releaseDate = "release_date"
        case runtime
        case genres
    }
}

struct Genre: Codable, Identifiable {
    let id: Int
    let name: String
}

extension MovieDetails {
    var formattedRating: String {
        return String(format: "%.1f", voteAverage)
    }

    var posterURL: URL? {
        return NetworkService.shared.imageURL(for: posterPath)
    }

    var backdropURL: URL? {
        return NetworkService.shared.imageURL(for: backdropPath)
    }

    var formattedReleaseDate: String {
        guard let releaseDate = releaseDate else {
            return "Невідомо"
        }

        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"

        guard let date = dateFormatter.date(from: releaseDate) else {
            return releaseDate
        }

        dateFormatter.dateFormat = "dd MMMM yyyy"
        dateFormatter.locale = Locale(identifier: "uk_UA")
        return dateFormatter.string(from: date)
    }

    var releaseYear: String? {
        guard let releaseDate = releaseDate, releaseDate.count >= 4 else {
            return nil
        }
        return String(releaseDate.prefix(4))
    }

    var formattedRuntime: String? {
        guard let runtime = runtime, runtime > 0 else {
            return nil
        }

        let hours = runtime / 60
        let minutes = runtime % 60

        if hours > 0 {
            return "\(hours) год \(minutes) хв"
        } else {
            return "\(minutes) хв"
        }
    }

    var genresString: String {
        return genres.map { $0.name }.joined(separator: ", ")
    }
}

extension MovieDetails {
    init(from movie: Movie) {
        self.id = movie.id
        self.title = movie.title
        self.posterPath = movie.posterPath
        self.backdropPath = nil
        self.voteAverage = movie.voteAverage
        self.overview = movie.overview
        self.releaseDate = movie.releaseDate
        self.runtime = nil
        self.genres = []
    }
}
