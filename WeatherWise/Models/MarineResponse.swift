//
//  MarineResponse.swift
//  WeatherWise
//
//  Created by Nisha Gupta on 29/11/26.
//

import Foundation

struct MarineResponse: Decodable {
    let daily: MarineDaily?
}

struct MarineDaily: Decodable {
    let time: [String]
    let waveHeightMax: [Double?]?
    let wavePeriodMax: [Double?]?
    let swellWaveHeightMax: [Double?]?
    let swellWavePeriodMax: [Double?]?
    
    enum CodingKeys: String, CodingKey {
        case time
        case waveHeightMax = "wave_height_max"
        case wavePeriodMax = "wave_period_max"
        case swellWaveHeightMax = "swell_wave_height_max"
        case swellWavePeriodMax = "swell_wave_period_max"
    }
}
