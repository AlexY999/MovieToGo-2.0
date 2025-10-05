import Foundation

extension Notification.Name {
    static let favoritesDidChange = Notification.Name("favoritesDidChange")
}

class LocalStorageService {
    
    static let shared = LocalStorageService()

    private let defaults = UserDefaults.standard
    private let favoritesKey = "favoriteMovies"
    private let queue = DispatchQueue(label: "com.testforinterview.localStorageQueue", attributes: .concurrent)

    private var favorites: Set<Int> {
        get {
            return queue.sync {
                let array = defaults.array(forKey: favoritesKey) as? [Int] ?? []
                return Set(array)
            }
        }
        set {
            queue.async(flags: .barrier) { [weak self] in
                guard let self = self else { return }
                self.defaults.set(Array(newValue), forKey: favoritesKey)
                
                DispatchQueue.main.async {
                    NotificationCenter.default.post(name: .favoritesDidChange, object: nil)
                }
            }
        }
    }

    func getFavorites() -> Set<Int> {
        return favorites
    }

    func getFavoritesArray() -> [Int] {
        return Array(favorites).sorted()
    }

    func isFavorite(movieId: Int) -> Bool {
        return favorites.contains(movieId)
    }

    func addToFavorites(movieId: Int) {
        guard !isFavorite(movieId: movieId) else {
            return
        }

        var updatedFavorites = favorites
        updatedFavorites.insert(movieId)
        favorites = updatedFavorites
    }

    func removeFromFavorites(movieId: Int) {
        guard isFavorite(movieId: movieId) else {
            return
        }

        var updatedFavorites = favorites
        updatedFavorites.remove(movieId)
        favorites = updatedFavorites
    }

    @discardableResult
    func toggleFavorite(movieId: Int) -> Bool {
        if isFavorite(movieId: movieId) {
            removeFromFavorites(movieId: movieId)
            return false
        } else {
            addToFavorites(movieId: movieId)
            return true
        }
    }

    var favoritesCount: Int {
        return favorites.count
    }

    func clearAllFavorites() {
        favorites = Set<Int>()
    }

    func addMultipleFavorites(movieIds: [Int]) {
        var updatedFavorites = favorites
        movieIds.forEach { updatedFavorites.insert($0) }
        favorites = updatedFavorites
    }

    func removeMultipleFavorites(movieIds: [Int]) {
        var updatedFavorites = favorites
        movieIds.forEach { updatedFavorites.remove($0) }
        favorites = updatedFavorites
    }
}

extension Movie {
    var isFavorite: Bool {
        return LocalStorageService.shared.isFavorite(movieId: id)
    }

    func toggleFavorite() {
        LocalStorageService.shared.toggleFavorite(movieId: id)
    }
}


extension MovieDetails {
    var isFavorite: Bool {
        return LocalStorageService.shared.isFavorite(movieId: id)
    }

    func toggleFavorite() {
        LocalStorageService.shared.toggleFavorite(movieId: id)
    }
}
