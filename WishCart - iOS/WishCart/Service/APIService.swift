//
//  APIService.swift
//  WishCart
//
//  Created by Hafiz Shahzad on 27/10/2025.
//

import Foundation

// MARK: - API Method Types
enum APIMethod: String {
    case GET, POST, PUT, DELETE
}

// MARK: - API Errors
enum APIError: Error {
    case invalidURL
    case requestFailed(Int)
    case unknown(Error)
    case decodingError
    case noInternetConnection
    case hostNotFound
}

// Provide human-readable error descriptions
extension APIError: LocalizedError {
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "The URL is invalid."
        case .requestFailed(let statusCode):
            return "Request failed with status code \(statusCode)."
        case .decodingError:
            return "Failed to decode the response."
        case .noInternetConnection:
            return "No internet connection. Please check your network."
        case .hostNotFound:
            return "Failed to reach the server. Ensure the server is running and your network is connected."
        case .unknown:
            return "An unknown error occurred."
        }
    }
}

// MARK: - API Configuration
struct APIConfiguration {
    let baseURL: URL

    init(baseURL: URL = URL(string: "http://127.0.0.1:8080")!) {
        self.baseURL = baseURL
    }
}

// MARK: - API Contract
protocol WishCartAPI {
    func fetchProducts() async throws -> [Product]
    func addFavoriteProduct(productID: String, userID: String) async throws -> WishItem
    func fetchFavoriteProducts(userID: String) async throws -> [WishItem]
    func removeFavoriteProduct(productID: String, userID: String) async throws
}

// MARK: - API Service Implementation
final class APIService: WishCartAPI {

    private let configuration: APIConfiguration
    private let urlSession: URLSession

    init(configuration: APIConfiguration = APIConfiguration(), urlSession: URLSession = .shared) {
        self.configuration = configuration
        self.urlSession = urlSession
    }

    /// Fetch all products
    func fetchProducts() async throws -> [Product] {
        try await request(endPoint: "/api/Products", method: .GET)
    }

    /// Add a product to favorites (wishlist)
    func addFavoriteProduct(productID: String, userID: String) async throws -> WishItem {
        try await request(endPoint: "/api/wishlist/\(userID)/\(productID)", method: .POST)
    }

    /// Fetch favorite products for a specific user
    func fetchFavoriteProducts(userID: String) async throws -> [WishItem] {
        try await request(endPoint: "/api/wishlist/\(userID)", method: .GET)
    }

    /// Remove a product from favorites
    func removeFavoriteProduct(productID: String, userID: String) async throws {
        let _: EmptyResponse = try await request(endPoint: "/api/wishlist/\(userID)/\(productID)", method: .DELETE)
    }

    // MARK: - Private helpers
    private func request<T: Decodable>(
        endPoint: String,
        method: APIMethod,
        body: Data? = nil
    ) async throws -> T {
        let request = try makeRequest(endPoint: endPoint, method: method, body: body)

        let data: Data
        let response: URLResponse

        do {
            (data, response) = try await urlSession.data(for: request)
        } catch let urlError as URLError where urlError.code == .cannotFindHost || urlError.code == .cannotConnectToHost {
            throw APIError.hostNotFound
        } catch let urlError as URLError where urlError.code == .notConnectedToInternet {
            throw APIError.noInternetConnection
        } catch let urlError as URLError {
            throw APIError.unknown(urlError)
        } catch {
            throw APIError.unknown(error)
        }

        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.requestFailed(-1)
        }

        guard 200..<300 ~= httpResponse.statusCode else {
            throw APIError.requestFailed(httpResponse.statusCode)
        }

        if data.isEmpty, T.self == EmptyResponse.self {
            return EmptyResponse() as! T
        }

        do {
            return try JSONDecoder().decode(T.self, from: data)
        } catch {
            throw APIError.decodingError
        }
    }

    private func makeRequest(
        endPoint: String,
        method: APIMethod,
        body: Data?
    ) throws -> URLRequest {
        guard let url = URL(string: endPoint, relativeTo: configuration.baseURL) else {
            throw APIError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = method.rawValue
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = body
        return request
    }
}

// Empty response marker
private struct EmptyResponse: Decodable {}
