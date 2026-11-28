//
//  APIClient.swift
//  WeatherWise
//
//  Created by Nisha Gupta on 29/11/26.
//

import Foundation

enum APIError: LocalizedError {
    case invalidURL
    case invalidResponse
    case httpError(Int)
    
    var errorDescription: String? {
        switch self {
        case .invalidURL: return "The request URL is invalid."
        case .invalidResponse: return "The server returned an invalid response."
        case .httpError(let code): return "The server returned HTTP \(code)."
        }
    }
}

protocol APIClientProtocol {
    func fetch<T: Decodable>(from url: URL) async throws -> T
}

final class APIClient: APIClientProtocol {
    private let session: URLSession
    init(session: URLSession = .shared) { self.session = session }
    
    func fetch<T: Decodable>(from url: URL) async throws -> T {
        let (data, response) = try await session.data(from: url)
        guard let http = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }
        guard (200...299).contains(http.statusCode) else {
            throw APIError.httpError(http.statusCode)
        }
        return try JSONDecoder().decode(T.self, from: data)
    }
}

