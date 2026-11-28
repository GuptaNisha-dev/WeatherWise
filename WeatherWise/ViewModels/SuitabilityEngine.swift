//
//  SuitabilityEngine.swift
//  WeatherWise
//
//  Created by Nisha Gupta on 29/11/26.
//

import Foundation

enum Activity: String, CaseIterable, Identifiable {
    case skiing = "Skiing"
    case surfing = "Surfing"
    case outdoorSightseeing = "Outdoor sightseeing"
    case indoorSightseeing = "Indoor sightseeing"
    
    var id: String { rawValue }
}

struct SuitabilityResult: Identifiable {
    let activity: Activity
    let score: Int?
    let explanation: String
    var id: Activity { activity }
}

struct SuitabilityEngine {
    func evaluate(_ forecast: DailyForecast) -> [SuitabilityResult] {
        [
            skiingScore(forecast),
            surfingScore(forecast),
            outdoorScore(forecast),
            indoorScore(forecast)
        ]
    }
    
    func bestActivity(for forecast: DailyForecast) -> SuitabilityResult? {
        evaluate(forecast)
            .filter { $0.score != nil }
            .max { ($0.score ?? -1) < ($1.score ?? -1) }
    }
    
    private func skiingScore(_ f: DailyForecast) -> SuitabilityResult {
        guard let snowfall = f.snowfall else {
            return unavailable(.skiing, "Snowfall forecast unavailable.")
        }
        guard snowfall > 0 else {
            return result(.skiing, 15, ["No fresh snowfall forecast; existing snowpack is not verified."])
        }
        
        var score = 50
        var reasons: [String] = []
        if snowfall >= 5 { score += 25; reasons.append("Good fresh snowfall") }
        else { score += 12; reasons.append("Some fresh snowfall") }
        
        if let temp = f.temperatureMax {
            if temp <= 0 { score += 15; reasons.append("Cold conditions") }
            else if temp <= 5 { score += 8 }
            else if temp > 10 { score -= 20; reasons.append("Warm conditions") }
        }
        if let wind = f.windSpeed {
            if wind <= 20 { score += 10 }
            else if wind > 40 { score -= 15; reasons.append("Strong wind") }
        }
        return result(.skiing, score, reasons)
    }
    
    private func surfingScore(_ f: DailyForecast) -> SuitabilityResult {
        guard let waveHeight = f.waveHeight else {
            return unavailable(.surfing, "Marine wave forecast unavailable.")
        }
        var score = 50
        var reasons: [String] = []
        if (0.5...2.0).contains(waveHeight) {
            score += 20; reasons.append("Promising wave height")
        } else if waveHeight < 0.5 {
            score -= 20; reasons.append("Small waves")
        } else if waveHeight <= 3.0 {
            score += 10; reasons.append("Moderate wave height")
        } else {
            score -= 15; reasons.append("Very large waves")
        }
        if let period = f.wavePeriod {
            if period >= 10 { score += 20; reasons.append("Long wave period") }
            else if period >= 7 { score += 10 }
            else if period < 5 { score -= 10; reasons.append("Short wave period") }
        }
        if let wind = f.windSpeed {
            if wind <= 20 { score += 10 }
            else if wind > 35 { score -= 15; reasons.append("Strong wind") }
        }
        return result(.surfing, score, reasons)
    }
    
    private func outdoorScore(_ f: DailyForecast) -> SuitabilityResult {
        var score = 50
        var reasons: [String] = []
        if let temp = f.temperatureMax {
            if (18...28).contains(temp) {
                score += 25; reasons.append("Comfortable temperature")
            } else if (10..<18).contains(temp) || (28..<35).contains(temp) {
                score += 12
            } else if temp < 5 || temp >= 38 {
                score -= 20; reasons.append("Uncomfortable temperature")
            }
        }
        if let rain = f.precipitationProbability {
            if rain <= 20 { score += 25; reasons.append("Low chance of rain") }
            else if rain <= 50 { score += 10 }
            else if rain > 70 { score -= 25; reasons.append("High chance of rain") }
        }
        if let wind = f.windSpeed {
            if wind <= 20 { score += 10 }
            else if wind > 35 { score -= 15; reasons.append("Strong wind") }
        }
        return result(.outdoorSightseeing, score, reasons)
    }
    
    private func indoorScore(_ f: DailyForecast) -> SuitabilityResult {
        var score = 50
        var reasons: [String] = []
        if let rain = f.precipitationProbability {
            if rain > 70 { score += 25; reasons.append("High chance of rain") }
            else if rain >= 40 { score += 15; reasons.append("Some chance of rain") }
            else if rain <= 10 { score -= 10; reasons.append("Low chance of rain") }
        }
        if let temp = f.temperatureMax {
            if temp >= 35 || temp < 5 { score += 15; reasons.append("Extreme outdoor temperature") }
            else if temp >= 32 { score += 8; reasons.append("Hot outdoor conditions") }
        }
        if let wind = f.windSpeed, wind > 40 {
            score += 10; reasons.append("Strong outdoor wind")
        }
        return result(.indoorSightseeing, score, reasons)
    }
    
    private func result(_ activity: Activity, _ score: Int, _ reasons: [String]) -> SuitabilityResult {
        SuitabilityResult(
            activity: activity,
            score: min(100, max(0, score)),
            explanation: reasons.isEmpty ? "Conditions are mixed or close to average." : reasons.joined(separator: ", ")
        )
    }
    
    private func unavailable(_ activity: Activity, _ message: String) -> SuitabilityResult {
        SuitabilityResult(activity: activity, score: nil, explanation: message)
    }
}
