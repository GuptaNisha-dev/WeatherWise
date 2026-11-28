//
//  SearchViewModel.swift
//  WeatherWise
//
//  Created by Nisha Gupta on 29/11/26.
//

import Foundation
import Combine

@MainActor
final class SearchViewModel: ObservableObject {
    @Published var searchText = ""
    @Published private(set) var cities: [City] = []
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?
    
    private let service: GeocodingServiceProtocol
    private var searchTask: Task<Void, Never>?
    
    init(service: GeocodingServiceProtocol) { self.service = service }
    
    func searchCities() {
        searchTask?.cancel()
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard query.count >= 2 else {
            cities = []; errorMessage = nil; isLoading = false
            return
        }
        
        searchTask = Task {
            isLoading = true
            errorMessage = nil
            do {
                try await Task.sleep(nanoseconds: 350_000_000)
                try Task.checkCancellation()
                let results = try await service.searchCities(query: query)
                try Task.checkCancellation()
                cities = results
                if results.isEmpty { errorMessage = "No cities found." }
                isLoading = false
            } catch is CancellationError {
                // A newer query replaced this one.
            } catch {
                guard !Task.isCancelled else { return }
                cities = []
                errorMessage = error.localizedDescription
                isLoading = false
            }
        }
    }
    
    func selectCity(_ city: City) {
        searchTask?.cancel()
        searchTask = nil
        
        isLoading = false
        searchText = city.name
        
        // Keep the selected city in the suggestion list.
        cities = [city]
        
        errorMessage = nil
    }
}

