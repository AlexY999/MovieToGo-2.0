import Foundation

struct MovieResponse: Codable {
    let page: Int
    let results: [Movie]
    let totalPages: Int
    let totalResults: Int

    enum CodingKeys: String, CodingKey {
        case page
        case results
        case totalPages = "total_pages"
        case totalResults = "total_results"
    }
}

extension MovieResponse {
    var hasMorePages: Bool {
        return page < totalPages
    }

    var nextPage: Int? {
        return hasMorePages ? page + 1 : nil
    }

    var isLastPage: Bool {
        return page >= totalPages
    }
}
