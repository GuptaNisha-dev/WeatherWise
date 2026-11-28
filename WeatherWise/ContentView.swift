//
//  ContentView.swift
//  WeatherWise
//
//  Created by Nisha Gupta on 28/11/26.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var searchViewModel: SearchViewModel
    @State private var selectedCity: City?
    private let weatherService: WeatherService
    
    init() {
        let apiClient = APIClient()
        let geocodingService = GeocodingService(apiClient: apiClient)
        weatherService = WeatherService(apiClient: apiClient)
        _searchViewModel = StateObject(
            wrappedValue: SearchViewModel(service: geocodingService)
        )
    }
    
    var body: some View {
        NavigationStack {
            SearchView(viewModel: searchViewModel) { city in
                selectedCity = city
            }
            .navigationTitle("WeatherWise")
            .navigationBarTitleDisplayMode(.large)
        }
        .sheet(item: $selectedCity) { city in
            NavigationStack {
                ForecastView(city: city, service: weatherService)
            }
        }
    }
}
