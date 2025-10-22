import Foundation
import SwiftUI

@MainActor
class FavoritesManager: ObservableObject {
    @Published var favorites: [City] = []
    
    private let userDefaults = UserDefaults.standard
    private let favoritesKey = "favoritesCities"
    
    init() {
        loadFavorites()
    }
    
    func loadFavorites() {
        guard let data = userDefaults.data(forKey: favoritesKey),
              let cities = try? JSONDecoder().decode([City].self, from: data) else {
            return
        }
        favorites = cities
    }
    
    func saveFavorites() {
        guard let data = try? JSONEncoder().encode(favorites) else { return }
        userDefaults.set(data, forKey: favoritesKey)
    }
    
    func addFavorite(_ city: City) {
        guard !isFavorite(city) else { return }
        favorites.append(city)
        saveFavorites()
    }
    
    func removeFavorite(_ city: City) {
        favorites.removeAll { $0.id == city.id || $0.nameEn == city.nameEn }
        saveFavorites()
    }
    
    func toggleFavorite(_ city: City) {
        if isFavorite(city) {
            removeFavorite(city)
        } else {
            addFavorite(city)
        }
    }
    
    func isFavorite(_ city: City) -> Bool {
        favorites.contains { $0.nameEn == city.nameEn }
    }
}
