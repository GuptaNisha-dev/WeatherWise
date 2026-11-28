//
//  WeatherService.swift
//  WeatherWise
//
//  Created by Nisha Gupta on 29/11/26.
//

import Foundation

struct ForecastData {
    let weather: WeatherResponse
    let marine: MarineResponse?
}

protocol WeatherServiceProtocol {
    func fetchForecast(for city: City) async throws -> ForecastData
}

final class WeatherService: WeatherServiceProtocol {
    private let apiClient: APIClientProtocol
    init(apiClient: APIClientProtocol) { self.apiClient = apiClient }
    
    func fetchForecast(for city: City) async throws -> ForecastData {
        let weatherURL = try makeWeatherURL(for: city)
        let marineURL = try makeMarineURL(for: city)
        
        async let weatherRequest: WeatherResponse = apiClient.fetch(from: weatherURL)
        async let marineRequest: MarineResponse? = fetchMarineIfAvailable(from: marineURL)
        
        let weather = try await weatherRequest
        let marine = await marineRequest
        return ForecastData(weather: weather, marine: marine)
    }
    
    private func fetchMarineIfAvailable(from url: URL) async -> MarineResponse? {
        do { return try await apiClient.fetch(from: url) }
        catch { return nil }
    }
    
    private func makeWeatherURL(for city: City) throws -> URL {
        var components = URLComponents(string: "https://api.open-meteo.com/v1/forecast")
        components?.queryItems = [
            URLQueryItem(name: "latitude", value: "\(city.latitude)"),
            URLQueryItem(name: "longitude", value: "\(city.longitude)"),
            URLQueryItem(name: "hourly", value: "temperature_2m,snowfall,snow_depth,precipitation_probability,wind_speed_10m,cloud_cover"),
            URLQueryItem(name: "daily", value: "temperature_2m_max,temperature_2m_min,precipitation_sum,precipitation_probability_max,snowfall_sum,wind_speed_10m_max,cloud_cover_mean,weather_code"),
            URLQueryItem(name: "forecast_days", value: "7"),
            URLQueryItem(name: "timezone", value: "auto"),
            URLQueryItem(name: "temperature_unit", value: "celsius"),
            URLQueryItem(name: "wind_speed_unit", value: "kmh")
        ]
        guard let url = components?.url else { throw APIError.invalidURL }
        return url
    }
    
    private func makeMarineURL(for city: City) throws -> URL {
        var components = URLComponents(string: "https://marine-api.open-meteo.com/v1/marine")
        components?.queryItems = [
            URLQueryItem(name: "latitude", value: "\(city.latitude)"),
            URLQueryItem(name: "longitude", value: "\(city.longitude)"),
            URLQueryItem(name: "daily", value: "wave_height_max,wave_period_max,swell_wave_height_max,swell_wave_period_max"),
            URLQueryItem(name: "forecast_days", value: "7"),
            URLQueryItem(name: "timezone", value: "auto"),
            URLQueryItem(name: "cell_selection", value: "sea")
        ]
        guard let url = components?.url else { throw APIError.invalidURL }
        return url
    }
}
