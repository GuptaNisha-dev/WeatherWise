//
//  ActivitySummaryView.swift
//  WeatherWise
//
//  Created by Nisha Gupta on 29/11/26.
//


import SwiftUI

struct ActivitySummaryView: View {
    let forecasts: [DailyForecast]
    private let engine = SuitabilityEngine()
    
    var body: some View {
        VStack(alignment: .leading, spacing: 22) {
            Text("Activity suitability")
                .font(.title2.bold())
            
            ForEach(Activity.allCases) { activity in
                activityRow(activity)
                if activity != Activity.allCases.last { Divider() }
            }
        }
        .padding(.vertical, 12)
    }
    
    private func activityRow(_ activity: Activity) -> some View {
        let summary = makeSummary(for: activity)
        
        return VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(activity.rawValue).font(.headline)
                Spacer()
                Text(summary.score.map(status(for:)) ?? "N/A")
                    .font(.subheadline.weight(.medium))
                    .foregroundColor(summary.score.map(statusColor(for:)) ?? .secondary)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background((summary.score.map(statusColor(for:)) ?? .gray).opacity(0.12))
                    .clipShape(Capsule())
            }
            
            if let score = summary.score {
                ProgressView(value: Double(score), total: 100)
                    .tint(statusColor(for: score))
                    .scaleEffect(x: 1, y: 1.5, anchor: .center)
                
                Text("\(score)/100 · Best conditions on \(summary.bestDay ?? "—")")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            } else {
                Text("Not enough forecast data to calculate suitability.")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
        }
    }
    
    private func makeSummary(for activity: Activity) -> (score: Int?, bestDay: String?) {
        let values: [(forecast: DailyForecast, score: Int)] = forecasts.compactMap { forecast in
            guard let result = engine.evaluate(forecast).first(where: { $0.activity == activity }),
                  let score = result.score else { return nil }
            return (forecast, score)
        }
        guard !values.isEmpty else { return (nil, nil) }
        
        let average = Int((Double(values.reduce(0) { $0 + $1.score }) / Double(values.count)).rounded())
        let best = values.max { $0.score < $1.score }
        return (average, best.map { weekday(from: $0.forecast.date) })
    }
    
    private func weekday(from value: String) -> String {
        let input = DateFormatter()
        input.dateFormat = "yyyy-MM-dd"
        guard let date = input.date(from: value) else { return value }
        input.dateFormat = "EEEE"
        return input.string(from: date)
    }
    
    private func status(for score: Int) -> String {
        switch score {
        case 80...100: return "Excellent"
        case 60..<80: return "Good"
        case 40..<60: return "Moderate"
        default: return "Poor"
        }
    }
    
    private func statusColor(for score: Int) -> Color {
        switch score {
        case 80...100: return .green
        case 60..<80: return .blue
        case 40..<60: return .orange
        default: return .red
        }
    }
}

