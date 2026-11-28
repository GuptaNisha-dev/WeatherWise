//
//  WeatherViewModel.swift
//  WeatherWise
//
//  Created by Nisha Gupta on 29/11/26.
//

import Foundation
import Combine

@MainActor
final class WeatherViewModel: ObservableObject {
    @Published private(set) var forecasts: [DailyForecast] = []
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?
    
    private let service: WeatherServiceProtocol
    init(service: WeatherServiceProtocol) { self.service = service }
    
    func loadForecast(for city: City) {
        isLoading = true
        errorMessage = nil
        forecasts = []
        
        Task {
            do {
                let data = try await service.fetchForecast(for: city)
                forecasts = Self.makeDailyForecasts(from: data)
                isLoading = false
            } catch {
                errorMessage = error.localizedDescription
                isLoading = false
            }
        }
    }
    
    private static func makeDailyForecasts(from data: ForecastData) -> [DailyForecast] {
        let daily = data.weather.daily
        return daily.time.indices.map { index in
            let date = daily.time[index]
            let marine = data.marine?.daily
            let marineIndex = marine?.time.firstIndex(of: date)
            
            return DailyForecast(
                date: date,
                temperatureMax: value(daily.temperatureMax, index),
                temperatureMin: value(daily.temperatureMin, index),
                precipitation: value(daily.precipitationSum, index),
                precipitationProbability: value(daily.precipitationProbabilityMax, index),
                snowfall: value(daily.snowfallSum, index),
                windSpeed: value(daily.windSpeedMax, index),
                cloudCover: value(daily.cloudCoverMean, index),
                weatherCode: value(daily.weatherCode, index),
                waveHeight: marineIndex.flatMap { value(marine?.waveHeightMax, $0) },
                wavePeriod: marineIndex.flatMap { value(marine?.wavePeriodMax, $0) },
                swellHeight: marineIndex.flatMap { value(marine?.swellWaveHeightMax, $0) },
                swellPeriod: marineIndex.flatMap { value(marine?.swellWavePeriodMax, $0) }
            )
        }
    }
    
    private static func value<T>(_ values: [T?]?, _ index: Int) -> T? {
        guard let values, values.indices.contains(index) else { return nil }
        return values[index]
    }
}

