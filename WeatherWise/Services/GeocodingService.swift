//
//  GeocodingService.swift
//  WeatherWise
//
//  Created by Nisha Gupta on 29/11/26.
//

import Foundation

protocol GeocodingServiceProtocol {
    func searchCities(query: String) async throws -> [City]
}

final class GeocodingService: GeocodingServiceProtocol {
    private let apiClient: APIClientProtocol
    init(apiClient: APIClientProtocol) { self.apiClient = apiClient }
    
    func searchCities(query: String) async throws -> [City] {
        var components = URLComponents(string: "https://geocoding-api.open-meteo.com/v1/search")
        components?.queryItems = [
            URLQueryItem(name: "name", value: query),
            URLQueryItem(name: "count", value: "10"),
            URLQueryItem(name: "language", value: "en"),
            URLQueryItem(name: "format", value: "json")
        ]
        guard let url = components?.url else { throw APIError.invalidURL }
        let response: GeocodingResponse = try await apiClient.fetch(from: url)
        return response.results ?? []
    }
}

