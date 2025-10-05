import Foundation

struct Movie: Codable, Identifiable {
    let id: Int
    let title: String
    let posterPath: String?
    let voteAverage: Double
    let overview: String
    let releaseDate: String?

    enum CodingKeys: String, CodingKey {
        case id
        case title
        case posterPath = "poster_path"
        case voteAverage = "vote_average"
        case overview
        case releaseDate = "release_date"
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(Int.self, forKey: .id)
        title = try container.decode(String.self, forKey: .title)
        posterPath = try container.decodeIfPresent(String.self, forKey: .posterPath)
        voteAverage = try container.decodeIfPresent(Double.self, forKey: .voteAverage) ?? 0.0
        overview = try container.decode(String.self, forKey: .overview)
        releaseDate = try container.decodeIfPresent(String.self, forKey: .releaseDate)
    }

    init(id: Int, title: String, posterPath: String?, voteAverage: Double, overview: String, releaseDate: String?) {
        self.id = id
        self.title = title
        self.posterPath = posterPath
        self.voteAverage = voteAverage
        self.overview = overview
        self.releaseDate = releaseDate
    }
}


extension Movie {
    var formattedRating: String {
        return String(format: "%.1f", voteAverage)
    }

    var posterURL: URL? {
        return NetworkService.shared.imageURL(for: posterPath)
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

        dateFormatter.dateFormat = "dd.MM.yyyy"
        return dateFormatter.string(from: date)
    }

    var releaseYear: String? {
        guard let releaseDate = releaseDate, releaseDate.count >= 4 else {
            return nil
        }
        return String(releaseDate.prefix(4))
    }
}
