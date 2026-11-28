//
//  WeatherResponse.swift
//  WeatherWise
//
//  Created by Nisha Gupta on 29/11/26.
//

import Foundation

struct WeatherResponse: Decodable {
    let timezone: String?
    let daily: WeatherDaily
}

struct WeatherDaily: Decodable {
    let time: [String]
    let temperatureMax: [Double?]?
    let temperatureMin: [Double?]?
    let precipitationSum: [Double?]?
    let precipitationProbabilityMax: [Double?]?
    let snowfallSum: [Double?]?
    let windSpeedMax: [Double?]?
    let cloudCoverMean: [Double?]?
    let weatherCode: [Int?]?
    
    enum CodingKeys: String, CodingKey {
        case time
        case temperatureMax = "temperature_2m_max"
        case temperatureMin = "temperature_2m_min"
        case precipitationSum = "precipitation_sum"
        case precipitationProbabilityMax = "precipitation_probability_max"
        case snowfallSum = "snowfall_sum"
        case windSpeedMax = "wind_speed_10m_max"
        case cloudCoverMean = "cloud_cover_mean"
        case weatherCode = "weather_code"
    }
}

