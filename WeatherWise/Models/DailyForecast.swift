//
//  DailyForecast.swift
//  WeatherWise
//
//  Created by Nisha Gupta on 29/11/26.
//

import Foundation

struct DailyForecast: Identifiable {
    var id: String { date }
    let date: String
    let temperatureMax: Double?
    let temperatureMin: Double?
    let precipitation: Double?
    let precipitationProbability: Double?
    let snowfall: Double?
    let windSpeed: Double?
    let cloudCover: Double?
    let weatherCode: Int?
    let waveHeight: Double?
    let wavePeriod: Double?
    let swellHeight: Double?
    let swellPeriod: Double?
}
