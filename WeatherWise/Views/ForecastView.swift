//
//  ForecastView.swift
//  WeatherWise
//
//  Created by Nisha Gupta on 29/11/26.
//


import SwiftUI

struct ForecastView: View {
    
    let city: City
    
    @StateObject private var viewModel: WeatherViewModel
    
    init(city: City, service: WeatherServiceProtocol) {
        self.city = city
        _viewModel = StateObject(
            wrappedValue: WeatherViewModel(service: service)
        )
    }
    
    private let suitabilityEngine = SuitabilityEngine()
    
    private let columns = [
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16)
    ]
    
    var body: some View {
        
        Group {
            
            if viewModel.isLoading {
                
                ProgressView("Loading forecast...")
                
            } else if let error = viewModel.errorMessage {
                
                VStack(spacing: 12) {
                    
                    Text("Unable to load forecast")
                        .font(.headline)
                    
                    Text(error)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                    
                    Button("Try Again") {
                        viewModel.loadForecast(for: city)
                    }
                }
                .padding()
                
            } else if viewModel.forecasts.isEmpty {
                
                ProgressView("Preparing forecast...")
                
            } else {
                
                List {
                    
                    Section {
                        ForEach(viewModel.forecasts) { forecast in
                            dailyForecastCard(forecast)
                                .listRowInsets(
                                    EdgeInsets(
                                        top: 10,
                                        leading: 16,
                                        bottom: 10,
                                        trailing: 16
                                    )
                                )
                                .listRowSeparator(.hidden)
                                .listRowBackground(Color.clear)
                        }
                    } header: {
                        Text("7-Day Weather Forecast")
                            .font(.headline)
                            .foregroundColor(.secondary)
                            .textCase(nil)
                    }
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
                .background(Color(.systemGroupedBackground))
            }
        }
        .navigationTitle(city.name)
        .navigationBarTitleDisplayMode(.inline)
        .task {
            if viewModel.forecasts.isEmpty && !viewModel.isLoading {
                viewModel.loadForecast(for: city)
            }
        }
    }
    
    // MARK: - Daily Forecast Card
    
    private func dailyForecastCard(
        _ forecast: DailyForecast
    ) -> some View {
        
        let results = suitabilityEngine.evaluate(forecast)
        
        let bestResult = results
            .filter { $0.score != nil }
            .max {
                ($0.score ?? -1) < ($1.score ?? -1)
            }
        
        return VStack(alignment: .leading, spacing: 18) {
            
            // Day Header
            
            HStack(alignment: .center) {
                
                VStack(alignment: .leading, spacing: 4) {
                    
                    Text(formattedDate(forecast.date))
                        .font(.headline)
                        .foregroundColor(.primary)
                }
                
                Spacer()
                
                if let bestResult {
                    
                    Label(
                        "Best: \(bestResult.activity.rawValue)",
                        systemImage: "star.fill"
                    )
                    .font(.caption.weight(.semibold))
                    .foregroundColor(.green)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 8)
                    .background(Color.green.opacity(0.12))
                    .clipShape(Capsule())
                }
            }
            
            // Weather Section
            
            VStack(alignment: .leading, spacing: 14) {
                
                sectionHeading(
                    "Weather conditions",
                    icon: "cloud.sun.fill"
                )
                
                LazyVGrid(columns: columns, alignment: .leading, spacing: 18) {
                    
                    metric(
                        "High temperature",
                        forecast.temperatureMax,
                        "°C",
                        icon: "thermometer.high"
                    )
                    
                    metric(
                        "Low temperature",
                        forecast.temperatureMin,
                        "°C",
                        icon: "thermometer.low"
                    )
                    
                    metric(
                        "Rain chance",
                        forecast.precipitationProbability,
                        "%",
                        icon: "cloud.rain"
                    )
                    
                    metric(
                        "Wind speed",
                        forecast.windSpeed,
                        " km/h",
                        icon: "wind"
                    )
                }
                
                if let waves = forecast.waveHeight {
                    
                    Divider()
                    
                    HStack(spacing: 8) {
                        
                        Image(systemName: "water.waves")
                            .foregroundColor(.blue)
                        
                        Text("Wave height")
                            .foregroundColor(.secondary)
                        
                        Spacer()
                        
                        Text(String(format: "%.1f m", waves))
                            .fontWeight(.medium)
                    }
                    .font(.subheadline)
                }
            }
            .padding(14)
            .background(Color(.secondarySystemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 14))
            
            // Activity Suitability Section
            
            VStack(alignment: .leading, spacing: 14) {
                
                sectionHeading(
                    "Activity suitability",
                    icon: "figure.walk"
                )
                
                ForEach(results) { result in
                    
                    activityScoreRow(
                        result,
                        isBest: result.activity == bestResult?.activity
                    )
                }
            }
            .padding(14)
            .background(Color(.secondarySystemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 14))
        }
        .padding(16)
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .overlay {
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color.primary.opacity(0.06), lineWidth: 1)
        }
    }
    
    // MARK: - Section Heading
    
    private func sectionHeading(
        _ title: String,
        icon: String
    ) -> some View {
        
        HStack(spacing: 8) {
            
            Image(systemName: icon)
                .foregroundColor(.blue)
            
            Text(title)
                .font(.subheadline.weight(.bold))
                .foregroundColor(.primary)
        }
    }
    
    // MARK: - Weather Metric
    
    private func metric(
        _ title: String,
        _ value: Double?,
        _ unit: String,
        icon: String
    ) -> some View {
        
        VStack(alignment: .leading, spacing: 6) {
            
            HStack(spacing: 6) {
                
                Image(systemName: icon)
                    .foregroundColor(.secondary)
                
                Text(title)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Text(
                value.map {
                    String(format: "%.1f%@", $0, unit)
                } ?? "Unavailable"
            )
            .font(.system(size: 16, weight: .semibold))
            .foregroundColor(.primary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    // MARK: - Activity Score Row
    
    private func activityScoreRow(
        _ result: SuitabilityResult,
        isBest: Bool
    ) -> some View {
        
        VStack(alignment: .leading, spacing: 8) {
            
            HStack(spacing: 8) {
                
                Text(result.activity.rawValue)
                    .font(
                        .subheadline.weight(
                            isBest ? .semibold : .regular
                        )
                    )
                    .foregroundColor(.primary)
                
                Spacer()
                
                if isBest {
                    
                    Text("BEST TODAY")
                        .font(.system(size: 9, weight: .bold))
                        .foregroundColor(.green)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 5)
                        .background(Color.green.opacity(0.12))
                        .clipShape(Capsule())
                }
                
                Text(
                    result.score.map { "\($0)/100" } ?? "N/A"
                )
                .font(
                    .subheadline.monospacedDigit().weight(
                        isBest ? .bold : .medium
                    )
                )
                .foregroundColor(
                    isBest ? .green : .secondary
                )
            }
            
            if let score = result.score {
                
                ProgressView(
                    value: Double(score),
                    total: 100
                )
                .tint(scoreColor(for: score))
                .scaleEffect(x: 1, y: 1.3, anchor: .center)
                
            } else {
                
                Text("Not enough data to calculate suitability.")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding(10)
        .background(
            isBest
            ? Color.green.opacity(0.09)
            : Color.clear
        )
        .overlay {
            RoundedRectangle(cornerRadius: 10)
                .stroke(
                    isBest
                    ? Color.green.opacity(0.30)
                    : Color.clear,
                    lineWidth: 1
                )
        }
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
    
    // MARK: - Score Colors
    
    private func scoreColor(for score: Int) -> Color {
        
        switch score {
            
        case 80...100:
            return .green
            
        case 60..<80:
            return .blue
            
        case 40..<60:
            return .orange
            
        default:
            return .red
        }
    }
    
    // MARK: - Date Formatting
    
    private func formattedDate(_ value: String) -> String {
        
        let input = DateFormatter()
        input.dateFormat = "yyyy-MM-dd"
        
        guard let date = input.date(from: value) else {
            return value
        }
        
        input.dateStyle = .full
        
        return input.string(from: date)
    }
}
