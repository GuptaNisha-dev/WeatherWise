//
//  SearchView.swift
//  WeatherWise
//
//  Created by Nisha Gupta on 29/11/26.
//

import SwiftUI

struct SearchView: View {
    @ObservedObject var viewModel: SearchViewModel
    let onCitySelected: (City) -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("Find the best activities for your next destination.")
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            Label("Search destination", systemImage: "mappin.and.ellipse")
                .font(.title3.bold())
            
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.secondary)
                TextField("Search city or town...", text: $viewModel.searchText)
                    .textInputAutocapitalization(.words)
                    .autocorrectionDisabled()
                    .onChange(of: viewModel.searchText) { _ in
                        viewModel.searchCities()
                    }
            }
            .padding()
            .background(Color(.secondarySystemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 14))
            
            if viewModel.isLoading {
                ProgressView("Searching...")
            }
            
            if let message = viewModel.errorMessage {
                Text(message).foregroundColor(.secondary)
            }
            
            List(viewModel.cities) { city in
                Button {
                    viewModel.selectCity(city)
                    onCitySelected(city)
                } label: {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(city.name).font(.headline)
                        Text(city.displayLocation)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                .buttonStyle(.plain)
            }
            .listStyle(.plain)
        }
        .padding()
    }
}
