import Foundation


enum APIEndpoint {
    case topRated(page: Int)
    case movieDetails(id: Int)
    case search(query: String, page: Int)

    var url: URL? {
        var components = URLComponents()
        components.scheme = "https"
        components.host = "api.themoviedb.org"
        components.path = path
        components.queryItems = queryItems

        return components.url
    }

    private var path: String {
        switch self {
        case .topRated:
            return "/3/movie/top_rated"
        case .movieDetails(let id):
            return "/3/movie/\(id)"
        case .search:
            return "/3/search/movie"
        }
    }

    private var queryItems: [URLQueryItem] {
        var items = [
            URLQueryItem(name: "language", value: "uk-UA")
        ]

        switch self {
        case .topRated(let page):
            items.append(URLQueryItem(name: "page", value: "\(page)"))

        case .movieDetails:
            break

        case .search(let query, let page):
            items.append(URLQueryItem(name: "query", value: query))
            items.append(URLQueryItem(name: "page", value: "\(page)"))
        }

        return items
    }
}

enum NetworkError: Error {
    case invalidURL
    case noData
    case decodingError(Error)
    case serverError(statusCode: Int)
    case unknown(Error)

    var localizedDescription: String {
        switch self {
        case .invalidURL:
            return "Невірний URL"
        case .noData:
            return "Немає даних від сервера"
        case .decodingError(let error):
            return "Помилка декодування: \(error.localizedDescription)"
        case .serverError(let statusCode):
            return "Помилка сервера: \(statusCode)"
        case .unknown(let error):
            return "Невідома помилка: \(error.localizedDescription)"
        }
    }
}

class NetworkService {

    static let shared = NetworkService()

    private let session: URLSession
    private let imageBaseURL = "https://image.tmdb.org/t/p/w500"

    private init() {
        let configuration = URLSessionConfiguration.default
        configuration.timeoutIntervalForRequest = 30
        configuration.timeoutIntervalForResource = 60
        self.session = URLSession(configuration: configuration)
    }

    func fetch<T: Decodable>(
        endpoint: APIEndpoint,
        completion: @escaping (Result<T, NetworkError>) -> Void
    ) {
        guard let url = endpoint.url else {
            completion(.failure(.invalidURL))
            return
        }

        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("Bearer \(Helper.apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Accept")

        let task = session.dataTask(with: request) { data, response, error in
            if let error = error {
                DispatchQueue.main.async {
                    completion(.failure(.unknown(error)))
                }
                return
            }

            if let httpResponse = response as? HTTPURLResponse {
                guard (200...299).contains(httpResponse.statusCode) else {
                    DispatchQueue.main.async {
                        completion(.failure(.serverError(statusCode: httpResponse.statusCode)))
                    }
                    return
                }
            }

            guard let data = data else {
                DispatchQueue.main.async {
                    completion(.failure(.noData))
                }
                return
            }

            do {
                let decoder = JSONDecoder()
                let decodedObject = try decoder.decode(T.self, from: data)

                DispatchQueue.main.async {
                    completion(.success(decodedObject))
                }
            } catch {
                DispatchQueue.main.async {
                    completion(.failure(.decodingError(error)))
                }
            }
        }

        task.resume()
    }

    func imageURL(for path: String?) -> URL? {
        guard let path = path, !path.isEmpty else {
            return nil
        }

        if path.hasPrefix("http") {
            return URL(string: path)
        }

        let cleanPath = path.hasPrefix("/") ? String(path.dropFirst()) : path

        return URL(string: "\(imageBaseURL)/\(cleanPath)")
    }

    func cancelAllRequests() {
        session.getAllTasks { tasks in
            tasks.forEach { $0.cancel() }
        }
    }
}

extension NetworkService {

    func fetchTopRatedMovies(
        page: Int,
        completion: @escaping (Result<MovieResponse, NetworkError>) -> Void
    ) {
        fetch(endpoint: .topRated(page: page), completion: completion)
    }

    func fetchMovieDetails(
        id: Int,
        completion: @escaping (Result<MovieDetails, NetworkError>) -> Void
    ) {
        fetch(endpoint: .movieDetails(id: id), completion: completion)
    }

    func searchMovies(
        query: String,
        page: Int,
        completion: @escaping (Result<MovieResponse, NetworkError>) -> Void
    ) {
        fetch(endpoint: .search(query: query, page: page), completion: completion)
    }
}
