import SwiftUI

struct ContentView: View {
    @StateObject private var weatherService = WeatherService()
    @EnvironmentObject var favoritesManager: FavoritesManager
    @State private var selectedCity: City?
    @State private var searchText = ""
    @State private var isLoading = false
    @State private var weatherData: WeatherData?
    @State private var showingFavorites = false
    
    var body: some View {
        NavigationSplitView {
            // Sidebar with city list
            VStack {
                // Search bar
                SearchBar(text: $searchText, onSearch: searchCity)
                    .padding(.horizontal)
                
                // Toggle between popular and favorites
                Picker(selection: $showingFavorites, label: EmptyView()) {
                    Text("热门城市").tag(false)
                    Text("收藏城市").tag(true)
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)
                
                // City list
                ScrollView {
                    LazyVStack(spacing: 4) {
                        let cities = showingFavorites ? favoritesManager.favorites : City.popularCities
                        ForEach(cities.filter { city in
                            searchText.isEmpty || city.name.localizedCaseInsensitiveContains(searchText) ||
                            city.nameEn.localizedCaseInsensitiveContains(searchText)
                        }) { city in
                            CityRow(city: city, isSelected: selectedCity?.id == city.id) {
                                selectedCity = city
                                loadWeatherForCity(city)
                            }
                            .padding(.horizontal, 8)
                        }
                    }
                    .padding(.vertical, 8)
                }
            }
            .navigationSplitViewColumnWidth(min: 200, ideal: 250, max: 300)
        } detail: {
            // Weather detail view
            if isLoading {
                ProgressView("加载天气数据中...")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if let weather = weatherData, let city = selectedCity {
                WeatherDetailView(city: city, weather: weather, isFavorite: favoritesManager.isFavorite(city)) {
                    favoritesManager.toggleFavorite(city)
                }
            } else {
                VStack {
                    Image(systemName: "cloud.sun")
                        .font(.system(size: 64))
                        .foregroundColor(.secondary)
                    Text("选择一个城市查看天气")
                        .font(.title2)
                        .foregroundColor(.secondary)
                        .padding()
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .navigationTitle("中国天气")
    }
    
    private func searchCity() {
        guard !searchText.isEmpty else { return }
        // Search for city in the list or create custom city
        if let city = City.popularCities.first(where: { 
            $0.name.localizedCaseInsensitiveContains(searchText) ||
            $0.nameEn.localizedCaseInsensitiveContains(searchText)
        }) {
            selectedCity = city
            loadWeatherForCity(city)
        } else {
            // Create a custom city for search
            let customCity = City(name: searchText, nameEn: searchText, province: "")
            selectedCity = customCity
            loadWeatherForCity(customCity)
        }
    }
    
    private func loadWeatherForCity(_ city: City) {
        isLoading = true
        Task {
            do {
                let weather = try await weatherService.getWeather(for: city)
                await MainActor.run {
                    self.weatherData = weather
                    self.isLoading = false
                }
            } catch {
                await MainActor.run {
                    self.isLoading = false
                    // Handle error - show alert
                    print("Error loading weather: \(error)")
                }
            }
        }
    }
}
